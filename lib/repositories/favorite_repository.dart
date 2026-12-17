import '../models/umkm.dart';

abstract class FavoriteRepository {
  Future<List<Umkm>> getFavorites();
  Future<void> addFavorite(String umkmId);
  Future<void> removeFavorite(String umkmId);
}
