import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/umkm.dart';
import '../repositories/product_repository.dart';
import '../repositories/umkm_repository.dart';
import '../services/location_service.dart';

class HomeProvider extends ChangeNotifier {
  HomeProvider(this._umkmRepo, this._productRepo, this._locationService);
  final UmkmRepository _umkmRepo;
  final ProductRepository _productRepo;
  final LocationService _locationService;

  bool isLoading = false;
  String? errorMessage;
  String regency = 'Buleleng';
  List<Umkm> recommended = [];
  List<Product> promos = [];

  Future<void> loadHome() async {}

  Future<void> changeRegency(String newRegency) async {}
}
