import 'package:material_ui/material_ui.dart';

import '../models/team_event.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Displays a clear visual summary of Going, Maybe, and Can't attend counts.
class AttendanceSummaryBar extends StatelessWidget {
  const AttendanceSummaryBar({
    super.key,
    required this.summary,
  });

  final AttendanceSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = summary.total;

    return Semantics(
      container: true,
      label:
          'Attendance summary: ${summary.going} going, ${summary.maybe} maybe, ${summary.cantAttend} can\'t attend',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            _CountDot(
              color: AppColors.success,
              label: '${summary.going} going',
            ),
            _CountDot(
              color: AppColors.warning,
              label: '${summary.maybe} maybe',
            ),
            _CountDot(
              color: AppColors.error,
              label: '${summary.cantAttend} can\'t attend',
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: SizedBox(
            height: 7,
            child: total == 0
                ? ColoredBox(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                  )
                : Row(
                    children: [
                      if (summary.going > 0)
                        Expanded(
                          flex: summary.going,
                          child: const ColoredBox(color: AppColors.success),
                        ),
                      if (summary.maybe > 0)
                        Expanded(
                          flex: summary.maybe,
                          child: const ColoredBox(color: AppColors.warning),
                        ),
                      if (summary.cantAttend > 0)
                        Expanded(
                          flex: summary.cantAttend,
                          child: const ColoredBox(color: AppColors.error),
                        ),
                    ],
                  ),
          ),
        ),
        if (total == 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'No responses yet — be the first to RSVP.',
              style: textTheme.bodySmall,
            ),
          ),
      ],
      ),
    );
  }
}

class _CountDot extends StatelessWidget {
  const _CountDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
