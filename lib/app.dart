import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/services/providers.dart';
import 'core/theme/app_theme.dart';

// ============================================================
// NekoPaws App Root
// ============================================================

class NekoPawsApp extends ConsumerWidget {
  const NekoPawsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reaktif terhadap perubahan theme dari ProfileScreen
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Nekopaws',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: AppRouter.router,
    );
  }
}
