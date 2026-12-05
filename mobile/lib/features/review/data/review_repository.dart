import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../models/review_model.dart';

class ReviewRepository {
  final ApiClient _apiClient;

  ReviewRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  String _extractErrorMessage(Object error, String fallback) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    }
    return fallback;
  }

  /// Lấy danh sách đánh giá & bình luận của một món ăn
  Future<List<ReviewModel>> getReviewsByFood(String foodId) async {
    try {
      final response = await _apiClient.dio.get('/reviews/food/$foodId');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final List list = response.data['data'] ?? [];
        return list.map((item) => ReviewModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      throw Exception(
        _extractErrorMessage(e, 'Không thể tải danh sách đánh giá'),
      );
    }
  }

  /// Lấy các đánh giá mà user hiện tại đã gửi cho một đơn hàng
  Future<List<ReviewModel>> getMyReviewsByOrder(String orderId) async {
    try {
      final response = await _apiClient.dio.get('/reviews/order/$orderId');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final List list = response.data['data'] ?? [];
        return list.map((item) => ReviewModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      throw Exception(
        _extractErrorMessage(e, 'Không thể kiểm tra trạng thái đánh giá'),
      );
    }
  }

  /// Gửi đánh giá & bình luận cho món ăn trong đơn hàng đã hoàn tất
  Future<ReviewModel> createReview({
    required String orderId,
    required String foodId,
    required int rating,
    String comment = '',
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/reviews',
        data: {
          'orderId': orderId,
          'foodId': foodId,
          'rating': rating,
          'comment': comment.trim(),
        },
      );
      if ((response.statusCode == 201 || response.statusCode == 200) &&
          response.data['success'] == true) {
        return ReviewModel.fromJson(response.data['data']);
      }
      throw Exception(
        response.data['message']?.toString() ?? 'Gửi đánh giá thất bại',
      );
    } catch (e) {
      if (e is DioException) {
        throw Exception(_extractErrorMessage(e, 'Không thể gửi đánh giá'));
      }
      rethrow;
    }
  }
}
