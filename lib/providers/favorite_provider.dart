import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/umkm.dart';
import '../repositories/favorite_repository.dart';

class FavoriteProvider extends ChangeNotifier {
  FavoriteProvider(this._repo);
  final FavoriteRepository _repo;

  bool isLoading = false;
  String? errorMessage;
  List<Umkm> favorites = [];

  Future<void> loadFavorites() async {
    if (isLoading) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      favorites = await _repo.getFavorites();
    } catch (error) {
      errorMessage = error is AppException
          ? error.message
          : 'Terjadi kesalahan';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  bool isFavorite(String umkmId) => favorites.any((u) => u.id == umkmId);

  Future<bool> toggleFavorite(String umkmId) async {
    final wasFavorite = isFavorite(umkmId);
    errorMessage = null;

    try {
      if (wasFavorite) {
        await _repo.removeFavorite(umkmId);
      } else {
        await _repo.addFavorite(umkmId);
      }
      favorites = await _repo.getFavorites();
      notifyListeners();
      return true;
    } catch (error) {
      errorMessage = error is AppException
          ? error.message
          : 'Terjadi kesalahan';
      notifyListeners();
      return false;
    }
  }
}
