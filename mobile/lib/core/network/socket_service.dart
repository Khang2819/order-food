import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../storage/token_storage.dart';
import 'api_client.dart';

class SocketService {
  SocketService._();
  static final SocketService instance = SocketService._();

  io.Socket? _socket;
  final StreamController<Map<String, dynamic>> _newOrderController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _orderUpdatedController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get onNewOrder => _newOrderController.stream;
  Stream<Map<String, dynamic>> get onOrderUpdated =>
      _orderUpdatedController.stream;

  String get _socketBaseUrl =>
      ApiClient.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');

  Future<void> connect() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) return;

    // Nếu đã kết nối với token hiện tại rồi thì không tạo lại
    if (_socket != null && _socket!.connected) return;

    disconnect();

    final socket = io.io(
      _socketBaseUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .setAuth({'token': token})
          .enableAutoConnect()
          .enableReconnection()
          .build(),
    );

    socket.on('new_order', (data) {
      if (data is Map) {
        _newOrderController.add(Map<String, dynamic>.from(data));
      }
    });

    socket.on('order_updated', (data) {
      if (data is Map) {
        _orderUpdatedController.add(Map<String, dynamic>.from(data));
      }
    });

    _socket = socket;
    socket.connect();
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
  }
}
