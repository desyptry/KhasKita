import '../../core/app_exception.dart';
import '../../models/app_user.dart';
import '../auth_repository.dart';
import 'dummy_data.dart';

class FakeAuthRepository implements AuthRepository {
  @override
  Future<AppUser?> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return DummyData.currentUser;
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (password != '123456') {
      throw AppException('Email atau password salah');
    }
    if (email == DummyData.demoUser.email) {
      DummyData.currentUser = DummyData.demoUser;
      return DummyData.demoUser;
    }
    if (email == DummyData.demoOwner.email) {
      DummyData.currentUser = DummyData.demoOwner;
      return DummyData.demoOwner;
    }
    throw AppException('Akun tidak ditemukan');
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newUser = AppUser(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      role: role,
    );
    DummyData.currentUser = newUser;
    return newUser;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    DummyData.currentUser = null;
  }
}
