import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/env_config.dart';

/// Lightweight STOMP-over-WebSocket client targeting `/ws/chat`.
/// Safely handles offline environments without crashing the UI.
class WsChatClient {
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  bool _connected = false;

  bool get isConnected => _connected;

  void connect({
    required String token,
    required void Function(Map<String, dynamic> event) onMessage,
    String? conversationId,
  }) {
    disconnect();
    try {
      final uri = Uri.parse(EnvConfig.wsBaseUrl);
      _channel = WebSocketChannel.connect(uri);
      _channel!.sink.add(
        'CONNECT\naccept-version:1.2\nAuthorization:Bearer $token\n\n\x00',
      );
      if (conversationId != null) {
        _channel!.sink.add(
          'SUBSCRIBE\nid:sub-$conversationId\ndestination:/topic/conversations/$conversationId\n\n\x00',
        );
      }
      _connected = true;
      _subscription = _channel!.stream.listen(
        (raw) {
          final text = raw.toString();
          final bodyIndex = text.indexOf('\n\n');
          if (bodyIndex == -1) return;
          final body = text.substring(bodyIndex + 2).replaceAll('\x00', '').trim();
          if (body.isEmpty) return;
          try {
            final parsed = jsonDecode(body);
            if (parsed is Map) {
              onMessage(Map<String, dynamic>.from(parsed));
            }
          } catch (_) {
            // Non-JSON STOMP frame (e.g., CONNECTED receipt).
          }
        },
        onError: (_) => _connected = false,
        onDone: () => _connected = false,
      );
    } catch (_) {
      _connected = false;
    }
  }

  void sendChatFrame({required String conversationId, required String body}) {
    if (!_connected || _channel == null) return;
    final payload = jsonEncode({'conversationId': conversationId, 'body': body});
    _channel!.sink.add(
      'SEND\ndestination:/app/chat.send\ncontent-type:application/json\n\n$payload\x00',
    );
  }

  void disconnect() {
    _subscription?.cancel();
    _subscription = null;
    try {
      _channel?.sink.close();
    } catch (_) {}
    _channel = null;
    _connected = false;
  }
}
