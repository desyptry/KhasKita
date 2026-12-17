import 'package:flutter/material.dart';
import '../models/review.dart';
import '../models/umkm.dart';
import '../repositories/review_repository.dart';
import '../repositories/umkm_repository.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._umkmRepo, this._reviewRepo);
  final UmkmRepository _umkmRepo;
  final ReviewRepository _reviewRepo;

  bool isLoading = false;
  String? errorMessage;
  Umkm? myUmkm;
  List<Review> reviews = [];

  Future<void> loadDashboard() async {}

  Future<bool> saveUmkm(Umkm umkm) async => true;

  Future<bool> deleteUmkm() async => true;
}
