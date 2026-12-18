import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo);
  final AuthRepository _repo;

  bool isLoading = false;
  String? errorMessage;
  AppUser? user;

  Future<void> checkSession() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      user = await _repo.getCurrentUser();
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      user = await _repo.login(email: email, password: password);
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Gagal login';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      user = await _repo.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Gagal daftar';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> logout() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _repo.logout();
      user = null;
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e is AppException ? e.message : 'Gagal logout';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
