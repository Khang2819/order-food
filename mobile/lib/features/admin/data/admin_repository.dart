import '../../../core/network/api_client.dart';
import '../models/admin_stats_model.dart';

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
}
