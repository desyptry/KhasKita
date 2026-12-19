import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/search_filter.dart';
import '../models/umkm.dart';
import '../repositories/umkm_repository.dart';
import '../services/location_service.dart';

class SearchProvider extends ChangeNotifier {
  SearchProvider(this._repo, {LocationService? locationService})
    : _locationService = locationService ?? LocationService();

  final UmkmRepository _repo;
  final LocationService _locationService;

  bool isLoading = false;
  bool isLocating = false;
  String? errorMessage;
  String? locationError;
  String regency = 'Buleleng';
  String keyword = '';
  String? category;
  SearchFilter filter = const SearchFilter();
  List<Umkm> results = [];

  Future<void> loadInitial() => search(regency);

  Future<void> search(String newRegency) async {
    regency = newRegency;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final umkms = await _repo.searchUmkm(regency: regency, filter: filter);
      results = umkms.where(_matchesFilter).toList();
    } catch (error) {
      errorMessage = error is AppException
          ? error.message
          : 'Terjadi kesalahan';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchByKeyword(String newKeyword) async {
    keyword = newKeyword.trim();
    await search(regency);
  }

  Future<bool> useCurrentLocation() async {
    isLocating = true;
    locationError = null;
    notifyListeners();

    try {
      final currentRegency = await _locationService.getCurrentRegency();
      await search(currentRegency);
      return errorMessage == null;
    } catch (error) {
      locationError = error is AppException
          ? error.message
          : 'Lokasi tidak dapat ditentukan';
      return false;
    } finally {
      isLocating = false;
      notifyListeners();
    }
  }

  void setCategoryFilter(String? newCategory) {
    category = newCategory;
  }

  Future<void> applyFilter(SearchFilter newFilter) async {
    filter = newFilter;
    await search(regency);
  }

  bool _matchesFilter(Umkm umkm) {
    final normalizedKeyword = keyword.toLowerCase();
    if (normalizedKeyword.isNotEmpty &&
        !umkm.name.toLowerCase().contains(normalizedKeyword) &&
        !umkm.address.toLowerCase().contains(normalizedKeyword) &&
        !umkm.products.any(
          (product) => product.name.toLowerCase().contains(normalizedKeyword),
        )) {
      return false;
    }

    if (category != null && umkm.category != category) return false;

    final address = filter.address?.trim().toLowerCase();
    if (address != null &&
        address.isNotEmpty &&
        !umkm.address.toLowerCase().contains(address)) {
      return false;
    }
    if (filter.minRating != null && umkm.avgRating < filter.minRating!) {
      return false;
    }

    final menu = filter.menu?.trim().toLowerCase();
    if ((menu == null || menu.isEmpty) &&
        filter.minPrice == null &&
        filter.maxPrice == null) {
      return true;
    }

    return umkm.products.where((product) => product.isKhas).any((product) {
      if (menu != null &&
          menu.isNotEmpty &&
          !product.name.toLowerCase().contains(menu)) {
        return false;
      }

      final price = product.promoPrice ?? product.price;
      if (filter.minPrice != null && price < filter.minPrice!) {
        return false;
      }
      if (filter.maxPrice != null && price > filter.maxPrice!) {
        return false;
      }
      return true;
    });
  }
}
