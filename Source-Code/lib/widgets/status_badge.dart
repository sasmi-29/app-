import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum BadgeTone { primary, success, warning, info, error, neutral }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.icon,
    this.tone = BadgeTone.primary,
  });

  final String label;
  final IconData? icon;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = _colorsFor(isDark);

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  (Color, Color) _colorsFor(bool isDark) {
    return switch (tone) {
      BadgeTone.primary => (
          isDark
              ? AppColors.primary.withValues(alpha: 0.25)
              : AppColors.primarySoft,
          isDark ? const Color(0xFF5EEAD4) : AppColors.primaryDark,
        ),
      BadgeTone.success => (
          isDark
              ? AppColors.success.withValues(alpha: 0.25)
              : AppColors.successSoft,
          isDark ? const Color(0xFF86EFAC) : AppColors.success,
        ),
      BadgeTone.warning => (
          isDark
              ? AppColors.warning.withValues(alpha: 0.25)
              : AppColors.warningSoft,
          isDark ? const Color(0xFFFCD34D) : AppColors.warning,
        ),
      BadgeTone.info => (
          isDark ? AppColors.info.withValues(alpha: 0.25) : AppColors.infoSoft,
          isDark ? const Color(0xFF7DD3FC) : AppColors.info,
        ),
      BadgeTone.error => (
          isDark
              ? AppColors.error.withValues(alpha: 0.25)
              : AppColors.errorSoft,
          isDark ? const Color(0xFFFDA4AF) : AppColors.error,
        ),
      BadgeTone.neutral => (
          isDark ? AppColors.darkSurfaceMuted : AppColors.lightSurfaceMuted,
          isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        ),
    };
  }
}
