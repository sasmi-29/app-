import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';

class CommunityNeedsScreen extends StatelessWidget {
  const CommunityNeedsScreen({super.key});

  static const _needs = [
    (
      title: 'Spare youth football cones & bibs',
      area: 'Greenfield Park',
      description:
          'Saturday youth kickabout needs 20 extra marker cones and washable pinnies.',
      category: 'Equipment',
      tone: BadgeTone.warning,
    ),
    (
      title: 'Volunteer timekeeper for 5K walk',
      area: 'Maple Bend Trailhead',
      description:
          'Friendly neighbour needed for 90 minutes on Tuesday evening to welcome walkers.',
      category: 'Volunteer',
      tone: BadgeTone.info,
    ),
    (
      title: 'Shared badminton shuttlecocks',
      area: 'Civic Sports Hall',
      description:
          'Open doubles night pools feathered and nylon shuttles so everyone can play affordably.',
      category: 'Sharing',
      tone: BadgeTone.success,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ResponsiveContainer(
        child: ListView(
          padding: Responsive.pagePadding(context),
          children: [
            const SectionHeader(
              title: 'Community Needs',
              subtitle:
                  'Pitch in with shared gear, local coaching, or volunteer help.',
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final need in _needs) ...[
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusBadge(label: need.category, tone: need.tone),
                        const Spacer(),
                        Icon(Icons.location_on_outlined,
                            size: 15, color: colors.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(need.area, style: textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(need.title, style: textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(need.description, style: textTheme.bodyMedium),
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
