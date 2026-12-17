import '../../models/review.dart';
import '../review_repository.dart';
import 'dummy_data.dart';

class FakeReviewRepository implements ReviewRepository {
  @override
  Future<List<Review>> getReviewsByUmkm(String umkmId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return DummyData.reviews.where((r) => r.umkmId == umkmId).toList();
  }

  @override
  Future<List<Review>> getMyReviews() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final user = DummyData.currentUser;
    if (user == null) return [];
    return DummyData.reviews.where((r) => r.userName == user.name).toList();
  }

  @override
  Future<void> addReview({
    required String umkmId,
    required int rating,
    required String comment,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final user = DummyData.currentUser;
    final umkm = DummyData.umkms.firstWhere((u) => u.id == umkmId);
    DummyData.reviews.add(
      Review(
        id: 'rev-${DateTime.now().millisecondsSinceEpoch}',
        umkmId: umkmId,
        umkmName: umkm.name,
        userName: user?.name ?? 'Pengguna',
        comment: comment,
        rating: rating,
        createdAt: DateTime.now(),
      ),
    );
  }
}
