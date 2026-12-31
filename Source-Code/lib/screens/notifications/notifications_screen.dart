import 'package:material_ui/material_ui.dart';

import '../../models/app_notification.dart';
import '../../providers/notifications_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/loading_state_view.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.notificationsProvider,
  });

  final NotificationsProvider notificationsProvider;

  static Future<void> open(
    BuildContext context, {
    required NotificationsProvider notificationsProvider,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(
          notificationsProvider: notificationsProvider,
        ),
      ),
    );
  }

  BadgeTone _toneFor(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.teamRequests => BadgeTone.primary,
      NotificationCategory.eventChanges => BadgeTone.warning,
      NotificationCategory.communityUpdates => BadgeTone.success,
    };
  }

  void _openPreferences(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: ListenableBuilder(
          listenable: notificationsProvider,
          builder: (sheetContext, _) {
            final prefs = notificationsProvider.preferences;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notification preferences',
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose which in-app updates Tevora delivers to your inbox.',
                      style: Theme.of(sheetContext).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: prefs.teamRequests,
                      onChanged: (value) =>
                          notificationsProvider.updatePreferences(
                        prefs.copyWith(teamRequests: value),
                      ),
                      title: const Text('Team requests'),
                      subtitle: const Text(
                        'New membership requests, approvals, and declines.',
                      ),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: prefs.eventChanges,
                      onChanged: (value) =>
                          notificationsProvider.updatePreferences(
                        prefs.copyWith(eventChanges: value),
                      ),
                      title: const Text('Event changes'),
                      subtitle: const Text(
                        'New schedules, updates, and cancelled events.',
                      ),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: prefs.communityUpdates,
                      onChanged: (value) =>
                          notificationsProvider.updatePreferences(
                        prefs.copyWith(communityUpdates: value),
                      ),
                      title: const Text('Community updates'),
                      subtitle: const Text(
                        'Offers to help and need progress updates.',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: notificationsProvider,
      builder: (context, _) {
        final items = notificationsProvider.filteredNotifications;
        final unread = notificationsProvider.unreadCount;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              unread > 0 ? 'Notifications ($unread)' : 'Notifications',
            ),
            actions: [
              IconButton(
                onPressed: () => _openPreferences(context),
                tooltip: 'Notification preferences',
                icon: const Icon(Icons.tune_rounded),
              ),
              if (unread > 0)
                TextButton(
                  onPressed: notificationsProvider.markAllRead,
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          body: SafeArea(
            child: notificationsProvider.isLoading &&
                    notificationsProvider.allNotifications.isEmpty
                ? const LoadingStateView(
                    title: 'Loading notifications...',
                    message: 'Checking your latest alerts and preferences.',
                  )
                : ResponsiveContainer(
              maxWidth: 780,
              child: ListView(
                padding: Responsive.pagePadding(context),
                children: [
                  if (notificationsProvider.loadError != null) ...[
                    FeedbackBanner(
                      message: notificationsProvider.loadError!,
                      tone: FeedbackTone.warning,
                      actionLabel: 'Retry',
                      onAction: notificationsProvider.loadAll,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected:
                            notificationsProvider.selectedCategory == null,
                        onSelected: (_) =>
                            notificationsProvider.setCategory(null),
                      ),
                      ...NotificationCategory.values.map(
                        (cat) => FilterChip(
                          avatar: Icon(cat.icon, size: 16),
                          label: Text(cat.label),
                          selected:
                              notificationsProvider.selectedCategory == cat,
                          onSelected: (_) =>
                              notificationsProvider.setCategory(cat),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (items.isEmpty)
                    const EmptyStateView(
                      icon: Icons.notifications_none_rounded,
                      title: 'You are all caught up',
                      message:
                          'New team requests, event changes, and community updates will appear here.',
                    )
                  else ...[
                    for (final item in items) ...[
                      SurfaceCard(
                        onTap: () => notificationsProvider.markRead(item.id),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              margin: const EdgeInsets.only(top: 6, right: 12),
                              decoration: BoxDecoration(
                                color: item.isRead
                                    ? Colors.transparent
                                    : colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  StatusBadge(
                                    icon: item.category.icon,
                                    label: item.category.label,
                                    tone: _toneFor(item.category),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: item.isRead
                                          ? FontWeight.w600
                                          : FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(item.body, style: textTheme.bodyMedium),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: notificationsProvider.clearAll,
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: const Text('Clear all'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
