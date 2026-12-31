import 'package:material_ui/material_ui.dart';

import '../../models/community_need.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_needs_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';
import 'post_need_screen.dart';

class CommunityNeedsScreen extends StatelessWidget {
  const CommunityNeedsScreen({
    super.key,
    required this.needsProvider,
    required this.authProvider,
  });

  final CommunityNeedsProvider needsProvider;
  final AuthProvider authProvider;

  BadgeTone _toneFor(NeedCategory category) {
    return switch (category) {
      NeedCategory.equipment => BadgeTone.warning,
      NeedCategory.volunteers => BadgeTone.info,
      NeedCategory.venues => BadgeTone.primary,
      NeedCategory.coaching => BadgeTone.success,
      NeedCategory.other => BadgeTone.neutral,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: needsProvider,
        builder: (context, _) {
          final needs = needsProvider.filteredNeeds;

          return ResponsiveContainer(
            child: ListView(
              padding: Responsive.pagePadding(context),
              children: [
                SectionHeader(
                  title: 'Community Needs',
                  subtitle:
                      'Post or help with local equipment, volunteers, or venues.',
                  trailing: FilledButton.icon(
                    onPressed: () => PostNeedScreen.open(
                      context,
                      needsProvider: needsProvider,
                      authProvider: authProvider,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Post a need'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: needsProvider.selectedCategory == null,
                      onSelected: (_) => needsProvider.setCategory(null),
                    ),
                    ...NeedCategory.values.map(
                      (cat) => FilterChip(
                        avatar: Icon(cat.icon, size: 16),
                        label: Text(cat.label),
                        selected: needsProvider.selectedCategory == cat,
                        onSelected: (_) => needsProvider.setCategory(cat),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (needs.isEmpty)
                  EmptyStateView(
                    icon: Icons.volunteer_activism_outlined,
                    title: 'No posts in this category yet',
                    message:
                        'Be the first to share an equipment, volunteer, or venue need with your neighbours.',
                    actionLabel: 'Post a need',
                    onAction: () => PostNeedScreen.open(
                      context,
                      needsProvider: needsProvider,
                      authProvider: authProvider,
                    ),
                  )
                else
                  for (final need in needs) ...[
                    SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              StatusBadge(
                                icon: need.category.icon,
                                label: need.category.label,
                                tone: _toneFor(need.category),
                              ),
                              StatusBadge(
                                label: need.isOpen ? 'Open' : 'Fulfilled',
                                tone: need.isOpen
                                    ? BadgeTone.success
                                    : BadgeTone.neutral,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(need.title, style: textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text(need.description, style: textTheme.bodyMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 15,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${need.area} · Posted by ${need.postedBy}',
                                  style: textTheme.bodySmall,
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    needsProvider.toggleResolved(need.id),
                                child: Text(
                                  need.isOpen ? 'Mark fulfilled' : 'Reopen',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}
