import 'package:flutter/material.dart';
import '../core/app_exception.dart';
import '../models/review.dart';
import '../models/umkm.dart';
import '../repositories/review_repository.dart';
import '../repositories/umkm_repository.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._umkmRepo, this._reviewRepo);
  final UmkmRepository _umkmRepo;
  final ReviewRepository _reviewRepo;

  static int _idCounter = 0;

  bool isLoading = false;
  String? errorMessage;
  Umkm? myUmkm;
  List<Review> reviews = [];

  String _generateUmkmId() {
    _idCounter += 1;
    return 'umkm-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  Future<void> loadDashboard() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      myUmkm = await _umkmRepo.getMyUmkm();
      if (myUmkm != null) {
        reviews = await _reviewRepo.getReviewsByUmkm(myUmkm!.id);
      } else {
        reviews = [];
      }
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Gagal memuat dashboard';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<bool> saveUmkm(Umkm umkm) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      if (myUmkm == null && umkm.id.isEmpty) {
        final newUmkm = Umkm(
          id: _generateUmkmId(),
          ownerId: umkm.ownerId,
          name: umkm.name,
          category: umkm.category,
          description: umkm.description,
          address: umkm.address,
          regency: umkm.regency,
          avgRating: umkm.avgRating,
          reviewCount: umkm.reviewCount,
          products: umkm.products,
        );
        await _umkmRepo.createUmkm(newUmkm);
      } else {
        await _umkmRepo.updateUmkm(umkm);
      }
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Gagal menyimpan UMKM';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteUmkm() async {
    final target = myUmkm;
    if (target == null) return false;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _umkmRepo.deleteUmkm(target.id);
      myUmkm = null;
      reviews = [];
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Gagal menghapus UMKM';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
