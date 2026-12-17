import '../models/product.dart';

abstract class ProductRepository {
  /// Barang ber-promoPrice di kabupaten ini.
  Future<List<Product>> getPromoProducts(String regency);
  Future<List<Product>> getProductsByUmkm(String umkmId);
  Future<void> createProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(String productId);

  /// Mengunggah foto dan mengembalikan URL-nya.
  Future<String> uploadProductImage(String localPath);
}
