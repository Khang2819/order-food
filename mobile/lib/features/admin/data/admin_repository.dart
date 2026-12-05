import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../food/models/category_model.dart';
import '../../food/models/food_model.dart';
import '../../order/data/order_repository.dart';
import '../../order/models/order_model.dart';
import '../models/admin_stats_model.dart';
import '../models/admin_user_model.dart';

class AdminRepository {
  final ApiClient _apiClient;

  AdminRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  // Dữ liệu mẫu dự phòng khi chưa có kết nối hoặc chưa có đơn thật
  static const AdminStatsModel _fallbackStats = AdminStatsModel(
    totalRevenue: 18450000,
    todayRevenue: 2350000,
    todayOrders: 18,
    totalUsers: 124,
    totalFoods: 16,
    ordersByStatus: AdminOrderStatusCount(
      total: 142,
      pending: 4,
      preparing: 3,
      delivering: 2,
      completed: 128,
      cancelled: 5,
    ),
    topFoods: [
      TopSellingFoodModel(
        id: '1',
        name: 'Cơm Tấm Sườn Bì Chả Đặc Biệt',
        image: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300',
        totalSold: 64,
        revenue: 3520000,
      ),
      TopSellingFoodModel(
        id: '2',
        name: 'Phở Bò Tái Nạm Hoa Hồi',
        image: 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=300',
        totalSold: 49,
        revenue: 3185000,
      ),
      TopSellingFoodModel(
        id: '3',
        name: 'Trà Lài Hạt Đác Đười Ươi',
        image: 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=300',
        totalSold: 82,
        revenue: 2870000,
      ),
    ],
  );

  // Gọi GET /api/admin/stats
  Future<AdminStatsModel> fetchDashboardStats() async {
    try {
      final response = await _apiClient.dio.get('/admin/stats');
      if (response.statusCode == 200 && response.data['data'] != null) {
        return AdminStatsModel.fromJson(
          response.data['data'] as Map<String, dynamic>,
        );
      }
      return _fallbackStats;
    } catch (_) {
      return _fallbackStats;
    }
  }

  // Lấy danh sách Voucher (GET /api/vouchers)
  Future<List<Map<String, dynamic>>> fetchVouchers() async {
    try {
      final response = await _apiClient.dio.get('/vouchers');
      if (response.statusCode == 200 && response.data['data'] is List) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
    } catch (_) {}
    return [];
  }

  // Tạo mã giảm giá mới (POST /api/vouchers) — trả về null nếu thành công
  Future<String?> createVoucher(Map<String, dynamic> payload) async {
    try {
      final response = await _apiClient.dio.post('/vouchers', data: payload);
      if (response.statusCode == 201) {
        return null;
      }
      return response.data['message'] ?? 'Không thể tạo mã giảm giá';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi phát hành mã giảm giá';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  Future<String?> updateVoucher(
    String voucherId,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response =
          await _apiClient.dio.put('/vouchers/$voucherId', data: payload);
      if (response.statusCode == 200) return null;
      return response.data['message'] ?? 'Không thể cập nhật mã giảm giá';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi cập nhật mã giảm giá';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  Future<String?> deleteVoucher(String voucherId) async {
    try {
      final response = await _apiClient.dio.delete('/vouchers/$voucherId');
      if (response.statusCode == 200) return null;
      return response.data['message'] ?? 'Không thể xóa mã giảm giá';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi xóa mã giảm giá';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  Future<String?> createCategory(Map<String, dynamic> payload) async {
    try {
      final response = await _apiClient.dio.post('/categories', data: payload);
      if (response.statusCode == 201 || response.statusCode == 200) return null;
      return response.data['message'] ?? 'Không thể tạo danh mục';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi tạo danh mục';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  Future<String?> updateCategory(
    String categoryId,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response =
          await _apiClient.dio.put('/categories/$categoryId', data: payload);
      if (response.statusCode == 200) return null;
      return response.data['message'] ?? 'Không thể cập nhật danh mục';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi cập nhật danh mục';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  Future<String?> deleteCategory(String categoryId) async {
    try {
      final response = await _apiClient.dio.delete('/categories/$categoryId');
      if (response.statusCode == 200) return null;
      return response.data['message'] ?? 'Không thể xóa danh mục';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi xóa danh mục';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  // ==================== QUẢN LÝ ĐƠN HÀNG ADMIN ====================

  // GET /api/admin/orders
  Future<List<OrderModel>> fetchAdminOrders({String? status}) async {
    try {
      final response = await _apiClient.dio.get(
        '/admin/orders',
        queryParameters: {
          if (status != null && status.isNotEmpty && status != 'all')
            'status': status,
          'limit': 50,
        },
      );
      if (response.statusCode == 200 && response.data['data'] is List) {
        final list = response.data['data'] as List;
        return list
            .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return OrderRepository.mockOrders;
  }

  // PUT /api/admin/orders/:id/status
  Future<String?> updateOrderStatus(
    String orderId,
    String status, {
    String? cancelReason,
  }) async {
    try {
      final response = await _apiClient.dio.put(
        '/admin/orders/$orderId/status',
        data: {
          'status': status,
          if (cancelReason != null) 'cancelReason': cancelReason,
        },
      );
      if (response.statusCode == 200) return null;
      return response.data['message'] ?? 'Không thể cập nhật trạng thái';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi cập nhật trạng thái đơn';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  // ==================== QUẢN LÝ THỰC ĐƠN ADMIN ====================

  Future<List<FoodModel>> fetchAllFoods() async {
    try {
      final response = await _apiClient.dio.get(
        '/foods',
        queryParameters: {
          'limit': 50,
          'includeUnavailable': 'true',
        },
      );
      if (response.statusCode == 200 && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((e) => FoodModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<List<CategoryModel>> fetchCategories() async {
    try {
      final response = await _apiClient.dio.get('/categories');
      if (response.statusCode == 200 && response.data['data'] is List) {
        return (response.data['data'] as List)
            .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<String?> createFood(Map<String, dynamic> payload) async {
    try {
      final response = await _apiClient.dio.post('/foods', data: payload);
      if (response.statusCode == 201) return null;
      return response.data['message'] ?? 'Không thể thêm món ăn';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi thêm món ăn';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  Future<String?> updateFood(
    String foodId,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response =
          await _apiClient.dio.put('/foods/$foodId', data: payload);
      if (response.statusCode == 200) return null;
      return response.data['message'] ?? 'Không thể cập nhật món ăn';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi cập nhật món ăn';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  Future<String?> deleteFood(String foodId) async {
    try {
      final response = await _apiClient.dio.delete('/foods/$foodId');
      if (response.statusCode == 200) return null;
      return response.data['message'] ?? 'Không thể xóa món ăn';
    } on DioException catch (e) {
      return e.response?.data?['message'] ?? 'Lỗi khi xóa món ăn';
    } catch (_) {
      return 'Lỗi kết nối, vui lòng thử lại';
    }
  }

  // ==================== QUẢN LÝ KHÁCH HÀNG ADMIN ====================

  // GET /api/admin/users
  Future<List<AdminUserModel>> fetchUsers() async {
    try {
      final response = await _apiClient.dio.get('/admin/users');
      if (response.statusCode == 200 && response.data['data'] is List) {
        final List list = response.data['data'];
        return list
            .whereType<Map>()
            .map((e) => AdminUserModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message']?.toString() ??
            'Không thể tải danh sách khách hàng',
      );
    } catch (_) {
      throw Exception('Lỗi kết nối khi tải danh sách khách hàng');
    }
  }
}
