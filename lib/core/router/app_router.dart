import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/services/prefs_service.dart';
import 'package:nekopaws/features/adoption/presentation/adoption_screen.dart';
import 'package:nekopaws/features/auth/presentation/login_screen.dart';
import 'package:nekopaws/features/auth/presentation/register_screen.dart';
import 'package:nekopaws/features/cats/presentation/add_cat_screen.dart';
import 'package:nekopaws/features/cats/presentation/add_feeding_screen.dart';
import 'package:nekopaws/features/cats/presentation/add_health_record_screen.dart';
import 'package:nekopaws/features/cats/presentation/cat_detail_screen.dart';
import 'package:nekopaws/features/cats/presentation/cats_dashboard_screen.dart';
import 'package:nekopaws/features/community/presentation/community_screen.dart';
import 'package:nekopaws/features/community/presentation/report_stray_screen.dart';
import 'package:nekopaws/features/community/presentation/bookmark_screen.dart';
import 'package:nekopaws/features/dashboard/presentation/dashboard_screen.dart';
import 'package:nekopaws/features/onboarding/presentation/onboarding_screen.dart';
import 'package:nekopaws/features/profile/presentation/profile_screen.dart';
import 'package:nekopaws/features/splash/presentation/splash_screen.dart';

// ============================================================
// NekoPaws App Router (GoRouter)
// Redirect Logic:
//   1. Splash → cek PrefsService
//   2. Onboarding belum selesai → /onboarding
//   3. Belum login → /login
//   4. Sudah login → /cats (home)
// ============================================================

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorCatsKey = GlobalKey<NavigatorState>(debugLabel: 'shellCats');
final _shellNavigatorCommunityKey = GlobalKey<NavigatorState>(debugLabel: 'shellCommunity');
final _shellNavigatorAdoptionKey = GlobalKey<NavigatorState>(debugLabel: 'shellAdoption');
final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(debugLabel: 'shellProfile');

class AppRouter {
  static const splashRoute = '/';
  static const onboardingRoute = '/onboarding';
  static const loginRoute = '/login';
  static const registerRoute = '/register';
  static const homeRoute = '/cats'; // Default home is cats dashboard

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: splashRoute,
    redirect: (context, state) {
      final prefs = PrefsService.instance;
      final onSplash = state.matchedLocation == splashRoute;

      // Selalu izinkan splash screen muncul dulu
      if (onSplash) return null;

      // Cek onboarding
      if (!prefs.isOnboardingDone) {
        if (state.matchedLocation != onboardingRoute) {
          return onboardingRoute;
        }
        return null;
      }

      // Cek auth
      final isLoggedIn = prefs.isLoggedIn;
      final onAuth = state.matchedLocation == loginRoute ||
          state.matchedLocation == registerRoute;

      if (!isLoggedIn && !onAuth) return loginRoute;
      if (isLoggedIn && onAuth) return homeRoute;

      return null;
    },
    routes: [
      GoRoute(
        path: splashRoute,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: onboardingRoute,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: loginRoute,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: registerRoute,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/add-cat',
        builder: (context, state) => const AddCatScreen(),
      ),
      GoRoute(
        path: '/cat/:id',
        builder: (context, state) => CatDetailScreen(
          catId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/cat/:id/add-feeding',
        builder: (context, state) => AddFeedingScreen(
          catId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/cat/:id/add-health',
        builder: (context, state) => AddHealthRecordScreen(
          catId: state.pathParameters['id']!,
        ),
      ),

      // StatefulShellRoute untuk Dashboard (Bottom Nav)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return DashboardScreen(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Kucingku
          StatefulShellBranch(
            navigatorKey: _shellNavigatorCatsKey,
            routes: [
              GoRoute(
                path: '/cats',
                builder: (context, state) => const CatsDashboardScreen(),
              ),
            ],
          ),
          // Branch 1: Komunitas
          StatefulShellBranch(
            navigatorKey: _shellNavigatorCommunityKey,
            routes: [
              GoRoute(
                path: '/community',
                builder: (context, state) => const CommunityScreen(),
                routes: [
                  GoRoute(
                    path: 'report',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const ReportStrayScreen(),
                  ),
                  GoRoute(
                    path: 'bookmarks',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const BookmarkScreen(),
                  ),
                ],
              ),
            ],
          ),
          // Branch 2: Adopsi
          StatefulShellBranch(
            navigatorKey: _shellNavigatorAdoptionKey,
            routes: [
              GoRoute(
                path: '/adoption',
                builder: (context, state) => const AdoptionScreen(),
              ),
            ],
          ),
          // Branch 3: Profil
          StatefulShellBranch(
            navigatorKey: _shellNavigatorProfileKey,
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
