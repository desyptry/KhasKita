import '../models/review.dart';

abstract class ReviewRepository {
  Future<List<Review>> getReviewsByUmkm(String umkmId);
  Future<List<Review>> getMyReviews();
  Future<void> addReview({
    required String umkmId,
    required int rating,
    required String comment,
  });
}
