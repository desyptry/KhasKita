import 'package:flutter/material.dart';
import '../models/umkm.dart';
import '../repositories/favorite_repository.dart';

class FavoriteProvider extends ChangeNotifier {
  FavoriteProvider(this._repo);
  final FavoriteRepository _repo;

  bool isLoading = false;
  String? errorMessage;
  List<Umkm> favorites = [];

  Future<void> loadFavorites() async {}

  bool isFavorite(String umkmId) =>
      favorites.any((u) => u.id == umkmId);

  Future<bool> toggleFavorite(String umkmId) async => true;
}
