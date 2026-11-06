import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:folio/core/theme/app_colors.dart';
import 'package:folio/core/theme/theme_provider.dart';
import 'package:folio/core/widgets/cinematic_book.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _brandController;

  late final AnimationController _wordmarkController;

  bool _hasError = false;
  bool _navigationScheduled = false;

  @override
  void initState() {
    super.initState();

    _brandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _wordmarkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      _brandController.forward();

      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      _wordmarkController.forward();

      await Future.delayed(const Duration(milliseconds: 350));

      if (!mounted || _navigationScheduled) return;

      final prefs = ref.read(sharedPreferencesProvider);
      final hasCompletedOnboarding =
          prefs.getBool('has_completed_onboarding') ?? false;

      _navigationScheduled = true;

      if (hasCompletedOnboarding) {
        context.go('/');
      } else {
        context.go('/onboarding');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  void _retry() {
    setState(() {
      _hasError = false;
      _navigationScheduled = false;
    });
    _brandController.reset();
    _wordmarkController.reset();
    _initializeApp();
  }

  @override
  void dispose() {
    _brandController.dispose();
    _wordmarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor = theme.scaffoldBackgroundColor;
    final inkColor = theme.colorScheme.onSurface;

    // Keep status/nav bar icons consistent with the launch background
    SystemChrome.setSystemUIOverlayStyle(
      theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    );

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: _hasError
            ? _buildErrorState(inkColor)
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CinematicBook(
                          animation: _brandController,
                          coverColor: theme.colorScheme.primary,
                          pageColor: theme.colorScheme.surface,
                          inkColor: inkColor,
                        )
                        .animate()
                        .fadeIn(duration: 800.ms, curve: Curves.easeOut)
                        .scale(
                          begin: const Offset(0.8, 0.8),
                          end: const Offset(1.0, 1.0),
                          duration: 1500.ms,
                          curve: Curves.easeOutCubic,
                        )
                        .slideY(
                          begin: 0.1,
                          end: 0,
                          duration: 1200.ms,
                          curve: Curves.easeOutCubic,
                        ),
                    const SizedBox(height: 32),
                    Column(
                          children: [
                            Text(
                              'Folio',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 8.0,
                                color: inkColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'A quieter way to read',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.mutedOliveAccent,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        )
                        .animate(controller: _wordmarkController)
                        .fadeIn(duration: 1000.ms, delay: 500.ms)
                        .slideY(
                          begin: 0.3,
                          end: 0.0,
                          duration: 1000.ms,
                          curve: Curves.easeOutCubic,
                        )
                        .blur(
                          begin: const Offset(4, 4),
                          end: Offset.zero,
                          duration: 800.ms,
                          delay: 500.ms,
                        ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildErrorState(Color inkColor) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.mutedOliveAccent,
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: TextStyle(
                color: inkColor,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Folio could not initialize. Please try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.mutedOliveAccent,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: _retry,
              style: OutlinedButton.styleFrom(
                foregroundColor: inkColor,
                side: BorderSide(color: inkColor.withValues(alpha: 0.3)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
