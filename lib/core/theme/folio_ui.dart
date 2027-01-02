import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'folio_theme.dart';

/// One set of sizes and colours, used by every screen.
abstract final class FolioUi {
  static const double margin = 18;
  static const double cardRadius = 24;
  static const double coverRadius = 10;
  static const double pill = 999;

  /// Space to leave under scrolling lists for the nav bar and + button.
  static const double bottomSpace = 160;

  static const Duration fast = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 380);
  static const Duration slow = Duration(milliseconds: 520);
  static const Curve curve = Curves.easeOutCubic;
  static const Curve spring = Cubic(0.22, 1.18, 0.36, 1);

  static bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
  static Color bg(BuildContext c) => isDark(c) ? FolioTheme.darkBg : FolioTheme.lightBg;
  static Color panel(BuildContext c) => isDark(c) ? FolioTheme.darkPanel : FolioTheme.lightPanel;
  static Color ink(BuildContext c) => isDark(c) ? FolioTheme.darkInk : FolioTheme.lightInk;
  static Color muted(BuildContext c) => isDark(c) ? FolioTheme.darkMuted : FolioTheme.lightMuted;
  static Color line(BuildContext c) => isDark(c) ? FolioTheme.darkLine : FolioTheme.lightLine;

  static TextStyle title(BuildContext c) =>
      GoogleFonts.literata(color: ink(c), fontSize: 27, fontWeight: FontWeight.w700, letterSpacing: -0.6);
  static TextStyle heading(BuildContext c) =>
      GoogleFonts.literata(color: ink(c), fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -0.3);
  static TextStyle bookTitle(BuildContext c) =>
      GoogleFonts.literata(color: ink(c), fontSize: 14, fontWeight: FontWeight.w700);
  static TextStyle body(BuildContext c) => GoogleFonts.plusJakartaSans(color: ink(c), fontSize: 14);
  static TextStyle small(BuildContext c) => GoogleFonts.plusJakartaSans(color: muted(c), fontSize: 12);

  static BoxDecoration card(BuildContext c) => BoxDecoration(
        color: panel(c),
        borderRadius: BorderRadius.circular(cardRadius),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      );
}

/// Imported files have no author; their file name is not one.
String authorLabel(String author) {
  final name = author.toLowerCase();
  if (name.endsWith('.pdf')) return 'Imported PDF';
  if (name.endsWith('.epub')) return 'Imported EPUB';
  return author;
}

/// Status bar icons that can be read on what is behind them.
const darkStatusIcons = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
);
const lightStatusIcons = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);
