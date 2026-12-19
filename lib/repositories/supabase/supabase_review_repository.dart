import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/app_exception.dart';
import '../../models/review.dart';
import '../review_repository.dart';

class SupabaseReviewRepository implements ReviewRepository {
  SupabaseReviewRepository([SupabaseClient? client])
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<List<Review>> getReviewsByUmkm(String umkmId) async {
    try {
      final rows = await _client
          .from('reviews')
          .select(
            'id, umkm_id, rating, comment, created_at, profiles(name), umkm(name)',
          )
          .eq('umkm_id', umkmId)
          .order('created_at', ascending: false);

      return rows.map(_mapReview).toList();
    } on PostgrestException catch (e) {
      throw AppException('Gagal memuat review: ${e.message}');
    } catch (_) {
      throw AppException('Gagal memuat review. Periksa koneksi internet Anda');
    }
  }

  @override
  Future<List<Review>> getMyReviews() async {
    try {
      final uid = _client.auth.currentUser?.id;
      if (uid == null) return [];

      final rows = await _client
          .from('reviews')
          .select(
            'id, umkm_id, rating, comment, created_at, profiles(name), umkm(name)',
          )
          .eq('user_id', uid)
          .order('created_at', ascending: false);

      return rows.map(_mapReview).toList();
    } on PostgrestException catch (e) {
      throw AppException('Gagal memuat review Anda: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal memuat review Anda. Periksa koneksi internet Anda',
      );
    }
  }

  @override
  Future<void> addReview({
    required String umkmId,
    required int rating,
    required String comment,
  }) async {
    try {
      final uid = _client.auth.currentUser?.id;
      if (uid == null) throw AppException('Anda belum login');

      await _client.from('reviews').insert({
        'umkm_id': umkmId,
        'user_id': uid,
        'rating': rating,
        'comment': comment,
      });
    } on AppException {
      rethrow;
    } on PostgrestException catch (e) {
      throw AppException('Gagal mengirim review: ${e.message}');
    } catch (_) {
      throw AppException(
        'Gagal mengirim review. Periksa koneksi internet Anda',
      );
    }
  }

  Review _mapReview(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map?;
    final umkm = row['umkm'] as Map?;
    return Review(
      id: row['id'] as String,
      umkmId: row['umkm_id'] as String,
      umkmName: (umkm?['name'] as String?) ?? '',
      userName: (profile?['name'] as String?) ?? '',
      comment: row['comment'] as String,
      rating: (row['rating'] as num).toInt(),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
