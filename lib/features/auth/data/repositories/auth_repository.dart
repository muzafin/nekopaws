import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nekopaws/core/services/prefs_service.dart';

// ============================================================
// AuthRepository — Tahap 1 (Tanpa Firebase/Google Sign In)
// File ini adalah stub untuk kompatibilitas arsitektur.
// Implementasi Firebase tersedia di tahap selanjutnya.
// ============================================================

class AuthRepository {
  AuthRepository();

  /// Stream auth state (stub — tidak terhubung Firebase)
  Stream<String?> get authStateChanges => Stream.value(
        PrefsService.instance.userId,
      );

  String? get currentUser => PrefsService.instance.userId;

  /// Login dengan email & password (dummy — tidak validasi server)
  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    await PrefsService.instance.saveAuth(
      userId: 'user_lokal_001',
      token: 'dummy_token_tahap1',
      name: email.split('@').first,
      email: email,
    );
    return true;
  }

  /// Registrasi (dummy)
  Future<bool> register(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    await PrefsService.instance.saveAuth(
      userId: 'user_lokal_001',
      token: 'dummy_token_tahap1',
      name: name,
      email: email,
    );
    return true;
  }

  /// Logout
  Future<void> logout() async {
    await PrefsService.instance.clearAuth();
  }

  /// Login Google (belum tersedia di Tahap 1)
  Future<bool> loginWithGoogle() async {
    throw UnimplementedError('Login Google tersedia di tahap selanjutnya.');
  }
}

// ============================================================
// Providers
// ============================================================

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

/// Provider auth state sederhana (stream userId)
final authStateProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});
