import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/auth_screens.dart';
import '../features/about/presentation/about_screen.dart';
import '../features/carbon_tracker/presentation/carbon_tracker_screen.dart';
import '../features/certifications/presentation/certifications_screen.dart';
import '../features/challenges/presentation/challenges_screen.dart';
import '../features/community/presentation/community_screen.dart';
import '../features/contact/presentation/contact_screen.dart';
import '../features/eco_products/presentation/eco_products_screen.dart';
import '../features/education/presentation/education_screen.dart';
import '../features/energy/presentation/energy_screen.dart';
import '../features/gallery/presentation/gallery_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/recipes/presentation/recipes_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/travel/presentation/travel_screen.dart';
import '../features/waste_tracker/presentation/waste_tracker_screen.dart';
import '../shared/widgets/adaptive_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ValueNotifier(0);
  var disposed = false;

  ref.listen<AuthState>(authControllerProvider, (previous, next) {
    final shouldRefresh =
        previous == null ||
        previous.user != next.user ||
        previous.isRestoring != next.isRestoring;

    if (!shouldRefresh) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!disposed) {
        refreshListenable.value++;
      }
    });
  });
  ref.onDispose(() {
    disposed = true;
    refreshListenable.dispose();
  });

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: false,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final isAuthenticated = authState.user != null;
      final publicPaths = {
        '/splash',
        '/onboarding',
        '/login',
        '/register',
        '/forgot-password',
        '/verify-otp',
      };
      final isPublic = publicPaths.contains(state.uri.path);

      if (authState.isRestoring) {
        return state.uri.path == '/splash' ? null : '/splash';
      }
      if (!isAuthenticated && !isPublic) {
        return '/login';
      }
      if (isAuthenticated && isPublic) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _fadePage(state, const SplashScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            _fadePage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _slidePage(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) =>
            _slidePage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (context, state) =>
            _slidePage(state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: '/verify-otp',
        pageBuilder: (context, state) =>
            _slidePage(state, const VerifyOtpScreen()),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) =>
            AdaptiveShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                _fadePage(state, const HomeScreen()),
          ),
          GoRoute(
            path: '/carbon',
            pageBuilder: (context, state) =>
                _fadePage(state, const CarbonTrackerScreen()),
          ),
          GoRoute(
            path: '/challenges',
            pageBuilder: (context, state) =>
                _fadePage(state, const ChallengesScreen()),
          ),
          GoRoute(
            path: '/products',
            pageBuilder: (context, state) =>
                _fadePage(state, const EcoProductsScreen()),
          ),
          GoRoute(
            path: '/community',
            pageBuilder: (context, state) =>
                _fadePage(state, const CommunityScreen()),
          ),
          GoRoute(
            path: '/waste',
            pageBuilder: (context, state) =>
                _fadePage(state, const WasteTrackerScreen()),
          ),
          GoRoute(
            path: '/recipes',
            pageBuilder: (context, state) =>
                _fadePage(state, const RecipesScreen()),
          ),
          GoRoute(
            path: '/travel',
            pageBuilder: (context, state) =>
                _fadePage(state, const TravelScreen()),
          ),
          GoRoute(
            path: '/education',
            pageBuilder: (context, state) =>
                _fadePage(state, const EducationScreen()),
          ),
          GoRoute(
            path: '/certifications',
            pageBuilder: (context, state) =>
                _fadePage(state, const CertificationsScreen()),
          ),
          GoRoute(
            path: '/energy',
            pageBuilder: (context, state) =>
                _fadePage(state, const EnergyScreen()),
          ),
          GoRoute(
            path: '/gallery',
            pageBuilder: (context, state) =>
                _fadePage(state, const GalleryScreen()),
          ),
          GoRoute(
            path: '/about',
            pageBuilder: (context, state) =>
                _fadePage(state, const AboutScreen()),
          ),
          GoRoute(
            path: '/contact',
            pageBuilder: (context, state) =>
                _fadePage(state, const ContactScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                _fadePage(state, const ProfileScreen()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                _fadePage(state, const SettingsScreen()),
          ),
        ],
      ),
    ],
  );
});

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final offset = Tween<Offset>(
        begin: const Offset(0.06, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return SlideTransition(
        position: offset,
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}
