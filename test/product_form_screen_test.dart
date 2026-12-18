import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaskita/core/app_routes.dart';
import 'package:khaskita/models/product.dart';
import 'package:khaskita/models/search_filter.dart';
import 'package:khaskita/models/umkm.dart';
import 'package:khaskita/providers/product_provider.dart';
import 'package:khaskita/repositories/product_repository.dart';
import 'package:khaskita/repositories/umkm_repository.dart';
import 'package:khaskita/screens/product/product_form_screen.dart';
import 'package:khaskita/screens/product/product_list_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('edit form keeps product fields and calls updateProduct', (
    tester,
  ) async {
    const umkm = Umkm(
      id: 'umkm-1',
      ownerId: 'owner-1',
      name: 'Usaha Saya',
      category: 'Makanan',
      description: '',
      address: '',
      regency: 'Buleleng',
    );
    const product = Product(
      id: 'product-1',
      umkmId: 'umkm-1',
      umkmName: 'Usaha Saya',
      name: 'Kue Bali',
      price: 25000,
      promoPrice: 20000,
      imageUrl: 'https://example.com/kue.jpg',
      isKhas: true,
    );
    final productRepository = _FakeProductRepository([product]);
    final provider = ProductProvider(
      _FakeUmkmRepository(umkm),
      productRepository,
    );
    Object? routeArgument;

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: const ProductListScreen(),
          onGenerateRoute: (settings) {
            if (settings.name == AppRoutes.productForm) {
              routeArgument = settings.arguments;
              return MaterialPageRoute<bool>(
                builder: (_) => const ProductFormScreen(),
              );
            }
            return null;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit barang'));
    await tester.pumpAndSettle();

    expect(routeArgument, same(product));
    expect(find.text('Edit Barang'), findsOneWidget);
    final fields = tester.widgetList<TextFormField>(find.byType(TextFormField));
    expect(fields.elementAt(0).controller!.text, 'Kue Bali');
    expect(fields.elementAt(1).controller!.text, '25000');
    expect(fields.elementAt(2).controller!.text, '20000');
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );

    await tester.enterText(find.byType(TextFormField).first, 'Kue Baru');
    await tester.drag(
      find.descendant(
        of: find.byType(ProductFormScreen),
        matching: find.byType(ListView),
      ),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(provider.productToEdit, isNull);
    expect(productRepository.createdProduct, isNull);
    expect(productRepository.updatedProduct, isNotNull);
    expect(productRepository.updatedProduct!.id, product.id);
    expect(productRepository.updatedProduct!.umkmId, product.umkmId);
    expect(productRepository.updatedProduct!.umkmName, product.umkmName);
    expect(productRepository.updatedProduct!.imageUrl, product.imageUrl);
    expect(productRepository.updatedProduct!.name, 'Kue Baru');
  });
}

class _FakeUmkmRepository implements UmkmRepository {
  _FakeUmkmRepository(this.umkm);

  final Umkm umkm;

  @override
  Future<Umkm?> getMyUmkm() async => umkm;

  @override
  Future<void> createUmkm(Umkm umkm) async => throw UnimplementedError();

  @override
  Future<void> deleteUmkm(String umkmId) async => throw UnimplementedError();

  @override
  Future<Umkm> getUmkmById(String umkmId) async => throw UnimplementedError();

  @override
  Future<List<Umkm>> getRecommendedUmkm(String regency) async =>
      throw UnimplementedError();

  @override
  Future<List<Umkm>> searchUmkm({
    required String regency,
    required SearchFilter filter,
  }) async => throw UnimplementedError();

  @override
  Future<void> updateUmkm(Umkm umkm) async => throw UnimplementedError();
}

class _FakeProductRepository implements ProductRepository {
  _FakeProductRepository(this.products);

  final List<Product> products;
  Product? createdProduct;
  Product? updatedProduct;

  @override
  Future<void> createProduct(Product product) async {
    createdProduct = product;
  }

  @override
  Future<void> updateProduct(Product product) async {
    updatedProduct = product;
  }

  @override
  Future<List<Product>> getPromoProducts(String regency) async =>
      throw UnimplementedError();

  @override
  Future<List<Product>> getProductsByUmkm(String umkmId) async => products;

  @override
  Future<void> deleteProduct(String productId) async =>
      throw UnimplementedError();

  @override
  Future<String> uploadProductImage(String localPath) async =>
      throw UnimplementedError();
}
