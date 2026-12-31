import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum FeedbackTone { success, error, warning, info }

/// Clear, accessible inline banner for success, error, warning, and info states.
class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({
    super.key,
    required this.message,
    this.tone = FeedbackTone.info,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  });

  final String message;
  final FeedbackTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg, icon) = switch (tone) {
      FeedbackTone.success => (
          isDark
              ? AppColors.success.withValues(alpha: 0.22)
              : AppColors.successSoft,
          isDark ? const Color(0xFF86EFAC) : AppColors.success,
          Icons.check_circle_outline_rounded,
        ),
      FeedbackTone.error => (
          isDark
              ? AppColors.error.withValues(alpha: 0.22)
              : AppColors.errorSoft,
          isDark ? const Color(0xFFFDA4AF) : AppColors.error,
          Icons.error_outline_rounded,
        ),
      FeedbackTone.warning => (
          isDark
              ? AppColors.warning.withValues(alpha: 0.22)
              : AppColors.warningSoft,
          isDark ? const Color(0xFFFCD34D) : AppColors.warning,
          Icons.warning_amber_rounded,
        ),
      FeedbackTone.info => (
          isDark
              ? AppColors.info.withValues(alpha: 0.22)
              : AppColors.infoSoft,
          isDark ? const Color(0xFF7DD3FC) : AppColors.info,
          Icons.info_outline_rounded,
        ),
    };

    return Semantics(
      liveRegion: true,
      label: '${tone.name}: $message',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: fg.withValues(alpha: 0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            if (actionLabel != null && onAction != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(foregroundColor: fg),
                child: Text(actionLabel!),
              ),
            if (onDismiss != null)
              IconButton(
                onPressed: onDismiss,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, size: 18, color: fg),
                tooltip: 'Dismiss message',
              ),
          ],
        ),
      ),
    );
  }
}
