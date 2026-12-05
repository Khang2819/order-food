import '../models/review_model.dart';

abstract class FoodReviewState {
  const FoodReviewState();
}

class FoodReviewInitial extends FoodReviewState {
  const FoodReviewInitial();
}

class FoodReviewLoading extends FoodReviewState {
  const FoodReviewLoading();
}

class FoodReviewLoaded extends FoodReviewState {
  final List<ReviewModel> reviews;

  const FoodReviewLoaded(this.reviews);
}

class FoodReviewError extends FoodReviewState {
  final String message;

  const FoodReviewError(this.message);
}
