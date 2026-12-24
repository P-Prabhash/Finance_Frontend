import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import '../config/app_config.dart';
import '../core/storage/secure_storage.dart';

typedef SocketEventHandler = void Function(dynamic data);

class SocketService {
  socket_io.Socket? _socket;
  final SecureStorageService _storage = SecureStorageService();
  bool _isConnecting = false;

  final List<void Function(String event, dynamic data)> _eventListeners = [];

  void addEventListener(void Function(String event, dynamic data) listener) {
    _eventListeners.add(listener);
  }

  void removeEventListener(void Function(String event, dynamic data) listener) {
    _eventListeners.remove(listener);
  }

  Future<void> connect() async {
    if (_socket != null && _socket!.connected) return;
    if (_isConnecting) return;

    _isConnecting = true;
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      _isConnecting = false;
      return;
    }

    try {
      _socket = socket_io.io(
        AppConfig.socketBaseUrl,
        socket_io.OptionBuilder()
            .setTransports(['websocket', 'polling'])
            .setAuth({'token': 'Bearer $token'})
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionAttempts(5)
            .setReconnectionDelay(2000)
            .build(),
      );

      _socket!.onConnect((_) {
        _isConnecting = false;
      });

      _socket!.onDisconnect((_) {
        _isConnecting = false;
      });

      _socket!.onConnectError((err) {
        _isConnecting = false;
      });

      final events = [
        'transaction_created',
        'transaction_updated',
        'transaction_deleted',
        'dashboard_updated',
        'budget_updated',
        'budget_alert',
        'document_processed',
        'prediction_updated',
        'notification_created',
      ];

      for (final event in events) {
        _socket!.on(event, (data) {
          for (final listener in _eventListeners) {
            listener(event, data);
          }
        });
      }

      _socket!.connect();
    } catch (e) {
      _isConnecting = false;
    }
  }

  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
    }
    _isConnecting = false;
  }
}
