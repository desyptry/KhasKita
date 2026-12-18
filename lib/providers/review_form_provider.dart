import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../repositories/review_repository.dart';

class ReviewFormProvider extends ChangeNotifier {
  ReviewFormProvider(this._repo);
  final ReviewRepository _repo;

  bool isLoading = false;
  String? errorMessage;

  // Kirim review melalui repository dan kembalikan status keberhasilannya.
  Future<bool> submitReview({
    required String umkmId,
    required int rating,
    required String comment,
  }) async {
    // Mulai proses dan hapus pesan error dari pengiriman sebelumnya.
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Teruskan UMKM, rating, dan komentar ke kontrak repository.
      await _repo.addReview(umkmId: umkmId, rating: rating, comment: comment);
      return true;
    } catch (e) {
      // Simpan pesan kegagalan untuk ditampilkan oleh screen.
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
      return false;
    } finally {
      // Matikan loading dan perbarui tampilan setelah proses berakhir.
      isLoading = false;
      notifyListeners();
    }
  }
}
