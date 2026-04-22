import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketService {
  io.Socket? _socket;

  static final String _baseUrl = kIsWeb
      ? 'http://localhost:5000'
      : 'http://10.0.2.2:5000';

  void connect({
    required String userId,
    required void Function(Map<String, dynamic> data) onReceiveMessage,
    required void Function(String error) onError,
  }) {
    _socket = io.io(
      _baseUrl,
      io.OptionBuilder().setTransports(['websocket']).disableAutoConnect().build(),
    );

    _socket!.onConnect((_) {
      _socket!.emit('join', userId);
    });

    _socket!.on('receive_message', (data) {
      if (data is Map) {
        onReceiveMessage(Map<String, dynamic>.from(data));
      }
    });

    _socket!.on('chat_error', (data) {
      if (data is Map) {
        onError((data['message'] ?? 'Chat error').toString());
      } else {
        onError('Chat error');
      }
    });

    _socket!.onConnectError((error) => onError(error.toString()));
    _socket!.connect();
  }

  void sendMessage({
    required String message,
    required String senderId,
    required String receiverId,
    required String language,
  }) {
    _socket?.emit('send_message', {
      'message': message,
      'senderId': senderId,
      'receiverId': receiverId,
      'language': language,
      'senderLanguage': language,
    });
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
  }
}
