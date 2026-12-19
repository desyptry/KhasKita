import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_exception.dart';
import '../../models/product.dart';
import '../../models/umkm.dart';
import '../favorite_repository.dart';

class SupabaseFavoriteRepository implements FavoriteRepository {
  SupabaseFavoriteRepository([SupabaseClient? client])
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<List<Umkm>> getFavorites() async {
    try {
      final uid = _client.auth.currentUser?.id;
      if (uid == null) return [];

      final rows = await _client
          .from('favorites')
          .select(
            'umkm_id, umkm(id, owner_id, name, category, description, address, regency, products(*), reviews(rating))',
          )
          .eq('user_id', uid);

      return rows
          .map((row) => _mapUmkm(Map<String, dynamic>.from(row['umkm'] as Map)))
          .toList();
    } on PostgrestException catch (e) {
      throw AppException('Gagal memuat favorit: ${e.message}');
    } catch (_) {
      throw AppException('Gagal memuat favorit. Periksa koneksi internet Anda');
    }
  }

  @override
  Future<void> addFavorite(String umkmId) async {
    try {
      final uid = _client.auth.currentUser?.id;
      if (uid == null) throw AppException('Anda belum login');

      // Upsert aman dipanggil dua kali (primary key gabungan).
      await _client.from('favorites').upsert({
        'user_id': uid,
        'umkm_id': umkmId,
      });
    } on AppException {
      rethrow;
    } on PostgrestException catch (e) {
      throw AppException('Gagal menyimpan favorit: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal menyimpan favorit. Periksa koneksi internet Anda',
      );
    }
  }

  @override
  Future<void> removeFavorite(String umkmId) async {
    try {
      final uid = _client.auth.currentUser?.id;
      if (uid == null) return;

      await _client
          .from('favorites')
          .delete()
          .eq('user_id', uid)
          .eq('umkm_id', umkmId);
    } on PostgrestException catch (e) {
      throw AppException('Gagal menghapus favorit: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal menghapus favorit. Periksa koneksi internet Anda',
      );
    }
  }

  Umkm _mapUmkm(Map<String, dynamic> row) {
    final rawProducts = (row['products'] as List?) ?? const [];
    final rawReviews = (row['reviews'] as List?) ?? const [];

    final products = rawProducts
        .map((p) => _mapProduct(Map<String, dynamic>.from(p as Map), row))
        .toList();

    final ratings = rawReviews
        .map((r) => (r as Map)['rating'])
        .whereType<num>()
        .map((n) => n.toDouble())
        .toList();
    final avg = ratings.isEmpty
        ? 0.0
        : ratings.reduce((a, b) => a + b) / ratings.length;

    return Umkm(
      id: row['id'] as String,
      ownerId: row['owner_id'] as String,
      name: row['name'] as String,
      category: row['category'] as String,
      description: row['description'] as String,
      address: row['address'] as String,
      regency: row['regency'] as String,
      avgRating: avg,
      reviewCount: ratings.length,
      products: products,
    );
  }

  Product _mapProduct(Map<String, dynamic> p, Map<String, dynamic> umkmRow) {
    return Product(
      id: p['id'] as String,
      umkmId: p['umkm_id'] as String? ?? umkmRow['id'] as String,
      umkmName: umkmRow['name'] as String? ?? '',
      name: p['name'] as String,
      price: (p['price'] as num).toInt(),
      promoPrice: (p['promo_price'] as num?)?.toInt(),
      imageUrl: p['image_url'] as String?,
      isKhas: (p['is_khas'] as bool?) ?? false,
    );
  }
}
