import 'package:shared_preferences/shared_preferences.dart';

// ============================================================
// PrefsService — Wrapper SharedPreferences
// Menyimpan: onboarding status, auth token, user data, theme pref
// ============================================================

class PrefsService {
  PrefsService._();
  static final PrefsService instance = PrefsService._();

  late SharedPreferences _prefs;
  bool _initialized = false;

  // ---- Keys ----
  static const _keyOnboardingDone = 'onboarding_done';
  static const _keyAuthToken = 'auth_token';
  static const _keyUserId = 'user_id';
  static const _keyUserName = 'user_name';
  static const _keyUserEmail = 'user_email';
  static const _keyDarkMode = 'dark_mode';
  static const _keyNotificationsEnabled = 'notifications_enabled';
  static const _keyFcmToken = 'fcm_token';

  /// Inisialisasi, panggil sekali di main()
  Future<void> init() async {
    if (!_initialized) {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
    }
  }

  SharedPreferences get _p {
    assert(_initialized, 'PrefsService belum diinisialisasi. Panggil init() dulu.');
    return _prefs;
  }

  /// Mengekspos raw SharedPreferences (gunakan dengan hati-hati)
  SharedPreferences get prefs => _p;

  // ---- Onboarding ----

  bool get isOnboardingDone => _p.getBool(_keyOnboardingDone) ?? false;

  Future<void> setOnboardingDone() =>
      _p.setBool(_keyOnboardingDone, true);

  // ---- Auth ----

  String? get authToken => _p.getString(_keyAuthToken);
  bool get isLoggedIn => authToken != null && authToken!.isNotEmpty;

  Future<void> saveAuthToken(String token) =>
      _p.setString(_keyAuthToken, token);

  Future<void> saveUserId(String id) =>
      _p.setString(_keyUserId, id);

  Future<void> saveUserName(String name) =>
      _p.setString(_keyUserName, name);

  Future<void> saveUserEmail(String email) =>
      _p.setString(_keyUserEmail, email);

  /// Menyimpan userId, token, dan secara opsional name dan email sekaligus
  Future<void> saveAuth({
    required String userId,
    required String token,
    String? name,
    String? email,
  }) async {
    await saveUserId(userId);
    await saveAuthToken(token);
    if (name != null) await saveUserName(name);
    if (email != null) await saveUserEmail(email);
  }

  String? get userId => _p.getString(_keyUserId);
  String? get userName => _p.getString(_keyUserName);
  String? get userEmail => _p.getString(_keyUserEmail);

  /// Hapus semua data auth saat logout
  Future<void> clearAuth() async {
    await Future.wait([
      _p.remove(_keyAuthToken),
      _p.remove(_keyUserId),
      _p.remove(_keyUserName),
      _p.remove(_keyUserEmail),
    ]);
  }

  // ---- Preferences ----

  bool get isDarkMode => _p.getBool(_keyDarkMode) ?? false;
  Future<void> setDarkMode(bool value) => _p.setBool(_keyDarkMode, value);

  bool get notificationsEnabled =>
      _p.getBool(_keyNotificationsEnabled) ?? true;
  Future<void> setNotificationsEnabled(bool value) =>
      _p.setBool(_keyNotificationsEnabled, value);

  // ---- FCM (Tahap 7) ----

  String? get fcmToken => _p.getString(_keyFcmToken);
  Future<void> saveFcmToken(String token) =>
      _p.setString(_keyFcmToken, token);

  // ---- Full clear (untuk testing) ----
  Future<void> clearAll() => _p.clear();
}
