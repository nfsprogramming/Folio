import 'package:flutter/material.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

/// Centralized glass styling tokens directly aligned with liquid_glass_easy specifications:
/// - Optical borders with specular highlights and ambient luminosity
/// - Refraction distortion with chromatic aberration
/// - Balanced translucency across light and dark modes
class AppGlassStyle {
  AppGlassStyle._();

  /// Floating capsule styling (used for bottom navigation bar and top tab bar)
  static LiquidGlassStyle capsule(bool isDark, {double cornerRadius = 34.0}) {
    return LiquidGlassStyle(
      shape: LiquidGlassShape.continuousRoundedRectangle(
        cornerRadius: cornerRadius,
        clipQuality: LiquidGlassClipQuality.exact,
        borderWidth: 0.8,
        lightIntensity: 1.0,
        lightDirection: 62,
        borderType: const OpticalBorder(
          borderSaturation: 1.1,
          ambientIntensity: 0.85,
          borderSolidity: 0.95,
        ),
      ),
      appearance: LiquidGlassAppearance(
        color: isDark ? const Color(0x35000000) : const Color(0x8FFFFFFF),
        blur: const LiquidGlassBlur(sigmaX: 5, sigmaY: 5),
        shadow: LiquidGlassShadow(blur: 16, opacity: isDark ? 0.35 : 0.13),
      ),
      refraction: const LiquidGlassRefraction(
        distortion: 0.06,
        distortionWidth: 26,
        chromaticAberration: 0.002,
      ),
    );
  }

  /// Moving / resting selection pill styling (used for nav bar pill, tab bar pill, settings pills)
  static LiquidGlassStyle pill(bool isDark, {double cornerRadius = 24.0}) {
    return LiquidGlassStyle(
      shape: LiquidGlassShape.continuousRoundedRectangle(
        cornerRadius: cornerRadius,
        clipQuality: LiquidGlassClipQuality.exact,
        borderWidth: 0.8,
        lightIntensity: 1.2,
        lightDirection: 62,
        borderType: const OpticalBorder(
          borderSaturation: 1.3,
          ambientIntensity: 0.9,
          borderSolidity: 0.8,
        ),
      ),
      appearance: LiquidGlassAppearance(
        color: isDark ? const Color(0x38FFFFFF) : const Color(0x40AEAEB2),
        blur: const LiquidGlassBlur(sigmaX: 6, sigmaY: 6),
        shadow: LiquidGlassShadow(blur: 8, opacity: isDark ? 0.30 : 0.10),
      ),
      refraction: const LiquidGlassRefraction(
        distortion: 0.05,
        distortionWidth: 16,
        chromaticAberration: 0.002,
      ),
    );
  }

  /// App cards styling (used for Continue Reading card, Empty State card, Book cards, Settings groups)
  static LiquidGlassStyle card(bool isDark, {double cornerRadius = 20.0}) {
    return LiquidGlassStyle(
      shape: LiquidGlassShape.continuousRoundedRectangle(
        cornerRadius: cornerRadius,
        clipQuality: LiquidGlassClipQuality.exact,
        borderWidth: 0.8,
        lightIntensity: 1.1,
        lightDirection: 39,
        borderType: const OpticalBorder(
          borderSaturation: 1.0,
          ambientIntensity: 1.0,
          borderSolidity: 0.9,
        ),
      ),
      appearance: LiquidGlassAppearance(
        color: isDark ? const Color(0x35000000) : const Color(0x8FFFFFFF),
        blur: const LiquidGlassBlur(sigmaX: 8, sigmaY: 8),
        shadow: LiquidGlassShadow(blur: 16, opacity: isDark ? 0.30 : 0.08),
      ),
      refraction: const LiquidGlassRefraction(
        distortion: 0.08,
        distortionWidth: 24,
        chromaticAberration: 0.002,
      ),
    );
  }

  /// Elevated floating action button styling (used for center + import button)
  /// Matches the authentic translucent liquid glass material from liquid_glass_easy
  static LiquidGlassStyle floatingButton(
    bool isDark, {
    double cornerRadius = 26.0,
  }) {
    return LiquidGlassStyle(
      shape: LiquidGlassShape.continuousRoundedRectangle(
        cornerRadius: cornerRadius,
        clipQuality: LiquidGlassClipQuality.exact,
        borderWidth: 0.9,
        lightIntensity: 1.1,
        lightDirection: 62,
        borderType: const OpticalBorder(
          borderSaturation: 1.2,
          ambientIntensity: 0.95,
          borderSolidity: 0.90,
        ),
      ),
      appearance: LiquidGlassAppearance(
        color: isDark ? const Color(0x35000000) : const Color(0x8FFFFFFF),
        blur: const LiquidGlassBlur(sigmaX: 5, sigmaY: 5),
        shadow: LiquidGlassShadow(blur: 16, opacity: isDark ? 0.35 : 0.14),
      ),
      refraction: const LiquidGlassRefraction(
        distortion: 0.07,
        distortionWidth: 26,
        chromaticAberration: 0.002,
      ),
    );
  }
}
