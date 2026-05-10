import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../data/models/chat_message_model.dart';
import '../../../../core/services/chat_signalr_service.dart';

// ─── States ───
abstract class ChatState {}
class ChatInitial extends ChatState {}
class ChatLoading extends ChatState {}
class ChatLoaded extends ChatState {
  final List<ChatMessageEntity> messages;
  final bool isTyping;
  ChatLoaded(this.messages, {this.isTyping = false});

  ChatLoaded copyWith({List<ChatMessageEntity>? messages, bool? isTyping}) {
    return ChatLoaded(messages ?? this.messages, isTyping: isTyping ?? this.isTyping);
  }
}
class ChatError extends ChatState {
  final String message;
  ChatError(this.message);
}

// ─── Cubit ───
class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _repository;
  final ChatSignalRService _signalRService;

  String? _roomName;   // اسم الغرفة = universityId الطالب

  ChatCubit(this._repository, this._signalRService) : super(ChatInitial());

  // ─── تحميل التاريخ والاتصال (دردشة عامة) ───
  Future<void> loadChatAndConnect() async {
    emit(ChatLoading());

    try {
      final prefs = await SharedPreferences.getInstance();
      final universityId = prefs.getString('university_id') ?? 'general';
      _roomName = 'student_$universityId';

      // 1. جلب التاريخ عبر API
      final result = await _repository.getMessages(_roomName!);

      if (isClosed) return;

      result.fold(
        (failure) => emit(ChatError(failure.message)),
        (messages) async {
          emit(ChatLoaded(List.from(messages)));

          // 2. الاتصال بـ SignalR
          try {
            final token = prefs.getString('jwt_token') ?? '';
            // نفس الـ BaseUrl المستخدم في DioClient بدون /api/
            const serverUrl = 'http://192.168.1.5:5197';

            debugPrint('[ChatCubit] Room: $_roomName | Token exists: ${token.isNotEmpty}');

            if (!_signalRService.isConnected) {
              await _signalRService.connect(serverUrl, token);
            }

            _signalRService.onMessageReceived = _onNewMessage;
            _signalRService.onTypingReceived = (_, isTyping) => _onTyping(isTyping);

            await _signalRService.joinRoom(_roomName!);
            debugPrint('[ChatCubit] Joined room: $_roomName ✅');
          } catch (e) {
            debugPrint('[ChatCubit] SignalR error: $e');
            // الاتصال اختياري — الرسائل القديمة تظهر حتى بدون اتصال
          }
        },
      );
    } catch (e) {
      emit(ChatError('خطأ في تحميل المحادثة: $e'));
    }
  }

  void _onNewMessage(Map<String, dynamic> data) {
    if (isClosed) return;
    final msg = ChatMessageModel.fromSignalR(data);
    if (state is ChatLoaded) {
      final current = state as ChatLoaded;
      emit(current.copyWith(messages: [...current.messages, msg]));
    }
  }

  void _onTyping(bool isTyping) {
    if (isClosed) return;
    if (state is ChatLoaded) {
      emit((state as ChatLoaded).copyWith(isTyping: isTyping));
    }
  }

  Future<void> sendMessage(String text) async {
    if (_roomName == null || text.trim().isEmpty) return;
    try {
      await _signalRService.sendMessage(_roomName!, text.trim());
    } catch (_) {}
  }

  Future<void> notifyTyping(bool isTyping) async {
    if (_roomName == null) return;
    await _signalRService.sendTyping(_roomName!, isTyping);
  }

  @override
  Future<void> close() async {
    _signalRService.onMessageReceived = null;
    _signalRService.onTypingReceived = null;
    if (_roomName != null) await _signalRService.leaveRoom(_roomName!);
    return super.close();
  }
}
