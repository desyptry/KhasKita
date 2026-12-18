import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../repositories/review_repository.dart';

class ReviewFormProvider extends ChangeNotifier {
  ReviewFormProvider(this._repo);
  final ReviewRepository _repo;

  bool isLoading = false;
  String? errorMessage;

  Future<bool> submitReview({
    required String umkmId,
    required int rating,
    required String comment,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _repo.addReview(umkmId: umkmId, rating: rating, comment: comment);
      return true;
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
