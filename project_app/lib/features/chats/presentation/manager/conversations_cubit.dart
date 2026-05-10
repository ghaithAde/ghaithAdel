import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/chat_conversation_entity.dart';
import '../../domain/repositories/chat_repository.dart';

// ─── States ───
abstract class ConversationsState {}
class ConversationsInitial extends ConversationsState {}
class ConversationsLoading extends ConversationsState {}
class ConversationsLoaded extends ConversationsState {
  final List<ChatConversationEntity> conversations;
  ConversationsLoaded(this.conversations);
}
class ConversationsError extends ConversationsState {
  final String message;
  ConversationsError(this.message);
}

// ─── Cubit ───
class ConversationsCubit extends Cubit<ConversationsState> {
  final ChatRepository repository;
  ConversationsCubit(this.repository) : super(ConversationsInitial());

  Future<void> loadConversations() async {
    emit(ConversationsLoading());
    final result = await repository.getMyConversations();
    if (isClosed) return;
    result.fold(
      (failure) => emit(ConversationsError(failure.message)),
      (conversations) => emit(ConversationsLoaded(conversations)),
    );
  }
}
