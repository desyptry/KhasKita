import 'package:flutter/material.dart';

import '../core/app_exception.dart';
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

  Future<void> loadHome() async {
    await _loadData(detectLocation: true);
  }

  Future<void> changeRegency(String newRegency) async {
    regency = newRegency;
    await _loadData(detectLocation: false);
  }

  Future<void> _loadData({required bool detectLocation}) async {
    isLoading = true;
    errorMessage = null;
    recommended = [];
    promos = [];
    notifyListeners();

    try {
      if (detectLocation) {
        regency = await _locationService.getCurrentRegency();
      }
      final loadedRecommended = await _umkmRepo.getRecommendedUmkm(regency);
      final loadedPromos = await _productRepo.getPromoProducts(regency);
      recommended = loadedRecommended;
      promos = loadedPromos;
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
    }

    isLoading = false;
    notifyListeners();
  }
}
