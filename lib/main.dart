import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:workmanager/workmanager.dart';
import 'firebase_options.dart';
import 'package:nekopaws/core/services/notification_service.dart';
import 'package:nekopaws/core/services/prefs_service.dart';
import 'package:nekopaws/core/services/cat_fact_service.dart';
import 'app.dart';

// Background task handler — berjalan terpisah dari UI
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName == 'fetch_cat_fact') {
      try {
        // Ambil fakta kucing terbaru di background
        final fact = await CatFactService().fetchFact();
        // Simpan ke SharedPreferences untuk ditampilkan saat app dibuka
        final prefs = PrefsService.instance;
        await prefs.init();
        await prefs.prefs.setString('last_cat_fact', fact.fact);
      } catch (_) {}
    }
    return Future.value(true);
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inisialisasi SharedPreferences sebelum app jalan
  await PrefsService.instance.init();

  // Inisialisasi Notification Service
  await NotificationService.instance.init();

  // Inisialisasi WorkManager untuk background task harian
  await Workmanager().initialize(callbackDispatcher);
  // Daftarkan task harian — ambil fakta kucing baru setiap hari
  await Workmanager().registerPeriodicTask(
    'daily_cat_fact',
    'fetch_cat_fact',
    frequency: const Duration(hours: 24),
    constraints: Constraints(
      networkType: NetworkType.connected,
    ),
  );

  // Lock to portrait mode untuk mobile-first design
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar transparent untuk immersive splash
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  runApp(
    const ProviderScope(
      child: NekoPawsApp(),
    ),
  );
}
