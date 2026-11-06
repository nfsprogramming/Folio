import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  // ── Light Theme ───────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryInk,
        onPrimary: AppColors.canvas,
        primaryContainer: AppColors.secondarySurface,
        onPrimaryContainer: AppColors.primaryInk,
        secondary: AppColors.mutedOliveAccent,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.groupedSurface,
        onSecondaryContainer: AppColors.primaryInk,
        tertiary: AppColors.progressTint,
        surface: AppColors.canvas,
        onSurface: AppColors.primaryInk,
        surfaceContainerHighest: AppColors.secondarySurface,
        error: AppColors.error,
        onError: Colors.white,
        outline: AppColors.borderStrong,
        outlineVariant: AppColors.border,
      ),
      scaffoldBackgroundColor: AppColors.canvas,
      cardColor: AppColors.cardSurface,
      dividerColor: AppColors.divider,
      disabledColor: AppColors.disabled,

      // Cards get a visible lifted surface
      cardTheme: CardThemeData(
        color: AppColors.cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borderStrong, width: 1),
        ),
        shadowColor: Colors.black.withValues(alpha: 0.06),
        margin: EdgeInsets.zero,
      ),

      // Bottom sheets
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      // Dialogs
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.cardSurface,
        elevation: 4,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),

      // Input fields — slightly recessed surface
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.elevatedSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryInk, width: 1.5),
        ),
      ),

      // Chips
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.elevatedSurface,
        selectedColor: AppColors.groupedSurface,
        side: BorderSide(color: AppColors.border),
        labelStyle: TextStyle(color: AppColors.primaryInk, fontSize: 13),
      ),

      typography: Typography.material2021(),
      fontFamily: 'Roboto',
      textTheme: _buildTextTheme(AppColors.primaryInk),
      iconTheme: const IconThemeData(color: AppColors.primaryInk),
    );
  }

  // ── Dark Theme ────────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimaryInk,
        onPrimary: AppColors.darkCanvas,
        primaryContainer: AppColors.darkSecondarySurface,
        onPrimaryContainer: AppColors.darkPrimaryInk,
        secondary: AppColors.mutedOliveAccent,
        onSecondary: AppColors.darkCanvas,
        secondaryContainer: AppColors.darkGroupedSurface,
        onSecondaryContainer: AppColors.darkPrimaryInk,
        surface: AppColors.darkCanvas,
        onSurface: AppColors.darkPrimaryInk,
        surfaceContainerHighest: AppColors.darkSecondarySurface,
        error: AppColors.darkError,
        onError: Colors.black,
        outline: AppColors.darkBorderStrong,
        outlineVariant: AppColors.darkBorder,
      ),
      scaffoldBackgroundColor: AppColors.darkCanvas,
      cardColor: AppColors.darkCardSurface,
      dividerColor: AppColors.darkDivider,
      disabledColor: AppColors.darkDisabled,

      // Cards — dark lifted surface with subtle rim
      cardTheme: CardThemeData(
        color: AppColors.darkCardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkBorderStrong, width: 1),
        ),
        shadowColor: Colors.black.withValues(alpha: 0.3),
        margin: EdgeInsets.zero,
      ),

      // Bottom sheets
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.darkElevatedSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      // Dialogs
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkElevatedSurface,
        elevation: 8,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSecondarySurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.darkPrimaryInk,
            width: 1.5,
          ),
        ),
      ),

      // Chips
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.darkSecondarySurface,
        selectedColor: AppColors.darkElevatedSurface,
        side: BorderSide(color: AppColors.darkBorder),
        labelStyle: TextStyle(color: AppColors.darkPrimaryInk, fontSize: 13),
      ),

      typography: Typography.material2021(),
      fontFamily: 'Roboto',
      textTheme: _buildTextTheme(AppColors.darkPrimaryInk),
      iconTheme: const IconThemeData(color: AppColors.darkPrimaryInk),
    );
  }

  static TextTheme _buildTextTheme(Color baseColor) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        color: baseColor,
        letterSpacing: -1.0,
      ),
      displayMedium: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        color: baseColor,
        letterSpacing: -0.8,
      ),
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: baseColor,
        letterSpacing: -0.5,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: baseColor,
        letterSpacing: -0.5,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: baseColor,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: baseColor,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: baseColor,
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: baseColor.withValues(alpha: 0.8),
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: baseColor.withValues(alpha: 0.6),
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: baseColor.withValues(alpha: 0.7),
      ),
    );
  }
}
