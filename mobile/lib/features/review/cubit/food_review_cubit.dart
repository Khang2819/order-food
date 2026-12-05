import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/review_repository.dart';
import 'food_review_state.dart';

class FoodReviewCubit extends Cubit<FoodReviewState> {
  final ReviewRepository _reviewRepository;

  FoodReviewCubit({ReviewRepository? reviewRepository})
      : _reviewRepository = reviewRepository ?? ReviewRepository(),
        super(const FoodReviewInitial());

  Future<void> fetchReviewsByFood(String foodId) async {
    emit(const FoodReviewLoading());
    try {
      final reviews = await _reviewRepository.getReviewsByFood(foodId);
      emit(FoodReviewLoaded(reviews));
    } catch (e) {
      emit(FoodReviewError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
