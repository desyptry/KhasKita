import '../../core/app_exception.dart';
import '../../models/search_filter.dart';
import '../../models/umkm.dart';
import '../umkm_repository.dart';
import 'dummy_data.dart';

class FakeUmkmRepository implements UmkmRepository {
  @override
  Future<List<Umkm>> getRecommendedUmkm(String regency) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final list = DummyData.umkms
        .where((u) =>
            u.regency == regency && u.products.any((p) => p.isKhas))
        .toList();
    list.sort((a, b) => b.avgRating.compareTo(a.avgRating));
    return list;
  }

  @override
  Future<List<Umkm>> searchUmkm({
    required String regency,
    required SearchFilter filter,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return DummyData.umkms.where((u) {
      if (u.regency != regency) return false;
      if (!u.products.any((p) => p.isKhas)) return false;
      if (filter.address != null &&
          filter.address!.isNotEmpty &&
          !u.address.toLowerCase().contains(filter.address!.toLowerCase())) {
        return false;
      }
      if (filter.minRating != null && u.avgRating < filter.minRating!) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<Umkm> getUmkmById(String umkmId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return DummyData.umkms.firstWhere(
      (u) => u.id == umkmId,
      orElse: () => throw AppException('UMKM tidak ditemukan'),
    );
  }

  @override
  Future<Umkm?> getMyUmkm() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final user = DummyData.currentUser;
    if (user == null) return null;
    for (final u in DummyData.umkms) {
      if (u.ownerId == user.id) return u;
    }
    return null;
  }

  @override
  Future<void> createUmkm(Umkm umkm) async {
    await Future.delayed(const Duration(milliseconds: 500));
    DummyData.umkms.add(umkm);
  }

  @override
  Future<void> updateUmkm(Umkm umkm) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = DummyData.umkms.indexWhere((u) => u.id == umkm.id);
    if (idx != -1) DummyData.umkms[idx] = umkm;
  }

  @override
  Future<void> deleteUmkm(String umkmId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    DummyData.umkms.removeWhere((u) => u.id == umkmId);
  }
}
