import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio/features/onboarding/presentation/onboarding_screen.dart';
import 'package:folio/features/splash/presentation/splash_screen.dart';
import 'package:folio/core/theme/theme_provider.dart';
import 'package:folio/core/theme/app_colors.dart';
import 'package:folio/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Helpers ────────────────────────────────────────────────────────────────

Widget _wrapOnboarding({
  ThemeMode themeMode = ThemeMode.light,
  required SharedPreferences prefs,
  GoRouter? router,
}) {
  final testRouter =
      router ??
      GoRouter(
        initialLocation: '/onboarding',
        routes: [
          GoRoute(
            path: '/onboarding',
            builder: (context, state) => const OnboardingScreen(),
          ),
          GoRoute(
            path: '/',
            builder: (context, state) =>
                const Scaffold(body: Text('Home Screen')),
          ),
        ],
      );

  return ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: MaterialApp.router(
      routerConfig: testRouter,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
    ),
  );
}

Widget _wrapSplash({required SharedPreferences prefs, GoRouter? router}) {
  final testRouter =
      router ??
      GoRouter(
        initialLocation: '/splash',
        routes: [
          GoRoute(
            path: '/splash',
            builder: (context, state) => const SplashScreen(),
          ),
          GoRoute(
            path: '/onboarding',
            builder: (context, state) =>
                const Scaffold(body: Text('Onboarding Screen')),
          ),
          GoRoute(
            path: '/',
            builder: (context, state) =>
                const Scaffold(body: Text('Home Screen')),
          ),
        ],
      );

  return ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: MaterialApp.router(
      routerConfig: testRouter,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
    ),
  );
}

// ─── Onboarding Tests ────────────────────────────────────────────────────────

void main() {
  group('Onboarding Screen', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    testWidgets('Page 1 renders correct heading', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapOnboarding(prefs: prefs));
      await tester.pumpAndSettle();

      expect(find.text('Every book. One quiet space.'), findsOneWidget);
    });

    testWidgets('Next advances through all four pages', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapOnboarding(prefs: prefs));
      await tester.pumpAndSettle();

      expect(find.text('Every book. One quiet space.'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Make every page yours.'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Settle into the story.'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Your good name'), findsWidgets);
    });

    testWidgets('Back navigates to previous page', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapOnboarding(prefs: prefs));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Make every page yours.'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Every book. One quiet space.'), findsOneWidget);
    });

    testWidgets('Skip completes onboarding and navigates to Home', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapOnboarding(prefs: prefs));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Home Screen'), findsOneWidget);
      expect(prefs.getBool('has_completed_onboarding'), isTrue);
    });

    testWidgets('Start reading on the last page completes onboarding', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapOnboarding(prefs: prefs));
      await tester.pumpAndSettle();

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }

      expect(find.text('Start reading'), findsOneWidget);

      await tester.tap(find.text('Start reading'));
      await tester.pumpAndSettle();

      expect(find.text('Home Screen'), findsOneWidget);
      expect(prefs.getBool('has_completed_onboarding'), isTrue);
    });

    testWidgets('Completion persists to SharedPreferences', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapOnboarding(prefs: prefs));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      final storedValue = prefs.getBool('has_completed_onboarding');
      expect(storedValue, isTrue);
    });

    testWidgets('Rapid taps on Skip do not cause duplicate navigation', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapOnboarding(prefs: prefs));
      await tester.pumpAndSettle();

      final skipFinder = find.text('Skip');
      await tester.tap(skipFinder);
      await tester.tap(skipFinder);
      await tester.tap(skipFinder);
      await tester.pumpAndSettle();

      expect(find.text('Home Screen'), findsOneWidget);
    });

    testWidgets('Light theme renders correct scaffold background color', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapOnboarding(prefs: prefs, themeMode: ThemeMode.light),
      );
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, AppColors.canvas);
    });

    testWidgets('Dark theme renders correct scaffold background color', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapOnboarding(prefs: prefs, themeMode: ThemeMode.dark),
      );
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, AppColors.darkCanvas);
    });

    testWidgets('Back button is hidden on page 1', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapOnboarding(prefs: prefs));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Back'), findsNothing);
    });

    testWidgets('Back button is visible on page 2', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapOnboarding(prefs: prefs));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Back'), findsOneWidget);
    });
  });

  // ─── Splash Screen Tests ────────────────────────────────────────────────────

  group('Splash Screen — routing', () {
    testWidgets('First launch routes to Onboarding', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(_wrapSplash(prefs: prefs));
      // Pump past animations (≈500 ms total)
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.text('Onboarding Screen'), findsOneWidget);
    });

    testWidgets('Returning user routes to Home', (tester) async {
      SharedPreferences.setMockInitialValues({
        'has_completed_onboarding': true,
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(_wrapSplash(prefs: prefs));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.text('Home Screen'), findsOneWidget);
    });
  });

  // ─── Theme Tests ─────────────────────────────────────────────────────────────

  group('AppTheme', () {
    test('Light theme has correct tokens', () {
      final theme = AppTheme.lightTheme;
      expect(theme.colorScheme.primary, AppColors.primaryInk);
      expect(theme.scaffoldBackgroundColor, AppColors.canvas);
      expect(theme.cardColor, AppColors.cardSurface);
    });

    test('Dark theme has correct tokens', () {
      final theme = AppTheme.darkTheme;
      expect(theme.colorScheme.primary, AppColors.darkPrimaryInk);
      expect(theme.scaffoldBackgroundColor, AppColors.darkCanvas);
      expect(theme.cardColor, AppColors.darkCardSurface);
    });
  });
}
