import 'package:material_ui/material_ui.dart';

import '../models/team_event.dart';
import '../theme/app_spacing.dart';
import 'attendance_summary_bar.dart';
import 'status_badge.dart';
import 'surface_card.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.summary,
    required this.userResponse,
    required this.canManage,
    required this.onRespond,
    this.onEdit,
    this.onCancel,
  });

  final TeamEvent event;
  final AttendanceSummary summary;
  final AttendanceStatus? userResponse;
  final bool canManage;
  final ValueChanged<AttendanceStatus> onRespond;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;

  BadgeTone _typeTone(EventType type) {
    return switch (type) {
      EventType.practice => BadgeTone.primary,
      EventType.game => BadgeTone.warning,
      EventType.event => BadgeTone.info,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 62,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: event.isCancelled
                      ? colors.errorContainer.withValues(alpha: 0.55)
                      : colors.primaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Column(
                  children: [
                    Text(
                      event.shortMonth,
                      style: textTheme.labelMedium?.copyWith(
                        color: event.isCancelled ? colors.error : colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      event.dayNumber,
                      style: textTheme.titleLarge?.copyWith(
                        color: event.isCancelled ? colors.error : colors.primary,
                      ),
                    ),
                    Text(
                      event.shortWeekday,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: event.isCancelled
                            ? colors.error
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusBadge(
                          icon: event.type.icon,
                          label: event.type.label,
                          tone: _typeTone(event.type),
                        ),
                        if (event.isCancelled)
                          const StatusBadge(
                            icon: Icons.event_busy_rounded,
                            label: 'Cancelled',
                            tone: BadgeTone.error,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.title,
                      style: textTheme.titleMedium?.copyWith(
                        decoration: event.isCancelled
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${event.teamName} · Organizer: ${event.organizerName}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${event.formattedDate} · ${event.timeRange}',
                  style: textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${event.venue} · ${event.neighbourhood}',
                  style: textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          if (event.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(event.notes, style: textTheme.bodySmall),
          ],
          const SizedBox(height: AppSpacing.md),
          AttendanceSummaryBar(summary: summary),
          const SizedBox(height: AppSpacing.sm),
          if (event.isCancelled)
            Text(
              'This event was cancelled. Attendance responses are closed.',
              style: textTheme.bodySmall?.copyWith(color: colors.error),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AttendanceStatus.values
                  .map(
                    (status) => ChoiceChip(
                      avatar: Icon(status.icon, size: 17),
                      label: Text(status.label),
                      selected: userResponse == status,
                      onSelected: (_) => onRespond(status),
                    ),
                  )
                  .toList(),
            ),
          if (canManage) ...[
            const Divider(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onEdit != null)
                  OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Edit event'),
                  ),
                if (onCancel != null && !event.isCancelled)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(
                        color: colors.error.withValues(alpha: 0.45),
                      ),
                    ),
                    onPressed: onCancel,
                    icon: const Icon(Icons.event_busy_outlined, size: 17),
                    label: const Text('Cancel event'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
