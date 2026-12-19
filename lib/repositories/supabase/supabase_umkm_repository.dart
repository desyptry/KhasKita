import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_exception.dart';
import '../../models/product.dart';
import '../../models/search_filter.dart';
import '../../models/umkm.dart';
import '../umkm_repository.dart';

class SupabaseUmkmRepository implements UmkmRepository {
  SupabaseUmkmRepository([SupabaseClient? client])
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<List<Umkm>> getRecommendedUmkm(String regency) async {
    try {
      // Ambil UMKM di kabupaten ini beserta produknya, lalu saring yang punya barang khas.
      final rows = await _client
          .from('umkm')
          .select(
            'id, owner_id, name, category, description, address, regency, products(*), reviews(rating)',
          )
          .eq('regency', regency);

      final result =
          rows
              .map(_mapUmkmRow)
              .where((u) => u.products.any((p) => p.isKhas))
              .toList()
            ..sort((a, b) => b.avgRating.compareTo(a.avgRating));

      return result;
    } on PostgrestException catch (e) {
      throw AppException('Gagal memuat UMKM: ${e.message}');
    } catch (_) {
      throw AppException('Gagal memuat UMKM. Periksa koneksi internet Anda');
    }
  }

  @override
  Future<List<Umkm>> searchUmkm({
    required String regency,
    required SearchFilter filter,
  }) async {
    try {
      final rows = await _client
          .from('umkm')
          .select(
            'id, owner_id, name, category, description, address, regency, products(*), reviews(rating)',
          )
          .eq('regency', regency);

      var list = rows
          .map(_mapUmkmRow)
          .where((u) => u.products.any((p) => p.isKhas))
          .toList();

      if (filter.address != null && filter.address!.trim().isNotEmpty) {
        final q = filter.address!.toLowerCase();
        list = list.where((u) => u.address.toLowerCase().contains(q)).toList();
      }
      if (filter.menu != null && filter.menu!.trim().isNotEmpty) {
        final q = filter.menu!.toLowerCase();
        list = list
            .where(
              (u) => u.products.any((p) => p.name.toLowerCase().contains(q)),
            )
            .toList();
      }
      if (filter.minRating != null) {
        list = list.where((u) => u.avgRating >= filter.minRating!).toList();
      }
      if (filter.minPrice != null) {
        list = list
            .where(
              (u) => u.products.any(
                (p) => (p.promoPrice ?? p.price) >= filter.minPrice!,
              ),
            )
            .toList();
      }
      if (filter.maxPrice != null) {
        list = list
            .where(
              (u) => u.products.any(
                (p) => (p.promoPrice ?? p.price) <= filter.maxPrice!,
              ),
            )
            .toList();
      }

      list.sort((a, b) => b.avgRating.compareTo(a.avgRating));
      return list;
    } on PostgrestException catch (e) {
      throw AppException('Gagal mencari UMKM: ${e.message}');
    } catch (_) {
      throw AppException('Gagal mencari UMKM. Periksa koneksi internet Anda');
    }
  }

  @override
  Future<Umkm> getUmkmById(String umkmId) async {
    try {
      final row = await _client
          .from('umkm')
          .select(
            'id, owner_id, name, category, description, address, regency, products(*), reviews(rating)',
          )
          .eq('id', umkmId)
          .maybeSingle();

      if (row == null) {
        throw AppException('UMKM tidak ditemukan');
      }
      return _mapUmkmRow(row);
    } on AppException {
      rethrow;
    } on PostgrestException catch (e) {
      throw AppException('Gagal memuat detail UMKM: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal memuat detail UMKM. Periksa koneksi internet Anda',
      );
    }
  }

  @override
  Future<Umkm?> getMyUmkm() async {
    try {
      final uid = _client.auth.currentUser?.id;
      if (uid == null) return null;

      final row = await _client
          .from('umkm')
          .select(
            'id, owner_id, name, category, description, address, regency, products(*), reviews(rating)',
          )
          .eq('owner_id', uid)
          .maybeSingle();

      if (row == null) return null;
      return _mapUmkmRow(row);
    } on PostgrestException catch (e) {
      throw AppException('Gagal memuat UMKM Anda: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal memuat UMKM Anda. Periksa koneksi internet Anda',
      );
    }
  }

  @override
  Future<void> createUmkm(Umkm umkm) async {
    try {
      final uid = _client.auth.currentUser?.id;
      if (uid == null) throw AppException('Anda belum login');

      await _client.from('umkm').insert({
        'owner_id': uid,
        'name': umkm.name,
        'category': umkm.category,
        'description': umkm.description,
        'address': umkm.address,
        'regency': umkm.regency,
      });
    } on AppException {
      rethrow;
    } on PostgrestException catch (e) {
      throw AppException('Gagal menyimpan UMKM: ${e.message}');
    } catch (_) {
      throw AppException('Gagal menyimpan UMKM. Periksa koneksi internet Anda');
    }
  }

  @override
  Future<void> updateUmkm(Umkm umkm) async {
    try {
      await _client
          .from('umkm')
          .update({
            'name': umkm.name,
            'category': umkm.category,
            'description': umkm.description,
            'address': umkm.address,
            'regency': umkm.regency,
          })
          .eq('id', umkm.id);
    } on PostgrestException catch (e) {
      throw AppException('Gagal mengubah UMKM: ${e.message}');
    } catch (_) {
      throw AppException('Gagal mengubah UMKM. Periksa koneksi internet Anda');
    }
  }

  @override
  Future<void> deleteUmkm(String umkmId) async {
    try {
      await _client.from('umkm').delete().eq('id', umkmId);
    } on PostgrestException catch (e) {
      throw AppException('Gagal menghapus UMKM: ${e.message}');
    } catch (_) {
      throw AppException('Gagal menghapus UMKM. Periksa koneksi internet Anda');
    }
  }

  Umkm _mapUmkmRow(Map<String, dynamic> row) {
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
