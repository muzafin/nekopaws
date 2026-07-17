import 'package:nekopaws/core/services/prefs_service.dart';

// ============================================================
// AuthRepository — Tahap 1 (Tanpa Firebase)
// Login sederhana menyimpan sesi ke SharedPreferences
// ============================================================

class AuthRepository {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();

  /// Login sederhana dengan email & password (dummy — tidak validasi server)
  Future<bool> loginWithEmail(String email, String password) async {
    // Simulasi delay jaringan
    await Future.delayed(const Duration(milliseconds: 500));

    // Simpan sesi login ke SharedPreferences
    final prefs = PrefsService.instance;
    await prefs.saveAuth(
      userId: 'user_lokal_001',
      token: 'dummy_token_tahap1',
      name: email.split('@').first,
      email: email,
    );
    return true;
  }

  /// Login dengan Google (belum tersedia di Tahap 1)
  Future<bool> loginWithGoogle() async {
    // Belum diimplementasikan pada tahap ini
    throw UnimplementedError('Login Google tersedia di tahap selanjutnya.');
  }

  /// Register baru (dummy — data disimpan lokal)
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final prefs = PrefsService.instance;
    await prefs.saveAuth(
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
}
