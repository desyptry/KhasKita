import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaskita/core/app_routes.dart';
import 'package:khaskita/models/umkm.dart';
import 'package:khaskita/providers/favorite_provider.dart';
import 'package:khaskita/providers/search_provider.dart';
import 'package:khaskita/repositories/fake/dummy_data.dart';
import 'package:khaskita/repositories/fake/fake_umkm_repository.dart';
import 'package:khaskita/repositories/favorite_repository.dart';
import 'package:khaskita/screens/detail/detail_screen.dart';
import 'package:khaskita/screens/favorite/favorite_screen.dart';
import 'package:khaskita/screens/search/search_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('love dari pencarian muncul di Favorit lalu dapat dilepas', (
    tester,
  ) async {
    final favoriteRepository = _MemoryFavoriteRepository();
    await tester.pumpWidget(_buildApp(favoriteRepository));
    await tester.pumpAndSettle();

    expect(find.text('Pie Susu Buleleng'), findsOneWidget);
    expect(find.byTooltip('Tambahkan ke favorit'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambahkan ke favorit'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hapus dari favorit'), findsOneWidget);

    await tester.tap(find.byTooltip('Favorit'));
    await tester.pumpAndSettle();
    expect(find.byType(FavoriteScreen), findsOneWidget);
    expect(find.text('Pie Susu Buleleng'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus dari favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada UMKM favorit'), findsOneWidget);
  });
}

Widget _buildApp(FavoriteRepository favoriteRepository) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => SearchProvider(FakeUmkmRepository()),
      ),
      ChangeNotifierProvider(
        create: (_) => FavoriteProvider(favoriteRepository),
      ),
    ],
    child: MaterialApp(
      home: const SearchScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == AppRoutes.favorites) {
          return MaterialPageRoute(builder: (_) => const FavoriteScreen());
        }
        if (settings.name == AppRoutes.umkmDetail) {
          return MaterialPageRoute(
            builder: (_) => DetailScreen(umkmId: settings.arguments! as String),
          );
        }
        return null;
      },
    ),
  );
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
