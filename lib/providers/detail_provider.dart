import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/review.dart';
import '../models/umkm.dart';
import '../repositories/review_repository.dart';
import '../repositories/umkm_repository.dart';

class DetailProvider extends ChangeNotifier {
  DetailProvider(this._umkmRepo, this._reviewRepo);
  final UmkmRepository _umkmRepo;
  final ReviewRepository _reviewRepo;

  bool isLoading = false;
  String? errorMessage;
  Umkm? umkm;
  List<Review> reviews = [];

  Future<void> loadDetail(String umkmId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final loadedUmkm = await _umkmRepo.getUmkmById(umkmId);
      final loadedReviews = await _reviewRepo.getReviewsByUmkm(umkmId);
      umkm = loadedUmkm;
      reviews = loadedReviews;
    } catch (error) {
      errorMessage = error is AppException
          ? error.message
          : 'Terjadi kesalahan';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
