import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/product.dart';
import '../models/umkm.dart';
import '../repositories/product_repository.dart';
import '../repositories/umkm_repository.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._umkmRepo, this._productRepo);
  final UmkmRepository _umkmRepo;
  final ProductRepository _productRepo;

  bool isLoading = false;
  String? errorMessage;
  Umkm? myUmkm;
  List<Product> products = [];
  Product? productToEdit;

  Future<void> loadProducts() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      myUmkm = await _umkmRepo.getMyUmkm();
      products = myUmkm == null
          ? []
          : await _productRepo.getProductsByUmkm(myUmkm!.id);
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> saveProduct(Product product, {String? imagePath}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final imageUrl = imagePath == null
          ? product.imageUrl
          : await _productRepo.uploadProductImage(imagePath);
      final productToSave = Product(
        id: product.id,
        umkmId: product.umkmId,
        umkmName: product.umkmName,
        name: product.name,
        price: product.price,
        promoPrice: product.promoPrice,
        imageUrl: imageUrl,
        isKhas: product.isKhas,
      );

      if (product.id.isEmpty) {
        await _productRepo.createProduct(productToSave);
      } else {
        await _productRepo.updateProduct(productToSave);
      }
      return true;
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProduct(String productId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _productRepo.deleteProduct(productId);
      products.removeWhere((product) => product.id == productId);
      return true;
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
