import 'package:material_ui/material_ui.dart';

import '../../models/team_event.dart';
import '../../providers/auth_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/teams_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/event_card.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/loading_state_view.dart';
import '../../widgets/section_header.dart';
import 'event_form_screen.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({
    super.key,
    required this.eventsProvider,
    required this.teamsProvider,
    required this.authProvider,
    this.onRequestSignIn,
    this.onEventChanged,
  });

  final EventsProvider eventsProvider;
  final TeamsProvider teamsProvider;
  final AuthProvider authProvider;
  final VoidCallback? onRequestSignIn;
  final void Function(String title, String body)? onEventChanged;

  Future<void> _handleRespond(
    BuildContext context,
    TeamEvent event,
    AttendanceStatus status,
  ) async {
    final user = authProvider.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in to respond to events.'),
          action: onRequestSignIn == null
              ? null
              : SnackBarAction(
                  label: 'Sign in',
                  onPressed: onRequestSignIn!,
                ),
        ),
      );
      return;
    }

    try {
      await eventsProvider.respondToEvent(
        eventId: event.id,
        userId: user.id,
        status: status,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Marked "${status.label}" for ${event.title}.')),
      );
    } on StateError catch (err) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.message)),
      );
    }
  }

  Future<void> _confirmCancel(
    BuildContext context,
    TeamEvent event,
  ) async {
    final user = authProvider.currentUser;
    if (user == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this event?'),
        content: Text(
          '"${event.title}" will be marked as Cancelled and attendance responses will be closed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep event'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel event'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await eventsProvider.cancelEvent(
        eventId: event.id,
        actorUserId: user.id,
      );
      onEventChanged?.call(
        'Event cancelled: ${event.title}',
        '${event.teamName} cancelled the session scheduled for ${event.formattedDate}.',
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event marked as cancelled.')),
      );
    } on StateError catch (err) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable:
            Listenable.merge([eventsProvider, teamsProvider, authProvider]),
        builder: (context, _) {
          final user = authProvider.currentUser;
          if (eventsProvider.isLoading && eventsProvider.allEvents.isEmpty) {
            return const LoadingStateView(
              title: 'Loading schedule...',
              message: 'Getting upcoming practices, games, and events ready.',
            );
          }
          final events = eventsProvider.filteredEvents;

          return ResponsiveContainer(
            child: ListView(
              padding: Responsive.pagePadding(context),
              children: [
                SectionHeader(
                  title: 'Schedule',
                  subtitle:
                      'Upcoming team practices, games, and neighbourhood events.',
                  trailing: FilledButton.icon(
                    onPressed: () => EventFormScreen.openCreate(
                      context,
                      eventsProvider: eventsProvider,
                      teamsProvider: teamsProvider,
                      authProvider: authProvider,
                      onRequestSignIn: onRequestSignIn,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('New event'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (eventsProvider.loadError != null) ...[
                  FeedbackBanner(
                    message: eventsProvider.loadError!,
                    tone: FeedbackTone.warning,
                    actionLabel: 'Retry',
                    onAction: eventsProvider.loadAll,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: eventsProvider.selectedType == null,
                      onSelected: (_) => eventsProvider.setSelectedType(null),
                    ),
                    ...EventType.values.map(
                      (type) => FilterChip(
                        avatar: Icon(type.icon, size: 16),
                        label: Text(type.label),
                        selected: eventsProvider.selectedType == type,
                        onSelected: (_) => eventsProvider.setSelectedType(type),
                      ),
                    ),
                    FilterChip(
                      label: const Text('Show cancelled'),
                      selected: eventsProvider.showCancelled,
                      onSelected: eventsProvider.setShowCancelled,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (events.isEmpty)
                  const EmptyStateView(
                    icon: Icons.event_outlined,
                    title: 'No upcoming events',
                    message:
                        'Try changing the event filter or schedule a new practice, game, or community event.',
                  )
                else
                  for (final event in events) ...[
                    EventCard(
                      event: event,
                      summary: eventsProvider.attendanceSummary(event.id),
                      userResponse:
                          eventsProvider.userResponse(event.id, user?.id),
                      canManage:
                          eventsProvider.canManageEvent(event, user?.id),
                      onRespond: (status) =>
                          _handleRespond(context, event, status),
                      onEdit: () => EventFormScreen.openEdit(
                        context,
                        event: event,
                        eventsProvider: eventsProvider,
                        teamsProvider: teamsProvider,
                        authProvider: authProvider,
                      ),
                      onCancel: () => _confirmCancel(context, event),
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
