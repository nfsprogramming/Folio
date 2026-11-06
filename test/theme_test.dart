import 'package:flutter_test/flutter_test.dart';
import 'package:folio/core/theme/app_colors.dart';
import 'package:folio/core/theme/app_theme.dart';

void main() {
  group('AppTheme Tests', () {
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
