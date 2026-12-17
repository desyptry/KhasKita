import '../models/search_filter.dart';
import '../models/umkm.dart';

abstract class UmkmRepository {
  /// UMKM di kabupaten ini yang punya barang khas, urut rating tertinggi.
  Future<List<Umkm>> getRecommendedUmkm(String regency);

  /// Seperti di atas, lalu disaring dengan filter.
  Future<List<Umkm>> searchUmkm({
    required String regency,
    required SearchFilter filter,
  });

  Future<Umkm> getUmkmById(String umkmId);

  /// UMKM milik user yang login; null jika belum dibuat.
  Future<Umkm?> getMyUmkm();

  Future<void> createUmkm(Umkm umkm);
  Future<void> updateUmkm(Umkm umkm);
  Future<void> deleteUmkm(String umkmId);
}
