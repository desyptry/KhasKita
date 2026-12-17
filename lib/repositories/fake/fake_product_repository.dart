import '../../models/product.dart';
import '../product_repository.dart';
import 'dummy_data.dart';

class FakeProductRepository implements ProductRepository {
  @override
  Future<List<Product>> getPromoProducts(String regency) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final umkmIds = DummyData.umkms
        .where((u) => u.regency == regency)
        .map((u) => u.id)
        .toSet();
    return DummyData.products
        .where((p) => umkmIds.contains(p.umkmId) && p.promoPrice != null)
        .toList();
  }

  @override
  Future<List<Product>> getProductsByUmkm(String umkmId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return DummyData.products.where((p) => p.umkmId == umkmId).toList();
  }

  @override
  Future<void> createProduct(Product product) async {
    await Future.delayed(const Duration(milliseconds: 500));
    DummyData.products.add(product);
  }

  @override
  Future<void> updateProduct(Product product) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = DummyData.products.indexWhere((p) => p.id == product.id);
    if (idx != -1) DummyData.products[idx] = product;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    DummyData.products.removeWhere((p) => p.id == productId);
  }

  @override
  Future<String> uploadProductImage(String localPath) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return localPath;
  }
}
