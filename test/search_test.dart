import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaskita/core/app_routes.dart';
import 'package:khaskita/models/product.dart';
import 'package:khaskita/models/search_filter.dart';
import 'package:khaskita/models/umkm.dart';
import 'package:khaskita/providers/favorite_provider.dart';
import 'package:khaskita/providers/search_provider.dart';
import 'package:khaskita/repositories/fake/fake_favorite_repository.dart';
import 'package:khaskita/repositories/fake/fake_umkm_repository.dart';
import 'package:khaskita/repositories/umkm_repository.dart';
import 'package:khaskita/screens/detail/detail_screen.dart';
import 'package:khaskita/screens/favorite/favorite_screen.dart';
import 'package:khaskita/screens/search/filter_screen.dart';
import 'package:khaskita/screens/search/search_screen.dart';
import 'package:khaskita/services/location_service.dart';
import 'package:provider/provider.dart';

void main() {
  Widget buildSearchApp({
    UmkmRepository? repository,
    LocationService? locationService,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SearchProvider(
            repository ?? FakeUmkmRepository(),
            locationService: locationService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoriteProvider(FakeFavoriteRepository()),
        ),
      ],
      child: MaterialApp(
        home: const SearchScreen(),
        onGenerateRoute: (settings) {
          if (settings.name == AppRoutes.umkmDetail) {
            return MaterialPageRoute(
              builder: (_) =>
                  DetailScreen(umkmId: settings.arguments! as String),
            );
          }
          if (settings.name == AppRoutes.searchFilter) {
            return MaterialPageRoute(builder: (_) => const FilterScreen());
          }
          if (settings.name == AppRoutes.favorites) {
            return MaterialPageRoute(builder: (_) => const FavoriteScreen());
          }
          return null;
        },
      ),
    );
  }

  testWidgets('pencarian menampilkan UMKM khas sesuai kabupaten terpilih', (
    tester,
  ) async {
    await tester.pumpWidget(buildSearchApp());
    await tester.pumpAndSettle();

    expect(find.text('Pie Susu Buleleng'), findsOneWidget);
    expect(find.text('Pie Susu Original'), findsOneWidget);
    expect(find.text('Kopi Banyuatis'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gianyar').last);
    await tester.pumpAndSettle();

    expect(find.text('Kerajinan Ubud'), findsOneWidget);
    expect(find.text('Pie Susu Buleleng'), findsNothing);
  });

  testWidgets('seed dummy menyediakan UMKM dan beberapa produk per daerah', (
    tester,
  ) async {
    await tester.pumpWidget(buildSearchApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bangli').last);
    await tester.pumpAndSettle();

    expect(find.text('Kopi Kintamani'), findsOneWidget);
    expect(find.text('Kopi Arabika Kintamani'), findsOneWidget);
    expect(find.text('Kopi Robusta Bubuk'), findsOneWidget);
    expect(find.text('Gula Aren'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Denpasar').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada UMKM barang khas di daerah ini'),
      findsOneWidget,
    );

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jembrana').last);
    await tester.pumpAndSettle();
    expect(find.text('Madu Hutan Jembrana'), findsOneWidget);
    expect(find.text('Madu Hutan Bali'), findsOneWidget);
  });

  testWidgets('kartu UMKM membuka route detail menggunakan id UMKM', (
    tester,
  ) async {
    await tester.pumpWidget(buildSearchApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pie Susu Buleleng'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailScreen), findsOneWidget);
    expect(find.text('Detail UMKM: umkm-1 (T12)'), findsOneWidget);
  });

  testWidgets('empat filter digabung dan reset menghapus semua filter', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSearchApp(repository: _FilterTestRepository()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter pencarian'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('filter-address')), 'Ahmad');
    await tester.enterText(find.byKey(const Key('filter-menu')), 'Pie Susu');
    await tester.tap(find.byKey(const Key('filter-rating')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4.0+').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('filter-min-price')), '27000');
    await tester.enterText(find.byKey(const Key('filter-max-price')), '29000');
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();

    expect(find.text('Pie Susu Buleleng'), findsOneWidget);
    expect(find.text('Pie Susu Gianyar'), findsNothing);
    expect(find.text('Kopi Buleleng'), findsNothing);
    expect(find.text('Pie Rating Rendah'), findsNothing);
    expect(find.text('Pie Harga Tinggi'), findsNothing);

    await tester.tap(find.byTooltip('Filter pencarian'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset filter'));
    await tester.pumpAndSettle();

    final searchContext = tester.element(find.byType(SearchScreen));
    final provider = Provider.of<SearchProvider>(searchContext, listen: false);
    expect(provider.results, hasLength(7));
  });

  testWidgets('filter menolak harga minimum di atas maksimum', (tester) async {
    await tester.pumpWidget(buildSearchApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter pencarian'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('filter-min-price')), '30000');
    await tester.enterText(find.byKey(const Key('filter-max-price')), '20000');
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();

    expect(
      find.text('Harga maksimum harus sama atau lebih besar'),
      findsOneWidget,
    );
    expect(find.text('Filter'), findsOneWidget);
  });

  testWidgets(
    'pencarian kata kunci mencocokkan nama produk dan dapat dihapus',
    (tester) async {
      await tester.pumpWidget(
        buildSearchApp(repository: _FilterTestRepository()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('search-keyword')),
        'Kopi Banyuatis',
      );
      await tester.tap(find.byTooltip('Cari kata kunci'));
      await tester.pumpAndSettle();

      expect(find.text('Kopi Buleleng'), findsOneWidget);
      expect(find.text('Minuman Buleleng'), findsOneWidget);
      expect(find.text('Pie Susu Buleleng'), findsNothing);

      await tester.tap(find.byTooltip('Hapus kata kunci'));
      await tester.pumpAndSettle();
      final searchContext = tester.element(find.byType(SearchScreen));
      final provider = Provider.of<SearchProvider>(
        searchContext,
        listen: false,
      );
      expect(provider.keyword, isEmpty);
      expect(provider.results, hasLength(7));
    },
  );

  testWidgets('filter kategori hanya menampilkan UMKM dengan kategori itu', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSearchApp(repository: _FilterTestRepository()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter pencarian'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kerajinan').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();

    expect(find.text('Kerajinan Buleleng'), findsOneWidget);
    expect(find.text('Pie Susu Buleleng'), findsNothing);
    expect(find.text('Minuman Buleleng'), findsNothing);
  });

  testWidgets('tombol lokasi memilih kabupaten dari LocationService', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSearchApp(locationService: _GianyarLocationService()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Gunakan lokasi saya'));
    await tester.pumpAndSettle();

    expect(find.text('Gianyar'), findsOneWidget);
    expect(find.text('Kerajinan Ubud'), findsOneWidget);
    expect(find.text('Pie Susu Buleleng'), findsNothing);
  });
}

class _FilterTestRepository extends FakeUmkmRepository {
  static final _umkms = [
    _umkm(
      id: 'target',
      name: 'Pie Susu Buleleng',
      address: 'Jl. Ahmad Yani',
      productName: 'Pie Susu Original',
      price: 35000,
      promoPrice: 28000,
    ),
    _umkm(
      id: 'address',
      name: 'Pie Susu Gianyar',
      address: 'Jl. Raya Ubud',
      productName: 'Pie Susu Original',
      price: 35000,
      promoPrice: 28000,
    ),
    _umkm(
      id: 'menu',
      name: 'Kopi Buleleng',
      address: 'Jl. Ahmad Yani',
      productName: 'Kopi Banyuatis',
      price: 35000,
      promoPrice: 28000,
    ),
    _umkm(
      id: 'rating',
      name: 'Pie Rating Rendah',
      address: 'Jl. Ahmad Yani',
      productName: 'Pie Susu Original',
      price: 35000,
      promoPrice: 28000,
      avgRating: 3.8,
    ),
    _umkm(
      id: 'price',
      name: 'Pie Harga Tinggi',
      address: 'Jl. Ahmad Yani',
      productName: 'Pie Susu Original',
      price: 50000,
    ),
    _umkm(
      id: 'craft',
      name: 'Kerajinan Buleleng',
      address: 'Jl. Ahmad Yani',
      productName: 'Tas Rotan Bali',
      price: 55000,
      category: 'Kerajinan',
    ),
    _umkm(
      id: 'drink',
      name: 'Minuman Buleleng',
      address: 'Jl. Ahmad Yani',
      productName: 'Kopi Banyuatis',
      price: 20000,
      category: 'Minuman',
      additionalProductNames: ['Teh Herbal'],
    ),
  ];

  @override
  Future<List<Umkm>> searchUmkm({
    required String regency,
    required SearchFilter filter,
  }) async {
    return _umkms.where((umkm) => umkm.regency == regency).toList();
  }
}

Umkm _umkm({
  required String id,
  required String name,
  required String address,
  required String productName,
  required int price,
  int? promoPrice,
  double avgRating = 4.8,
  String category = 'Makanan',
  List<String> additionalProductNames = const [],
}) {
  return Umkm(
    id: id,
    ownerId: 'owner-$id',
    name: name,
    category: category,
    description: 'Deskripsi $name',
    address: address,
    regency: 'Buleleng',
    avgRating: avgRating,
    products: [
      Product(
        id: 'product-$id',
        umkmId: id,
        umkmName: name,
        name: productName,
        price: price,
        promoPrice: promoPrice,
        isKhas: true,
      ),
      for (var index = 0; index < additionalProductNames.length; index++)
        Product(
          id: 'product-$id-$index',
          umkmId: id,
          umkmName: name,
          name: additionalProductNames[index],
          price: price,
          isKhas: true,
        ),
    ],
  );
}

class _GianyarLocationService extends LocationService {
  @override
  Future<String> getCurrentRegency() async => 'Gianyar';
}
