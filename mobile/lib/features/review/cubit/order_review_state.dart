import '../models/review_model.dart';

abstract class OrderReviewState {
  const OrderReviewState();
}

class OrderReviewInitial extends OrderReviewState {
  const OrderReviewInitial();
}

class OrderReviewLoading extends OrderReviewState {
  const OrderReviewLoading();
}

class OrderReviewReady extends OrderReviewState {
  final Map<String, ReviewModel> reviewedByFoodId;
  final bool isSubmitting;

  const OrderReviewReady({
    required this.reviewedByFoodId,
    this.isSubmitting = false,
  });

  OrderReviewReady copyWith({
    Map<String, ReviewModel>? reviewedByFoodId,
    bool? isSubmitting,
  }) {
    return OrderReviewReady(
      reviewedByFoodId: reviewedByFoodId ?? this.reviewedByFoodId,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class OrderReviewSubmitSuccess extends OrderReviewState {
  final Map<String, ReviewModel> reviewedByFoodId;
  final String message;

  const OrderReviewSubmitSuccess({
    required this.reviewedByFoodId,
    required this.message,
  });
}

class OrderReviewError extends OrderReviewState {
  final String message;

  const OrderReviewError(this.message);
}
