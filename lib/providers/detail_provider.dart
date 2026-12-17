import 'package:flutter/material.dart';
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

  Future<void> loadDetail(String umkmId) async {}
}
