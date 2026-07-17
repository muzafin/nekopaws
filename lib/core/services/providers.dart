import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nekopaws/core/services/prefs_service.dart';
import 'package:nekopaws/features/cats/data/models/cat_models.dart';
import 'package:nekopaws/features/cats/data/repositories/cat_repository.dart';

// ============================================================
// Riverpod Providers — Tahap 2
// Menyediakan akses ke repositories dan services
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

/// Provider ThemeMode — bisa diubah dari ProfileScreen
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final isDark = PrefsService.instance.isDarkMode;
  return ThemeModeNotifier(isDark ? ThemeMode.dark : ThemeMode.light);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(super.initial);

  Future<void> toggle(bool isDark) async {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    await PrefsService.instance.setDarkMode(isDark);
  }
}

// ---- Repositories ----

/// Provider CatRepository
final catRepositoryProvider = Provider<CatRepository>((ref) {
  return CatRepository.instance;
});

/// Provider FeedingLogRepository
final feedingLogRepositoryProvider = Provider<FeedingLogRepository>((ref) {
  return FeedingLogRepository.instance;
});

/// Provider HealthRecordRepository
final healthRecordRepositoryProvider = Provider<HealthRecordRepository>((ref) {
  return HealthRecordRepository.instance;
});

// ---- Data Providers ----

/// Provider list kucing milik user yang sedang login
final catsProvider =
    FutureProvider.autoDispose<List<CatModel>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  return ref.read(catRepositoryProvider).getCatsByUser(userId);
});

/// Provider detail kucing berdasarkan ID
final catDetailProvider = FutureProvider.autoDispose
    .family<CatModel?, String>((ref, catId) async {
  return ref.read(catRepositoryProvider).getCatById(catId);
});

/// Provider feeding logs untuk satu kucing
final feedingLogsProvider = FutureProvider.autoDispose
    .family<List<FeedingLogModel>, String>((ref, catId) async {
  return ref.read(feedingLogRepositoryProvider).getLogsByCat(catId);
});

/// Provider health records untuk satu kucing
final healthRecordsProvider = FutureProvider.autoDispose
    .family<List<HealthRecordModel>, String>((ref, catId) async {
  return ref.read(healthRecordRepositoryProvider).getRecordsByCat(catId);
});

/// Provider jadwal vaksin yang akan datang (semua kucing)
final upcomingVaccinesProvider =
    FutureProvider.autoDispose<List<HealthRecordModel>>((ref) async {
  return ref.read(healthRecordRepositoryProvider).getUpcomingDue(withinDays: 30);
});

/// Provider jadwal makan yang pending (untuk WorkManager Tahap 4)
final pendingFeedingsProvider =
    FutureProvider.autoDispose<List<FeedingLogModel>>((ref) async {
  return ref.read(feedingLogRepositoryProvider).getPendingFeedings();
});
