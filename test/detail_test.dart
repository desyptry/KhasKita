import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaskita/core/app_routes.dart';
import 'package:khaskita/models/review.dart';
import 'package:khaskita/models/umkm.dart';
import 'package:khaskita/providers/detail_provider.dart';
import 'package:khaskita/providers/favorite_provider.dart';
import 'package:khaskita/repositories/fake/dummy_data.dart';
import 'package:khaskita/repositories/fake/fake_umkm_repository.dart';
import 'package:khaskita/repositories/favorite_repository.dart';
import 'package:khaskita/repositories/review_repository.dart';
import 'package:khaskita/screens/detail/detail_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('detail menampilkan informasi, produk, harga, dan ulasan', (
    tester,
  ) async {
    final reviewRepository = _MemoryReviewRepository();
    await tester.pumpWidget(_buildDetailApp(reviewRepository));
    await tester.pumpAndSettle();

    expect(find.text('Pie Susu Buleleng'), findsWidgets);
    expect(find.text('MAKANAN'), findsOneWidget);
    expect(
      find.text('Jl. Ahmad Yani No. 12, Singaraja, Buleleng'),
      findsOneWidget,
    );
    expect(find.text('Pie Susu Original'), findsOneWidget);
    expect(find.text('Rp 28000'), findsOneWidget);
    expect(
      find.text(
        'Pie susunya renyah dan tidak terlalu manis, cocok untuk oleh-oleh.',
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('Tambahkan ke favorit'), findsOneWidget);
  });

  testWidgets('like dapat ditambah dan dilepas dari detail', (tester) async {
    await tester.pumpWidget(_buildDetailApp(_MemoryReviewRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tambahkan ke favorit'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hapus dari favorit'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus dari favorit'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tambahkan ke favorit'), findsOneWidget);
  });

  testWidgets(
    'setelah route review mengirim hasil, detail memuat ulang ulasan',
    (tester) async {
      final reviewRepository = _MemoryReviewRepository();
      await tester.pumpWidget(_buildDetailApp(reviewRepository));
      await tester.pumpAndSettle();
      expect(reviewRepository.loadCount, 1);

      final reviewButton = find.text('Tulis ulasan');
      await tester.ensureVisible(reviewButton);
      await tester.tap(reviewButton);
      await tester.pumpAndSettle();

      expect(find.text('Review form untuk umkm-1'), findsOneWidget);
      await tester.tap(find.byKey(const Key('submit-review')));
      await tester.pumpAndSettle();

      expect(find.text('Ulasan baru dari tes detail'), findsOneWidget);
      expect(reviewRepository.loadCount, 2);
    },
  );
}

Widget _buildDetailApp(_MemoryReviewRepository reviewRepository) {
  final favoriteRepository = _MemoryFavoriteRepository();

  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => DetailProvider(FakeUmkmRepository(), reviewRepository),
      ),
      ChangeNotifierProvider(
        create: (_) => FavoriteProvider(favoriteRepository),
      ),
    ],
    child: MaterialApp(
      home: const DetailScreen(umkmId: 'umkm-1'),
      onGenerateRoute: (settings) {
        if (settings.name == AppRoutes.reviewForm) {
          final umkmId = settings.arguments! as String;
          return MaterialPageRoute(
            builder: (_) => _ReviewRouteTestScreen(
              umkmId: umkmId,
              reviewRepository: reviewRepository,
            ),
          );
        }
        return null;
      },
    ),
  );
}

class _ReviewRouteTestScreen extends StatelessWidget {
  const _ReviewRouteTestScreen({
    required this.umkmId,
    required this.reviewRepository,
  });

  final String umkmId;
  final _MemoryReviewRepository reviewRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Review form untuk $umkmId'),
            ElevatedButton(
              key: const Key('submit-review'),
              onPressed: () async {
                await reviewRepository.addReview(
                  umkmId: umkmId,
                  rating: 5,
                  comment: 'Ulasan baru dari tes detail',
                );
                if (context.mounted) Navigator.pop(context, true);
              },
              child: const Text('Kirim ulasan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoryReviewRepository implements ReviewRepository {
  _MemoryReviewRepository()
    : _reviews = DummyData.reviews
          .where((review) => review.umkmId == 'umkm-1')
          .toList();

  final List<Review> _reviews;
  int loadCount = 0;

  @override
  Future<List<Review>> getReviewsByUmkm(String umkmId) async {
    loadCount++;
    return _reviews.where((review) => review.umkmId == umkmId).toList();
  }

  @override
  Future<List<Review>> getMyReviews() async => [];

  @override
  Future<void> addReview({
    required String umkmId,
    required int rating,
    required String comment,
  }) async {
    final umkm = DummyData.umkms.firstWhere((item) => item.id == umkmId);
    _reviews.add(
      Review(
        id: 'test-review-${_reviews.length}',
        umkmId: umkmId,
        umkmName: umkm.name,
        userName: 'Penguji',
        comment: comment,
        rating: rating,
        createdAt: DateTime(2026, 12, 18),
      ),
    );
  }
}

class _MemoryFavoriteRepository implements FavoriteRepository {
  final Set<String> _favoriteIds = {};

  @override
  Future<List<Umkm>> getFavorites() async =>
      DummyData.umkms.where((umkm) => _favoriteIds.contains(umkm.id)).toList();

  @override
  Future<void> addFavorite(String umkmId) async {
    _favoriteIds.add(umkmId);
  }

  @override
  Future<void> removeFavorite(String umkmId) async {
    _favoriteIds.remove(umkmId);
  }
}
