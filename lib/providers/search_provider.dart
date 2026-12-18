import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/search_filter.dart';
import '../models/umkm.dart';
import '../repositories/umkm_repository.dart';

class SearchProvider extends ChangeNotifier {
  SearchProvider(this._repo);
  final UmkmRepository _repo;

  bool isLoading = false;
  String? errorMessage;
  String regency = 'Buleleng';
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

  Future<void> applyFilter(SearchFilter newFilter) async {
    filter = newFilter;
    await search(regency);
  }

  bool _matchesFilter(Umkm umkm) {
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
