import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nekopaws/core/services/prefs_service.dart';

class User {
  final String uid;
  final String email;
  final String displayName;
  User({required this.uid, required this.email, required this.displayName});
}

class AuthRepository {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();
  
  Stream<User?> get authStateChanges async* {
    if (PrefsService.instance.isLoggedIn) {
      yield User(
        uid: PrefsService.instance.userId ?? 'dummy_id',
        email: PrefsService.instance.userEmail ?? 'dummy@example.com',
        displayName: PrefsService.instance.userName ?? 'User',
      );
    } else {
      yield null;
    }
  }

  User? get currentUser {
    if (PrefsService.instance.isLoggedIn) {
      return User(
        uid: PrefsService.instance.userId ?? 'dummy_id',
        email: PrefsService.instance.userEmail ?? 'dummy@example.com',
        displayName: PrefsService.instance.userName ?? 'User',
      );
    }
    return null;
  }

  Future<bool> loginWithEmail(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    await PrefsService.instance.saveAuth(
      userId: 'dummy_user_id',
      token: 'dummy_token',
      email: email,
      name: 'Dummy User',
    );
    return true;
  }

  Future<bool> register({required String name, required String email, required String password}) async {
    await Future.delayed(const Duration(seconds: 1));
    await PrefsService.instance.saveAuth(
      userId: 'dummy_user_id',
      token: 'dummy_token',
      email: email,
      name: name,
    );
    return true;
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await PrefsService.instance.clearAuth();
  }

  Future<bool> loginWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));
    await PrefsService.instance.saveAuth(
      userId: 'google_user_id',
      token: 'google_dummy_token',
      name: 'Google User',
      email: 'google@example.com',
    );
    return true;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository.instance;
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});
