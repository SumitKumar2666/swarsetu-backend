import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config/app_config.dart';
import 'auth_service.dart';

class SocketService {
  static IO.Socket? _socket;
  static final Map<String, Function> _eventHandlers = {};

  static Future<void> connect() async {
    if (_socket != null && _socket!.connected) {
      print('Socket already connected');
      return;
    }

    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('No auth token found');
    }

    _socket = IO.io(
      AppConfig.SOCKET_URL,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': token})
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      print('Socket connected');
    });

    _socket!.onDisconnect((_) {
      print('Socket disconnected');
    });

    _socket!.onError((error) {
      print('Socket error: $error');
    });

    // Register all event handlers
    _eventHandlers.forEach((event, handler) {
      _socket!.on(event, (data) => handler(data));
    });
  }

  static void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket = null;
    }
  }

  static void on(String event, Function handler) {
    _eventHandlers[event] = handler;
    if (_socket != null && _socket!.connected) {
      _socket!.on(event, (data) => handler(data));
    }
  }

  static void off(String event) {
    _eventHandlers.remove(event);
    if (_socket != null) {
      _socket!.off(event);
    }
  }

  static void emit(String event, dynamic data) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit(event, data);
      print('Emitted $event: $data');
    } else {
      print('Socket not connected, cannot emit $event');
    }
  }

  static bool get isConnected => _socket != null && _socket!.connected;

  // Call-specific methods
  static void initiateCall(String calleeUsername, dynamic rtcMessage) {
    emit(AppConfig.EVENT_CALL, {
      'calleeUsername': calleeUsername,
      'rtcMessage': rtcMessage,
    });
  }

  static void answerCall(String callSessionId, String callerId, dynamic rtcMessage) {
    emit(AppConfig.EVENT_ANSWER_CALL, {
      'callSessionId': callSessionId,
      'callerId': callerId,
      'rtcMessage': rtcMessage,
    });
  }

  static void rejectCall(String callSessionId, String callerId) {
    emit(AppConfig.EVENT_REJECT_CALL, {
      'callSessionId': callSessionId,
      'callerId': callerId,
    });
  }

  static void endCall(String callSessionId, String otherUserId) {
    emit(AppConfig.EVENT_END_CALL, {
      'callSessionId': callSessionId,
      'otherUserId': otherUserId,
    });
  }

  static void sendICECandidate(String targetUserId, dynamic rtcMessage) {
    emit(AppConfig.EVENT_ICE_CANDIDATE, {
      'targetUserId': targetUserId,
      'rtcMessage': rtcMessage,
    });
  }

  static void updateStatus(String status) {
    emit('status:update', {'status': status});
  }
}
