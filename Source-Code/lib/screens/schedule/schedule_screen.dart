import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  static const _upcoming = [
    (
      day: 'SAT',
      date: '02',
      title: 'Saturday Morning 5-a-Side',
      location: 'Oakridge Community Pitch',
      time: '08:00 AM – 09:30 AM',
      tag: 'Open play',
    ),
    (
      day: 'SUN',
      date: '03',
      title: 'Mixed Doubles Badminton',
      location: 'Civic Sports Hall, Court 2',
      time: '10:00 AM – 11:30 AM',
      tag: 'Beginner friendly',
    ),
    (
      day: 'TUE',
      date: '05',
      title: 'Riverside Social 5K Run',
      location: 'Maple Bend Trailhead',
      time: '06:30 PM – 07:30 PM',
      tag: 'All levels',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ResponsiveContainer(
        child: ListView(
          padding: Responsive.pagePadding(context),
          children: [
            const SectionHeader(
              title: 'Schedule',
              subtitle: 'Upcoming neighbourhood practices and open sessions.',
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final item in _upcoming) ...[
              SurfaceCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 58,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Column(
                        children: [
                          Text(
                            item.day,
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.date,
                            style: textTheme.titleLarge?.copyWith(
                              color: colors.primary,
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
                          Text(item.title, style: textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.schedule_rounded,
                                  size: 15, color: colors.onSurfaceVariant),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(item.time, style: textTheme.bodyMedium),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 15, color: colors.onSurfaceVariant),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  item.location,
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          StatusBadge(
                            label: item.tag,
                            tone: BadgeTone.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}
