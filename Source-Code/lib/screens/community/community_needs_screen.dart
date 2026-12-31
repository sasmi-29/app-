import 'package:material_ui/material_ui.dart';

import '../../models/community_need.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_needs_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/loading_state_view.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';
import 'community_need_detail_page.dart';
import 'post_need_screen.dart';

class CommunityNeedsScreen extends StatelessWidget {
  const CommunityNeedsScreen({
    super.key,
    required this.needsProvider,
    required this.authProvider,
    this.onRequestSignIn,
    this.onCommunityUpdated,
  });

  final CommunityNeedsProvider needsProvider;
  final AuthProvider authProvider;
  final VoidCallback? onRequestSignIn;
  final void Function(String title, String body)? onCommunityUpdated;

  BadgeTone _toneFor(NeedCategory category) {
    return switch (category) {
      NeedCategory.equipment => BadgeTone.warning,
      NeedCategory.volunteers => BadgeTone.info,
      NeedCategory.venues => BadgeTone.primary,
      NeedCategory.coaching => BadgeTone.success,
      NeedCategory.other => BadgeTone.neutral,
    };
  }

  void _openDetails(BuildContext context, CommunityNeed need) {
    CommunityNeedDetailPage.open(
      context,
      needId: need.id,
      needsProvider: needsProvider,
      authProvider: authProvider,
      onRequestSignIn: onRequestSignIn,
      onCommunityUpdated: onCommunityUpdated,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: needsProvider,
        builder: (context, _) {
          if (needsProvider.isLoading && needsProvider.allNeeds.isEmpty) {
            return const LoadingStateView(
              title: 'Loading community needs...',
              message: 'Checking local requests and offers to help.',
            );
          }
          final needs = needsProvider.filteredNeeds;

          return ResponsiveContainer(
            child: ListView(
              padding: Responsive.pagePadding(context),
              children: [
                SectionHeader(
                  title: 'Community Needs',
                  subtitle:
                      'Offer help, follow updates, or post local sports needs.',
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
                if (needsProvider.loadError != null) ...[
                  FeedbackBanner(
                    message: needsProvider.loadError!,
                    tone: FeedbackTone.warning,
                    actionLabel: 'Retry',
                    onAction: needsProvider.loadAll,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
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
                    Builder(
                      builder: (context) {
                        final following = needsProvider.isFollowing(need.id);
                        return SurfaceCard(
                          onTap: () => _openDetails(context, need),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        StatusBadge(
                                          icon: need.category.icon,
                                          label: need.category.label,
                                          tone: _toneFor(need.category),
                                        ),
                                        StatusBadge(
                                          label: need.status.label,
                                          tone: CommunityNeedDetailPage
                                              .statusTone(need.status),
                                        ),
                                        if (need.helpers.isNotEmpty)
                                          StatusBadge(
                                            icon: Icons
                                                .volunteer_activism_outlined,
                                            label:
                                                '${need.helpers.length} helping',
                                            tone: BadgeTone.success,
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => needsProvider
                                        .toggleFollowNeed(need.id),
                                    tooltip: following
                                        ? 'Unfollow need'
                                        : 'Follow need',
                                    icon: Icon(
                                      following
                                          ? Icons.bookmark_added_rounded
                                          : Icons.bookmark_add_outlined,
                                      color: following
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(need.title, style: textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text(
                                'Needed: ${need.displayWhatIsNeeded}',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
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
                                  TextButton.icon(
                                    onPressed: () =>
                                        _openDetails(context, need),
                                    icon: const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('View & help'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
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
