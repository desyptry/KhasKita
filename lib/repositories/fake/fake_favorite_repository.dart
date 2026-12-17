import '../../models/umkm.dart';
import '../favorite_repository.dart';
import 'dummy_data.dart';

class FakeFavoriteRepository implements FavoriteRepository {
  @override
  Future<List<Umkm>> getFavorites() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return DummyData.umkms
        .where((u) => DummyData.favoriteUmkmIds.contains(u.id))
        .toList();
  }

  @override
  Future<void> addFavorite(String umkmId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    DummyData.favoriteUmkmIds.add(umkmId);
  }

  @override
  Future<void> removeFavorite(String umkmId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    DummyData.favoriteUmkmIds.remove(umkmId);
  }
}
