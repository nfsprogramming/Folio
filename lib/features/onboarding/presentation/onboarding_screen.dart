import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio/core/theme/app_colors.dart';
import 'package:folio/core/theme/theme_provider.dart';
import 'package:folio/core/profile/profile.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final _name = TextEditingController();
  bool _isSaving = false;
  bool _navigationDone = false;
  String? _errorMessage;

  @override
  void dispose() {
    _pageController.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    if (_isSaving || _navigationDone) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final prefs = ref.read(sharedPreferencesProvider);
      if (_name.text.trim().isNotEmpty) await ref.read(profileProvider.notifier).setName(_name.text);
      final success = await prefs.setBool('has_completed_onboarding', true);

      if (!mounted) return;

      if (success) {
        _navigationDone = true;
        context.go('/');
      } else {
        setState(() {
          _isSaving = false;
          _errorMessage = 'Could not save preferences. Please try again.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = 'An error occurred. Please try again.';
        });
      }
    }
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // Handle Android system back: go to previous page or do nothing on page 0
  Future<bool> _onPopInvokedRaw() async {
    if (_currentPage > 0) {
      _prevPage();
      return false; // Prevent pop
    }
    // On page 0 — allow the system to close onboarding naturally
    // (user reached onboarding from a fresh install so there's no
    //  previous Flutter route — the OS will handle the back press)
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final inkColor = theme.colorScheme.onSurface;

    SystemChrome.setSystemUIOverlayStyle(
      isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _onPopInvokedRaw();
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              // ── Header ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back button — only shown from page 1 onwards
                    if (_currentPage > 0)
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: theme.colorScheme.onSurface,
                        ),
                        onPressed: _prevPage,
                        tooltip: 'Back',
                      )
                    else
                      const SizedBox(width: 48),

                    // Wordmark
                    Text(
                      'Folio',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: inkColor,
                      ),
                    ),

                    // Spacer to balance the back button
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // ── Error Banner ───────────────────────────────────────
              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 4,
                  ),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    border: Border.all(
                      color: Colors.red.withValues(alpha: 0.3),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red[700],
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red[700], height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Pages ──────────────────────────────────────────────
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                      _errorMessage = null;
                    });
                  },
                  children: [
                    _buildPageOne(isDark, theme),
                    _buildPageTwo(isDark, theme),
                    _buildPageThree(isDark, theme),
                    _buildNamePage(theme),
                  ],
                ),
              ),

              // ── Bottom Controls ────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: _currentPage == 3
                      ? _buildFinalControls(inkColor, theme)
                      : _buildNextControls(inkColor, theme),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Controls ──────────────────────────────────────────────────────────────

  Widget _buildNextControls(Color inkColor, ThemeData theme) {
    return Row(
      key: const ValueKey('next_controls'),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: _isSaving ? null : _completeOnboarding,
          child: Text(
            'Skip',
            style: TextStyle(
              color: AppColors.mutedOliveAccent,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Row(
          children: [
            _buildPageIndicator(theme),
            const SizedBox(width: 24),
            ElevatedButton(
              onPressed: _nextPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: inkColor,
                foregroundColor: theme.colorScheme.surface,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text('Next', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFinalControls(Color inkColor, ThemeData theme) {
    return Column(
      key: const ValueKey('final_controls'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildPageIndicator(theme),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _completeOnboarding,
            style: ElevatedButton.styleFrom(
              backgroundColor: inkColor,
              foregroundColor: theme.colorScheme.surface,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSaving
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.surface,
                    ),
                  )
                : const Text(
                    'Start reading',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildPageIndicator(ThemeData theme) {
    final activeColor = theme.colorScheme.onSurface;
    final inactiveColor = theme.colorScheme.onSurface.withValues(alpha: 0.2);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 8,
          width: _currentPage == index ? 24 : 8,
          decoration: BoxDecoration(
            color: _currentPage == index ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  // ── Page Base ─────────────────────────────────────────────────────────────

  Widget _buildPageBase({
    required Widget illustration,
    required String title,
    required String description,
    required ThemeData theme,
  }) {
    final inkColor = theme.colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        children: [
          Expanded(flex: 3, child: Center(child: illustration)),
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: inkColor,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.mutedOliveAccent,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Page 1: Your Library ──────────────────────────────────────────────────

  Widget _buildPageOne(bool isDark, ThemeData theme) {
    final cardColor = theme.cardColor;
    final borderColor = theme.colorScheme.outline.withValues(alpha: 0.15);

    return _buildPageBase(
      theme: theme,
      title: 'Every book. One quiet space.',
      description: 'Bring your PDFs together in a personal library, stored locally on your device.',
      illustration: Stack(
        alignment: Alignment.center,
        children: [
          // Background card (back)
          Transform.translate(
            offset: const Offset(16, -18),
            child: Transform.rotate(
              angle: 0.1,
              child: _buildDocumentCard(
                cardColor,
                borderColor,
                theme,
                opacity: 0.45,
              ),
            ),
          ),
          // Middle card
          Transform.translate(
            offset: const Offset(-10, -9),
            child: Transform.rotate(
              angle: -0.05,
              child: _buildDocumentCard(
                cardColor,
                borderColor,
                theme,
                opacity: 0.75,
              ),
            ),
          ),
          // Foreground card
          _buildDocumentCard(
            cardColor,
            borderColor,
            theme,
            opacity: 1.0,
            withContent: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(
    Color cardColor,
    Color borderColor,
    ThemeData theme, {
    required double opacity,
    bool withContent = false,
  }) {
    final textColor = theme.colorScheme.onSurface;

    return Container(
      width: 140,
      height: 200,
      decoration: BoxDecoration(
        color: cardColor.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor.withValues(alpha: opacity)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06 * opacity),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: withContent
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mutedOliveAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'PDF',
                    style: TextStyle(
                      fontSize: 8,
                      color: AppColors.mutedOliveAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 10,
                  width: double.infinity,
                  color: textColor.withValues(alpha: 0.1),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 10,
                  width: 80,
                  color: textColor.withValues(alpha: 0.1),
                ),
                const Spacer(),
                Container(
                  height: 6,
                  width: 36,
                  color: AppColors.mutedOliveAccent.withValues(alpha: 0.2),
                ),
              ],
            )
          : null,
    );
  }

  // ── Page 2: Reading Modes ─────────────────────────────────────────────────

  Widget _buildPageTwo(bool isDark, ThemeData theme) {
    final borderColor = theme.colorScheme.outline.withValues(alpha: 0.15);
    final cardColor = theme.cardColor;
    final textColor = theme.colorScheme.onSurface;

    return _buildPageBase(
      theme: theme,
      title: 'Make every page yours.',
      description: 'Keep the original PDF or switch to a reflow reading experience when extracted text is available.',
      illustration: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Original PDF preview (always white — like a real PDF)
          Container(
            width: 118,
            height: 215,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PDF',
                  style: TextStyle(
                    fontSize: 7,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 9,
                  width: double.infinity,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 5),
                Container(
                  height: 9,
                  width: double.infinity,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 5),
                Container(height: 9, width: 60, color: Colors.grey[300]),
                const SizedBox(height: 5),
                Container(
                  height: 9,
                  width: double.infinity,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 5),
                Container(height: 9, width: 80, color: Colors.grey[300]),
                const Spacer(),
                Center(
                  child: Text(
                    '12',
                    style: TextStyle(color: Colors.grey[400], fontSize: 8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Reflow view preview (adapts to theme)
          Container(
            width: 130,
            height: 232,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chapter 1',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 6,
                  width: double.infinity,
                  color: textColor.withValues(alpha: 0.35),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 6,
                  width: double.infinity,
                  color: textColor.withValues(alpha: 0.35),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 6,
                  width: 88,
                  color: textColor.withValues(alpha: 0.35),
                ),
                const Spacer(),
                Center(
                  child: Container(
                    height: 4,
                    width: 20,
                    color: AppColors.mutedOliveAccent.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Page 3: Reader Appearance ─────────────────────────────────────────────

  Widget _buildPageThree(bool isDark, ThemeData theme) {
    final cardColor = theme.cardColor;
    final borderColor = theme.colorScheme.outline.withValues(alpha: 0.15);
    final textColor = theme.colorScheme.onSurface;

    return _buildPageBase(
      theme: theme,
      title: 'Settle into the story.',
      description: 'Adjust the reading appearance to create a comfortable space for your next chapter.',
      illustration: Stack(
        alignment: Alignment.center,
        children: [
          // Reader page mockup
          Container(
            width: 220,
            height: 240,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The Quiet City',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 7,
                  width: double.infinity,
                  color: textColor.withValues(alpha: 0.45),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 7,
                  width: double.infinity,
                  color: textColor.withValues(alpha: 0.45),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 7,
                  width: 140,
                  color: textColor.withValues(alpha: 0.45),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '14%',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.mutedOliveAccent,
                      ),
                    ),
                    Container(
                      height: 2,
                      width: 60,
                      color: AppColors.mutedOliveAccent.withValues(alpha: 0.3),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Theme selector overlay
          Positioned(
            bottom: 26,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Light (Paper) theme swatch
                  _buildThemeCircle(
                    AppColors.canvas,
                    AppColors.primaryInk,
                    isSelected: !isDark,
                  ),
                  const SizedBox(width: 12),
                  // Night page swatch
                  _buildThemeCircle(
                    AppColors.darkCanvas,
                    AppColors.darkPrimaryInk,
                    isSelected: isDark,
                  ),
                  const SizedBox(width: 12),
                  // Sepia swatch
                  _buildThemeCircle(
                    const Color(0xFFF5ECD7),
                    AppColors.primaryInk,
                    isSelected: false,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNamePage(ThemeData theme) {
    final ink = theme.colorScheme.onSurface;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(children: [
        ValueListenableBuilder(
          valueListenable: _name,
          builder: (context, value, _) => ProfileAvatar(Profile(value.text.trim(), ''), size: 112),
        ),
        const SizedBox(height: 28),
        Text('Your good name',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: ink)),
        const SizedBox(height: 10),
        const Text('It stays on this phone, and your avatar is made from it.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: AppColors.mutedOliveAccent, height: 1.5)),
        const SizedBox(height: 24),
        TextField(
          controller: _name,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.words,
          maxLength: 30,
          onSubmitted: (_) => _completeOnboarding(),
          decoration: InputDecoration(
            hintText: 'Your good name',
            counterText: '',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(999)),
          ),
        ),
      ]),
    );
  }

  Widget _buildThemeCircle(Color bg, Color border, {required bool isSelected}) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? border : border.withValues(alpha: 0.2),
          width: isSelected ? 2.0 : 1.0,
        ),
      ),
      child: isSelected
          ? Center(child: Icon(Icons.check, size: 12, color: border))
          : null,
    );
  }
}
