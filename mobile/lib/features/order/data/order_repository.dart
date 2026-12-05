import '../../../core/network/api_client.dart';
import '../models/order_model.dart';

class OrderRepository {
  final ApiClient _apiClient;

  OrderRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  // Danh sách đơn mẫu khớp 100% hình ảnh người dùng tải lên
  static final List<OrderModel> mockOrders = [
    OrderModel(
      id: 'ord_01',
      restaurantName: 'Quán Cơm Tấm Sài Gòn',
      restaurantLocation: 'Quận 1',
      isRestaurantVerified: true,
      restaurantImage:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300',
      status: 'completed',
      subtotal: 80000,
      totalAmount: 99000,
      paymentMethod: 'momo',
      createdAt: DateTime(2026, 11, 14, 11, 30),
      items: const [
        OrderItemModel(
          foodId: 'f_01',
          name: 'Cơm Tấm Sườn Bì Chả Đặc Biệt',
          price: 75000,
          quantity: 1,
        ),
        OrderItemModel(
          foodId: 'f_02',
          name: 'Trà Lài Hạt Đác',
          price: 24000,
          quantity: 1,
        ),
      ],
    ),
    OrderModel(
      id: 'ord_02',
      restaurantName: 'Phở Thìn Lò Đúc',
      restaurantLocation: 'Hai Bà Trưng',
      isRestaurantVerified: false,
      restaurantImage:
          'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=300',
      status: 'completed',
      subtotal: 126000,
      totalAmount: 145000,
      paymentMethod: 'cash',
      createdAt: DateTime(2026, 11, 12, 19, 15),
      items: const [
        OrderItemModel(
          foodId: 'f_03',
          name: 'Phở Bò Tái Nạm Hoa Hồi',
          price: 65000,
          quantity: 2,
        ),
        OrderItemModel(
          foodId: 'f_04',
          name: 'Quẩy giòn (4 cái)',
          price: 15000,
          quantity: 2,
        ),
      ],
    ),
    OrderModel(
      id: 'ord_03',
      restaurantName: 'Bánh Mì Huỳnh Hoa',
      restaurantLocation: 'Quận 1',
      isRestaurantVerified: false,
      restaurantImage:
          'https://images.unsplash.com/photo-1509722747041-616f39b57569?w=300',
      status: 'cancelled',
      cancelReason: 'Hết pate đặc biệt',
      subtotal: 68000,
      totalAmount: 87000,
      paymentMethod: 'momo',
      createdAt: DateTime(2026, 11, 8, 8, 30),
      items: const [
        OrderItemModel(
          foodId: 'f_05',
          name: 'Bánh Mì Thịt Nguội Đặc Biệt',
          price: 68000,
          quantity: 1,
        ),
      ],
    ),
  ];

  Future<List<OrderModel>> getMyOrders() async {
    try {
      final response = await _apiClient.dio.get('/orders/my-orders');
      if (response.statusCode == 200 && response.data['data'] != null) {
        final List list = response.data['data'];
        return list.map((e) => OrderModel.fromJson(e)).toList();
      }
      return mockOrders;
    } catch (_) {
      // Fallback về dữ liệu mẫu nếu mất mạng
      return mockOrders;
    }
  }

  Future<OrderModel?> createOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await _apiClient.dio.post('/orders', data: orderData);
      if (response.statusCode == 201 && response.data['data'] is Map) {
        return OrderModel.fromJson(
          Map<String, dynamic>.from(response.data['data']),
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> confirmPayment(String orderId) async {
    try {
      final response =
          await _apiClient.dio.put('/orders/$orderId/confirm-payment');
      return response.statusCode == 200 && response.data['success'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> cancelOrder(String orderId, {String reason = ''}) async {
    try {
      final response = await _apiClient.dio.put(
        '/orders/$orderId/cancel',
        data: {'reason': reason.isNotEmpty ? reason : 'Người dùng hủy đơn'},
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> hideOrder(String orderId) async {
    try {
      final response = await _apiClient.dio.put('/orders/$orderId/hide');
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
