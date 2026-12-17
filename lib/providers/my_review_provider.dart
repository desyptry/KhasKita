import 'package:flutter/material.dart';
import '../models/review.dart';
import '../repositories/review_repository.dart';

class MyReviewProvider extends ChangeNotifier {
  MyReviewProvider(this._repo);
  final ReviewRepository _repo;

  bool isLoading = false;
  String? errorMessage;
  List<Review> reviews = [];

  Future<void> loadMyReviews() async {}
}
