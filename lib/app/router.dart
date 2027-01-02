import 'package:flutter/material.dart';
import 'package:folio/features/discover/discover_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:folio/core/theme/folio_ui.dart';
import 'package:folio/core/widgets/scaffold_with_nav_bar.dart';
import 'package:folio/features/home/home_screen.dart';
import 'package:folio/features/library/presentation/library_screen.dart';
import 'package:folio/features/settings/settings_screen.dart';
import 'package:folio/features/settings/license_screen.dart';
import 'package:folio/features/library/presentation/reader_screen.dart';
import 'package:folio/features/splash/presentation/splash_screen.dart';
import 'package:folio/features/onboarding/presentation/onboarding_screen.dart';
import 'package:folio/features/library/presentation/document_details_screen.dart';
import 'package:folio/features/library/presentation/import_screen.dart';

import 'package:folio/features/favorites/favorites_screen.dart';
import 'package:folio/features/library/presentation/bookmarks_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _sectionNavigatorKeyHome = GlobalKey<NavigatorState>(
  debugLabel: 'sectionHome',
);
final _sectionNavigatorKeyLibrary = GlobalKey<NavigatorState>(
  debugLabel: 'sectionLibrary',
);
final _sectionNavigatorKeyFavorites = GlobalKey<NavigatorState>(
  debugLabel: 'sectionFavorites',
);
final _sectionNavigatorKeySettings = GlobalKey<NavigatorState>(
  debugLabel: 'sectionSettings',
);

/// The one way screens arrive: fade in while sliding a short way, and the
/// screen underneath settles back slightly.
CustomTransitionPage<void> _smooth(GoRouterState state, Widget child, {Offset from = const Offset(0.08, 0)}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: FolioUi.medium,
    reverseTransitionDuration: FolioUi.fast,
    transitionsBuilder: (context, animation, secondary, child) {
      final enter = CurvedAnimation(parent: animation, curve: FolioUi.curve, reverseCurve: Curves.easeInCubic);
      final under = CurvedAnimation(parent: secondary, curve: FolioUi.curve);
      return ScaleTransition(
        scale: Tween(begin: 1.0, end: 0.97).animate(under),
        child: FadeTransition(
          opacity: enter,
          child: SlideTransition(position: Tween(begin: from, end: Offset.zero).animate(enter), child: child),
        ),
      );
    },
  );
}

final goRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: _sectionNavigatorKeyHome,
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _sectionNavigatorKeyLibrary,
          routes: [
            GoRoute(
              path: '/library',
              builder: (context, state) => const LibraryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _sectionNavigatorKeyFavorites,
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (context, state) =>
                  const FavoritesScreen(isStandalone: true),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _sectionNavigatorKeySettings,
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/bookmarks',
      pageBuilder: (context, state) => _smooth(state, const BookmarksScreen()),
    ),
    GoRoute(
      path: '/licenses',
      pageBuilder: (context, state) => _smooth(state, const PremiumLicenseScreen()),
    ),
    GoRoute(
      path: '/licenses/detail',
      pageBuilder: (context, state) => _smooth(state, LicenseDetailScreen(package: state.extra as PackageLicenseData)),
    ),
    GoRoute(
      path: '/reader/:id',
      pageBuilder: (context, state) {
        final bookId = state.pathParameters['id']!;
        return CustomTransitionPage(
          key: state.pageKey,
          child: ReaderScreen(bookId: bookId),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeOutCubic)
                  .animate(animation),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOutExpo),
                ),
                child: child,
              ),
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/document/:id',
      pageBuilder: (context, state) => _smooth(state, DocumentDetailsScreen(bookId: state.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/discover',
      pageBuilder: (context, state) => _smooth(state, const DiscoverScreen()),
    ),
    GoRoute(
      path: '/import',
      pageBuilder: (context, state) => _smooth(state, const ImportScreen(), from: const Offset(0, 0.14)),
    ),
  ],
);
