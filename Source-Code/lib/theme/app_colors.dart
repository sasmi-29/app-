import 'package:material_ui/material_ui.dart';

/// Friendly, trustworthy colour palette for Tevora.
abstract final class AppColors {
  // Brand tones — grounded teal + welcoming emerald + warm amber highlight.
  static const primary = Color(0xFF0F766E);
  static const primaryDark = Color(0xFF115E59);
  static const primarySoft = Color(0xFFCCFBF1);
  static const secondary = Color(0xFF059669);
  static const secondarySoft = Color(0xFFD1FAE5);
  static const accent = Color(0xFFD97706);
  static const accentSoft = Color(0xFFFEF3C7);

  // Neutral light surfaces.
  static const lightBackground = Color(0xFFF6F8F7);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceMuted = Color(0xFFEEF3F2);
  static const lightBorder = Color(0xFFD8E2DF);
  static const lightTextPrimary = Color(0xFF102421);
  // Darkened for strong WCAG AA+ contrast against white & soft mint surfaces.
  static const lightTextSecondary = Color(0xFF3A524D);

  // Neutral dark surfaces.
  static const darkBackground = Color(0xFF0D1514);
  static const darkSurface = Color(0xFF15211F);
  static const darkSurfaceMuted = Color(0xFF1C2B28);
  static const darkBorder = Color(0xFF2B3F3B);
  static const darkTextPrimary = Color(0xFFEAF3F1);
  // Brightened for legible contrast on dark teal surfaces.
  static const darkTextSecondary = Color(0xFFB8CCC7);

  // Semantic status tones.
  static const success = Color(0xFF15803D);
  static const successSoft = Color(0xFFDCFCE7);
  static const warning = Color(0xFF92400E);
  static const warningSoft = Color(0xFFFEF3C7);
  static const info = Color(0xFF075985);
  static const infoSoft = Color(0xFFE0F2FE);
  static const error = Color(0xFF9F1239);
  static const errorSoft = Color(0xFFFFE4E6);
}
