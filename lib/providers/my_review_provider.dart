import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/review.dart';
import '../repositories/review_repository.dart';

class MyReviewProvider extends ChangeNotifier {
  MyReviewProvider(this._repo);
  final ReviewRepository _repo;

  bool isLoading = false;
  String? errorMessage;
  List<Review> reviews = [];

  Future<void> loadMyReviews() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      reviews = await _repo.getMyReviews();
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
    }

    isLoading = false;
    notifyListeners();
  }
}
