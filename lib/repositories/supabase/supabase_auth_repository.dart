import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_exception.dart';
import '../../models/app_user.dart';
import '../auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseClient get _client => Supabase.instance.client;

  UserRole _parseRole(String? role) =>
      role == 'owner' ? UserRole.owner : UserRole.user;

  @override
  Future<AppUser?> getCurrentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final profile = await _client
        .from('profiles')
        .select('name, role')
        .eq('id', user.id)
        .maybeSingle();

    if (profile == null) return null;

    return AppUser(
      id: user.id,
      name: (profile['name'] as String?) ?? '',
      email: user.email ?? '',
      role: _parseRole(profile['role'] as String?),
    );
  }

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final appUser = await getCurrentUser();
      if (appUser == null) {
        throw AppException('Profil pengguna tidak ditemukan');
      }
      return appUser;
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        throw AppException('Email atau password salah');
      }
      throw AppException(e.message);
    } on PostgrestException catch (e) {
      // error query profiles (RLS, trigger belum jalan, dll.)
      throw AppException('Gagal mengambil profil: ${e.message}');
    } on AppException {
      rethrow;
    } catch (e) {
      // sementara debug: tampilkan error asli
      throw AppException('Gagal login: $e');
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      final roleStr = role == UserRole.owner ? 'owner' : 'user';
      final res = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'role': roleStr},
      );
      final user = res.user;
      if (user == null) {
        throw AppException('Pendaftaran gagal');
      }
      return AppUser(
        id: user.id,
        name: name,
        email: email,
        role: role,
      );
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('already registered') || msg.contains('already exists')) {
        throw AppException('Email sudah terdaftar');
      }
      throw AppException(e.message);
    } on AppException {
      rethrow;
    } catch (_) {
      throw AppException('Gagal mendaftar. Periksa koneksi internet Anda');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } catch (_) {
      throw AppException('Gagal logout');
    }
  }
}
