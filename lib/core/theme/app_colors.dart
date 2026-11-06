import 'package:flutter/material.dart';

class AppColors {
  // ── Base Palette ──────────────────────────────────────────────────────────
  static const Color canvas = Color(0xFFF7F4ED);
  static const Color primaryInk = Color(0xFF292820);
  static const Color secondarySurface = Color(0xFFE9E3D7);
  static const Color mutedOliveAccent = Color(0xFF817D68);

  // Layer 1 — page backdrop (warm parchment, slightly off-canvas)
  static const Color pageBackdrop = Color(0xFFF2EEE6);

  // Layer 2 — content surfaces (cards, filter groups, panels)
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color elevatedSurface = Color(
    0xFFFBF8F3,
  ); // slightly warmer than pure white
  static const Color groupedSurface = Color(
    0xFFEFEBE4,
  ); // secondary grouped fill

  // Semantic Tokens (Light)
  static const Color border = Color(0x1A292820); // 10% primaryInk
  static const Color borderStrong = Color(
    0x26292820,
  ); // 15% primaryInk — visible on white cards
  static const Color divider = Color(0x0D292820); // 5% primaryInk
  static const Color disabled = Color(0x40292820); // 25% primaryInk
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFF57C00);
  static const Color success = Color(0xFF388E3C);
  static const Color overlay = Color(0x66292820); // 40% primaryInk

  // Progress/accent tint
  static const Color progressTint = Color(0xFF3D3A2D);

  // ── Dark Theme ────────────────────────────────────────────────────────────
  static const Color darkCanvas = Color(
    0xFF1A1A18,
  ); // slightly deeper than before
  static const Color darkPrimaryInk = Color(0xFFE8E7DF);
  static const Color darkSecondarySurface = Color(0xFF282826);
  static const Color darkCardSurface = Color(0xFF232321);
  static const Color darkElevatedSurface = Color(0xFF2A2A28); // slightly lifted
  static const Color darkGroupedSurface = Color(0xFF1E1E1C);

  // Semantic Tokens (Dark)
  static const Color darkBorder = Color(0x1AE8E7DF);
  static const Color darkBorderStrong = Color(
    0x26E8E7DF,
  ); // more visible edge on dark cards
  static const Color darkDivider = Color(0x0DE8E7DF);
  static const Color darkDisabled = Color(0x40E8E7DF);
  static const Color darkError = Color(0xFFEF5350);
  static const Color darkWarning = Color(0xFFFF9800);
  static const Color darkSuccess = Color(0xFF66BB6A);
  static const Color darkOverlay = Color(0x99000000); // 60% black

  // Layer 3 floating element ambient
  static const Color darkFloatingSurface = Color(0xFF313130);
}
