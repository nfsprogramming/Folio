import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'folio_ui.dart';

enum ReaderThemePreset { paper, white, night }

class ReaderThemeColors {
  final Color background;
  final Color page;
  final Color text;
  final Color quoteBg;
  final Color quoteBorder;

  const ReaderThemeColors({
    required this.background,
    required this.page,
    required this.text,
    required this.quoteBg,
    required this.quoteBorder,
  });
}

class FolioTheme {
  // Light Palette
  static const Color lightOuter = Color(0xFFE9E1D2);
  static const Color lightBg = Color(0xFFF7F2E9);
  static const Color lightPanel = Color(0xFFFFFDF8);
  static const Color lightInk = Color(0xFF2B2A28);
  static const Color lightMuted = Color(0xFF7A7367);
  static const Color lightLine = Color(0xFFE6DDCC);

  // Dark Palette
  static const Color darkOuter = Color(0xFF0E0D0C);
  static const Color darkBg = Color(0xFF1B1917);
  static const Color darkPanel = Color(0xFF262320);
  static const Color darkInk = Color(0xFFEFE8DC);
  static const Color darkMuted = Color(0xFFA39B8D);
  static const Color darkLine = Color(0xFF3A352F);

  // Accents
  static const Color coral = Color(0xFFE0735C);
  static const Color coralDark = Color(0xFFC95F48);
  static const Color navy = Color(0xFF2F3E5C);
  static const Color ochre = Color(0xFFD1A04A);

  // Reader Themes
  static const Map<ReaderThemePreset, ReaderThemeColors> readerColors = {
    ReaderThemePreset.paper: ReaderThemeColors(
      background: Color(0xFFE7DDC9),
      page: Color(0xFFFBF4E4),
      text: Color(0xFF2E2A22),
      quoteBg: Color(0x28D1A04A),
      quoteBorder: Color(0xFFD1A04A),
    ),
    ReaderThemePreset.white: ReaderThemeColors(
      background: Color(0xFFEFE9DD),
      page: Color(0xFFFFFFFF),
      text: Color(0xFF222222),
      quoteBg: Color(0x20D1A04A),
      quoteBorder: Color(0xFFD1A04A),
    ),
    ReaderThemePreset.night: ReaderThemeColors(
      background: Color(0xFF0C0D10),
      page: Color(0xFF16181D),
      text: Color(0xFFD8D3C7),
      quoteBg: Color(0x25D1A04A),
      quoteBorder: Color(0xFFD1A04A),
    ),
  };

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      colorScheme: const ColorScheme.light(
        primary: coral,
        onPrimary: Colors.white,
        surface: lightBg,
        onSurface: lightInk,
        surfaceContainerLow: lightPanel,
        outline: lightLine,
        outlineVariant: lightLine,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: lightInk,
        displayColor: lightInk,
      ),
      dividerColor: lightLine,
      cardColor: lightPanel,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBg,
        systemOverlayStyle: darkStatusIcons,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.dark(
        primary: coral,
        onPrimary: Colors.white,
        surface: darkBg,
        onSurface: darkInk,
        surfaceContainerLow: darkPanel,
        outline: darkLine,
        outlineVariant: darkLine,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: darkInk,
        displayColor: darkInk,
      ),
      dividerColor: darkLine,
      cardColor: darkPanel,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
