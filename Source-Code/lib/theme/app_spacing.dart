import 'package:material_ui/material_ui.dart';

/// Consistent spacing, radius, and layout sizing tokens for Tevora.
abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  // Corner radii.
  static const radiusSm = 10.0;
  static const radiusMd = 14.0;
  static const radiusLg = 20.0;
  static const radiusXl = 24.0;
  static const radiusPill = 999.0;

  // Content width constraints for desktop readability.
  static const maxContentWidth = 1200.0;
  static const maxFormWidth = 480.0;

  // Reusable EdgeInsets presets.
  static const pagePaddingPhone = EdgeInsets.fromLTRB(16, 16, 16, 24);
  static const pagePaddingWide = EdgeInsets.fromLTRB(28, 24, 28, 32);
  static const cardPadding = EdgeInsets.all(18);
}
