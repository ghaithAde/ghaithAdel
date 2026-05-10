// ignore_for_file: unused_catch_clause

import 'package:signalr_netcore/signalr_client.dart';
import 'package:flutter/foundation.dart';

class ChatSignalRService {
  HubConnection? _hubConnection;
  bool _isConnected = false;

  // Callbacks
  Function(Map<String, dynamic>)? onMessageReceived;
  Function(bool isFromAdmin, bool isTyping)? onTypingReceived;

  bool get isConnected => _isConnected;

  Future<void> connect(String serverUrl, String jwtToken) async {
    if (_isConnected) return;

    try {
      _hubConnection = HubConnectionBuilder()
          .withUrl(
            // SignalR عبر WebSocket يحتاج JWT في Query String وليس في Header
            "$serverUrl/chatHub?access_token=${Uri.encodeComponent(jwtToken)}",
            options: HttpConnectionOptions(
              transport: HttpTransportType.WebSockets,
              skipNegotiation: true,
            ),
          )
          .withAutomaticReconnect()
          .build();

      _hubConnection!.on("ReceiveMessage", (arguments) {
        if (arguments != null && arguments.isNotEmpty) {
          final data = arguments[0];
          if (data is Map<String, dynamic> && onMessageReceived != null) {
            debugPrint('[SignalR] ReceiveMessage: $data');
            onMessageReceived!(data);
          }
        }
      });

      _hubConnection!.on("TypingIndicator", (arguments) {
        if (arguments != null && arguments.length >= 2 && onTypingReceived != null) {
          final isFromAdmin = arguments[0] as bool? ?? false;
          final isTyping = arguments[1] as bool? ?? false;
          onTypingReceived!(isFromAdmin, isTyping);
        }
      });

      _hubConnection!.onclose(({error}) {
        _isConnected = false;
        debugPrint('[SignalR] Connection closed. Error: $error');
      });

      await _hubConnection!.start();
      _isConnected = true;
      debugPrint("[SignalR] Connected ✅");
    } catch (e) {
      _isConnected = false;
      debugPrint("[SignalR] Connection failed: $e");
      rethrow;
    }
  }

  /// الانضمام لغرفة الدردشة الخاصة بالطالب (بناءً على universityId)
  Future<void> joinRoom(String roomName) async {
    if (!_isConnected) return;
    await _hubConnection!.invoke("JoinRoom", args: [roomName]);
    debugPrint("[ChatSignalR] Joined room: $roomName");
  }

  Future<void> leaveRoom(String roomName) async {
    if (!_isConnected) return;
    await _hubConnection!.invoke("LeaveRoom", args: [roomName]);
  }

  /// إرسال رسالة للغرفة العامة
  Future<void> sendMessage(String roomName, String messageText) async {
    if (!_isConnected) throw Exception("غير متصل بالخادم");
    await _hubConnection!.invoke("SendMessage", args: [roomName, messageText]);
  }

  Future<void> sendTyping(String roomName, bool isTyping) async {
    if (!_isConnected) return;
    try {
      await _hubConnection!.invoke("TypingIndicator", args: [roomName, isTyping]);
    } catch (_) {}
  }

  Future<void> disconnect() async {
    if (_hubConnection != null) {
      await _hubConnection!.stop();
      _isConnected = false;
      debugPrint("[ChatSignalR] Disconnected");
    }
  }
}
