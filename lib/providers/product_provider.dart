import 'package:flutter/material.dart';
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

  Future<void> loadProducts() async {}

  Future<bool> saveProduct(Product product, {String? imagePath}) async => true;

  Future<bool> deleteProduct(String productId) async => true;
}
