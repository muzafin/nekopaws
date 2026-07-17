import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nekopaws/core/services/prefs_service.dart';

// ============================================================
// Riverpod Providers — Tahap 1 (UI & Intent)
// Hanya menyediakan state ringan tanpa Database/Firebase
// ============================================================

// ---- Preferences ----

/// Provider PrefsService (sudah diinisialisasi sebelum runApp)
final prefsServiceProvider = Provider<PrefsService>((ref) {
  return PrefsService.instance;
});

/// Provider status onboarding
final isOnboardingDoneProvider = Provider<bool>((ref) {
  return ref.watch(prefsServiceProvider).isOnboardingDone;
});

/// Provider status login
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(prefsServiceProvider).isLoggedIn;
});

/// Provider user ID aktif
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(prefsServiceProvider).userId;
});
