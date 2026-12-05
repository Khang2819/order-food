import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/review_repository.dart';
import '../models/review_model.dart';
import 'order_review_state.dart';

class OrderReviewCubit extends Cubit<OrderReviewState> {
  final ReviewRepository _reviewRepository;
  Map<String, ReviewModel> _reviewedMap = {};

  OrderReviewCubit({ReviewRepository? reviewRepository})
      : _reviewRepository = reviewRepository ?? ReviewRepository(),
        super(const OrderReviewInitial());

  Future<void> loadOrderReviews(String orderId) async {
    emit(const OrderReviewLoading());
    try {
      final reviews = await _reviewRepository.getMyReviewsByOrder(orderId);
      _reviewedMap = {for (final r in reviews) r.foodId: r};
      emit(OrderReviewReady(reviewedByFoodId: _reviewedMap));
    } catch (e) {
      emit(OrderReviewError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> submitReview({
    required String orderId,
    required String foodId,
    required int rating,
    String comment = '',
  }) async {
    emit(OrderReviewReady(reviewedByFoodId: _reviewedMap, isSubmitting: true));
    try {
      final created = await _reviewRepository.createReview(
        orderId: orderId,
        foodId: foodId,
        rating: rating,
        comment: comment,
      );
      _reviewedMap = Map<String, ReviewModel>.from(_reviewedMap)
        ..[foodId] = created;
      emit(
        OrderReviewSubmitSuccess(
          reviewedByFoodId: _reviewedMap,
          message: 'Cảm ơn bạn đã đánh giá món ăn!',
        ),
      );
      emit(OrderReviewReady(reviewedByFoodId: _reviewedMap));
    } catch (e) {
      emit(OrderReviewError(e.toString().replaceFirst('Exception: ', '')));
      emit(OrderReviewReady(reviewedByFoodId: _reviewedMap));
    }
  }
}
