import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:nekopaws/core/services/prefs_service.dart';

// ============================================================
// AuthRepository — Menangani request otentikasi Firebase
// ============================================================

class AuthRepository {
  final FirebaseAuth _firebaseAuth;

  AuthRepository(this._firebaseAuth);

  /// State user saat ini (Reactive)
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
  
  User? get currentUser => _firebaseAuth.currentUser;

  /// Melakukan login
  Future<bool> login(String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // Simpan id lokal
        await PrefsService.instance.saveAuth(
          userId: credential.user!.uid,
          token: await credential.user!.getIdToken() ?? '',
        );
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('Email tidak terdaftar.');
      } else if (e.code == 'wrong-password') {
        throw Exception('Password salah.');
      } else if (e.code == 'invalid-email') {
        throw Exception('Format email tidak valid.');
      }
      throw Exception(e.message ?? 'Login gagal.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  /// Melakukan registrasi
  Future<bool> register(String name, String email, String password) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // Update nama
        await credential.user!.updateDisplayName(name);
        
        await PrefsService.instance.saveAuth(
          userId: credential.user!.uid,
          token: await credential.user!.getIdToken() ?? '',
        );
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception('Password terlalu lemah.');
      } else if (e.code == 'email-already-in-use') {
        throw Exception('Email sudah digunakan.');
      } else if (e.code == 'invalid-email') {
        throw Exception('Format email tidak valid.');
      }
      throw Exception(e.message ?? 'Register gagal.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  /// Melakukan logout
  Future<void> logout() async {
    await _firebaseAuth.signOut();
    await GoogleSignIn().signOut();
    await PrefsService.instance.clearAuth();
  }

  /// Melakukan login dengan Google
  Future<bool> loginWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        // User membatalkan proses login
        return false;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);

      if (userCredential.user != null) {
        // Simpan id lokal
        await PrefsService.instance.saveAuth(
          userId: userCredential.user!.uid,
          token: await userCredential.user!.getIdToken() ?? '',
          name: userCredential.user!.displayName,
          email: userCredential.user!.email,
        );
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'account-exists-with-different-credential') {
        throw Exception('Email ini sudah terdaftar dengan metode login lain.');
      }
      throw Exception(e.message ?? 'Login Google gagal.');
    } catch (e) {
      throw Exception('Terjadi kesalahan saat login Google: $e');
    }
  }
}

// ============================================================
// Providers
// ============================================================

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(firebaseAuthProvider));
});

/// Menyediakan akses langsung ke currentUser stream untuk auto-routing
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});
