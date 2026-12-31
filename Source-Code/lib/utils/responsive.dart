import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

enum ScreenSizeClass { phone, tablet, desktop }

abstract final class Responsive {
  static const tabletBreakpoint = 600.0;
  static const desktopBreakpoint = 1024.0;

  static ScreenSizeClass of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return fromWidth(width);
  }

  static ScreenSizeClass fromWidth(double width) {
    if (width >= desktopBreakpoint) return ScreenSizeClass.desktop;
    if (width >= tabletBreakpoint) return ScreenSizeClass.tablet;
    return ScreenSizeClass.phone;
  }

  static bool isPhone(BuildContext context) =>
      of(context) == ScreenSizeClass.phone;

  static bool isTablet(BuildContext context) =>
      of(context) == ScreenSizeClass.tablet;

  static bool isDesktop(BuildContext context) =>
      of(context) == ScreenSizeClass.desktop;

  static int gridColumns(double width) {
    if (width >= 1060) return 3;
    if (width >= 660) return 2;
    return 1;
  }

  static EdgeInsets pagePadding(BuildContext context) {
    return isPhone(context)
        ? AppSpacing.pagePaddingPhone
        : AppSpacing.pagePaddingWide;
  }
}

/// Centers content with a comfortable maximum width on desktop and tablet.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: padding == null
            ? child
            : Padding(padding: padding!, child: child),
      ),
    );
  }
}
