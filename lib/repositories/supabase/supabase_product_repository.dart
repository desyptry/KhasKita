import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_exception.dart';
import '../../models/product.dart';
import '../product_repository.dart';

class SupabaseProductRepository implements ProductRepository {
  SupabaseProductRepository([SupabaseClient? client])
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<List<Product>> getPromoProducts(String regency) async {
    try {
      final rows = await _client
          .from('products')
          .select(
            'id, umkm_id, name, price, promo_price, image_url, is_khas, umkm!inner(name, regency)',
          )
          .not('promo_price', 'is', null)
          .eq('umkm.regency', regency);

      return rows.map((row) {
        final umkm = row['umkm'] as Map;
        return _mapProduct(row, umkmName: umkm['name'] as String? ?? '');
      }).toList();
    } on PostgrestException catch (e) {
      throw AppException('Gagal memuat promo: ${e.message}');
    } catch (_) {
      throw AppException('Gagal memuat promo. Periksa koneksi internet Anda');
    }
  }

  @override
  Future<List<Product>> getProductsByUmkm(String umkmId) async {
    try {
      final umkm = await _client
          .from('umkm')
          .select('name')
          .eq('id', umkmId)
          .maybeSingle();
      final umkmName = umkm?['name'] as String? ?? '';

      final rows = await _client
          .from('products')
          .select('id, umkm_id, name, price, promo_price, image_url, is_khas')
          .eq('umkm_id', umkmId)
          .order('name');

      return rows.map((row) => _mapProduct(row, umkmName: umkmName)).toList();
    } on PostgrestException catch (e) {
      throw AppException('Gagal memuat barang: ${e.message}');
    } catch (_) {
      throw AppException('Gagal memuat barang. Periksa koneksi internet Anda');
    }
  }

  @override
  Future<void> createProduct(Product product) async {
    try {
      await _client.from('products').insert({
        'umkm_id': product.umkmId,
        'name': product.name,
        'price': product.price,
        'promo_price': product.promoPrice,
        'image_url': product.imageUrl,
        'is_khas': product.isKhas,
      });
    } on PostgrestException catch (e) {
      throw AppException('Gagal menyimpan barang: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal menyimpan barang. Periksa koneksi internet Anda',
      );
    }
  }

  @override
  Future<void> updateProduct(Product product) async {
    try {
      await _client
          .from('products')
          .update({
            'name': product.name,
            'price': product.price,
            'promo_price': product.promoPrice,
            'image_url': product.imageUrl,
            'is_khas': product.isKhas,
          })
          .eq('id', product.id);
    } on PostgrestException catch (e) {
      throw AppException('Gagal mengubah barang: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal mengubah barang. Periksa koneksi internet Anda',
      );
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    try {
      await _client.from('products').delete().eq('id', productId);
    } on PostgrestException catch (e) {
      throw AppException('Gagal menghapus barang: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal menghapus barang. Periksa koneksi internet Anda',
      );
    }
  }

  @override
  Future<String> uploadProductImage(String localPath) async {
    try {
      final file = File(localPath);
      final ext = localPath.split('.').last.toLowerCase();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
      await _client.storage.from('product-images').upload(fileName, file);

      return _client.storage.from('product-images').getPublicUrl(fileName);
    } on StorageException catch (e) {
      throw AppException('Gagal mengunggah foto: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal mengunggah foto. Periksa koneksi internet Anda',
      );
    }
  }

  Product _mapProduct(Map<String, dynamic> p, {required String umkmName}) {
    return Product(
      id: p['id'] as String,
      umkmId: p['umkm_id'] as String,
      umkmName: umkmName,
      name: p['name'] as String,
      price: (p['price'] as num).toInt(),
      promoPrice: (p['promo_price'] as num?)?.toInt(),
      imageUrl: p['image_url'] as String?,
      isKhas: (p['is_khas'] as bool?) ?? false,
    );
  }
}
