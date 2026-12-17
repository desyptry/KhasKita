import 'package:flutter/material.dart';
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
  }) async =>
      true;
}
