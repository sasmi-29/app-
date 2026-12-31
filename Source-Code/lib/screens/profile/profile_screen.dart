import 'package:material_ui/material_ui.dart';

import '../../models/team_event.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_needs_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/teams_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/edit_profile_sheet.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';
import '../auth/sign_in_screen.dart';
import '../auth/sign_out_screen.dart';
import '../auth/sign_up_screen.dart';
import '../community/community_need_detail_page.dart';
import '../discover/team_detail_page.dart';
import '../notifications/notifications_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.authProvider,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.teamsProvider,
    this.eventsProvider,
    this.needsProvider,
    this.notificationsProvider,
    this.joinedTeamsCount = 0,
  });

  final AuthProvider authProvider;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final TeamsProvider? teamsProvider;
  final EventsProvider? eventsProvider;
  final CommunityNeedsProvider? needsProvider;
  final NotificationsProvider? notificationsProvider;
  final int joinedTeamsCount;

  void _openSignIn(BuildContext context) {
    authProvider.clearError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SignInScreen(
          authProvider: authProvider,
          onGoToSignUp: () {
            Navigator.of(routeContext).pop();
            _openSignUp(context);
          },
          onSignedIn: () {
            Navigator.of(routeContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Welcome back to Tevora!')),
            );
          },
        ),
      ),
    );
  }

  void _openSignUp(BuildContext context) {
    authProvider.clearError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SignUpScreen(
          authProvider: authProvider,
          onGoToSignIn: () {
            Navigator.of(routeContext).pop();
            _openSignIn(context);
          },
          onSignedUp: () {
            Navigator.of(routeContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Your Tevora account is ready.')),
            );
          },
        ),
      ),
    );
  }

  void _openSignOut(BuildContext context) {
    authProvider.clearError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SignOutScreen(
          authProvider: authProvider,
          onSignedOut: () {
            Navigator.of(routeContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('You have signed out safely.')),
            );
          },
          onCancel: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final listenables = <Listenable>[
      authProvider,
      ?teamsProvider,
      ?eventsProvider,
      ?needsProvider,
      ?notificationsProvider,
    ];

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge(listenables),
        builder: (context, _) {
          final user = authProvider.currentUser;
          final joinedTeams = teamsProvider?.joinedTeams ?? const [];
          final organizedTeams =
              teamsProvider?.teamsOrganizedBy(user?.id) ?? const [];
          final savedTeams = teamsProvider?.savedTeams ?? const [];
          final followedNeeds = needsProvider?.followedNeeds ?? const [];
          final unreadCount = notificationsProvider?.unreadCount ?? 0;

          final userTeamsMap = {
            for (final t in [...organizedTeams, ...joinedTeams]) t.id: t,
          };
          final allEvents = eventsProvider?.allEvents ?? const <TeamEvent>[];
          final upcomingEvents = allEvents.where((ev) {
            if (ev.isCancelled) return false;
            final rsvp = eventsProvider?.userResponse(ev.id, user?.id);
            return rsvp == AttendanceStatus.going ||
                rsvp == AttendanceStatus.maybe ||
                userTeamsMap.containsKey(ev.teamId);
          }).take(4).toList();

          final recentActivity = <String>[
            if (teamsProvider != null)
              for (final req in teamsProvider!.requestsByUser(user?.id).take(3))
                'Membership request (${req.status.label}): ${teamsProvider!.teamById(req.teamId)?.name ?? 'Team'}',
            if (needsProvider != null && user != null)
              for (final need in needsProvider!.allNeeds
                  .where((n) => n.isHelpedBy(user.id))
                  .take(3))
                'Offered help on: ${need.title}',
            if (notificationsProvider != null)
              for (final n in notificationsProvider!.allNotifications.take(2))
                n.title,
          ];

          return ResponsiveContainer(
            maxWidth: 820,
            child: ListView(
              padding: Responsive.pagePadding(context),
              children: [
                SectionHeader(
                  title: 'Profile',
                  subtitle:
                      'Your teams, upcoming events, saved items, and preferences.',
                  trailing: notificationsProvider == null
                      ? null
                      : OutlinedButton.icon(
                          onPressed: () => NotificationsScreen.open(
                            context,
                            notificationsProvider: notificationsProvider!,
                          ),
                          icon: Icon(
                            unreadCount > 0
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_outlined,
                            size: 18,
                          ),
                          label: Text(
                            unreadCount > 0
                                ? 'Alerts ($unreadCount)'
                                : 'Alerts',
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (user == null)
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: colors.primaryContainer,
                              child: Icon(
                                Icons.person_outline_rounded,
                                size: 30,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Browsing as guest',
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Sign in or create a free account to customize your profile and track your activity.',
                                    style: textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _openSignIn(context),
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('Sign in'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _openSignUp(context),
                              icon: const Icon(Icons.person_add_outlined),
                              label: const Text('Create account'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onPrimary,
                              child: Text(
                                user.initials,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.fullName,
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(user.email, style: textTheme.bodyMedium),
                                  if (user.bio.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(user.bio, style: textTheme.bodyLarge),
                                  ],
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      StatusBadge(
                                        icon: Icons.location_on_outlined,
                                        label: user.neighbourhood.isEmpty
                                            ? 'Local resident'
                                            : user.neighbourhood,
                                        tone: BadgeTone.primary,
                                      ),
                                      StatusBadge(
                                        icon: Icons.groups_outlined,
                                        label:
                                            '${teamsProvider?.joinedCount ?? joinedTeamsCount} joined',
                                        tone: BadgeTone.success,
                                      ),
                                      StatusBadge(
                                        icon: Icons.bookmark_outline_rounded,
                                        label:
                                            '${savedTeams.length} saved',
                                        tone: BadgeTone.info,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () => EditProfileSheet.show(
                                context,
                                user: user,
                                authProvider: authProvider,
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: const Text('Edit profile'),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colors.error,
                                side: BorderSide(
                                  color: colors.error.withValues(alpha: 0.45),
                                ),
                              ),
                              onPressed: () => _openSignOut(context),
                              icon: const Icon(Icons.logout_rounded, size: 18),
                              label: const Text('Sign out'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your teams', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      if (userTeamsMap.isEmpty)
                        Text(
                          'Join or create a team from Discover to see it here.',
                          style: textTheme.bodyMedium,
                        )
                      else
                        for (final team in userTeamsMap.values) ...[
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(team.sport.icon, color: colors.primary),
                            title: Text(team.name),
                            subtitle: Text(
                              '${team.sport.label} · ${team.neighbourhood}',
                            ),
                            trailing: teamsProvider == null
                                ? null
                                : const Icon(Icons.chevron_right_rounded),
                            onTap: teamsProvider == null
                                ? null
                                : () => TeamDetailPage.open(
                                      context,
                                      teamId: team.id,
                                      teamsProvider: teamsProvider!,
                                      authProvider: authProvider,
                                    ),
                          ),
                        ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Upcoming events', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      if (upcomingEvents.isEmpty)
                        Text(
                          'RSVP to practices or games in Schedule to track them here.',
                          style: textTheme.bodyMedium,
                        )
                      else
                        for (final event in upcomingEvents)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              event.type.icon,
                              color: colors.primary,
                            ),
                            title: Text(event.title),
                            subtitle: Text(
                              '${event.formattedDate} · ${event.timeRange}',
                            ),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Saved teams & followed needs',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (savedTeams.isEmpty && followedNeeds.isEmpty)
                        Text(
                          'Bookmark teams or follow community needs to keep them handy here.',
                          style: textTheme.bodyMedium,
                        )
                      else ...[
                        for (final team in savedTeams)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.bookmark_rounded,
                              color: colors.primary,
                            ),
                            title: Text(team.name),
                            subtitle: Text(
                              'Saved team · ${team.sport.label}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Unsave team',
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () =>
                                  teamsProvider?.toggleSaveTeam(team.id),
                            ),
                            onTap: teamsProvider == null
                                ? null
                                : () => TeamDetailPage.open(
                                      context,
                                      teamId: team.id,
                                      teamsProvider: teamsProvider!,
                                      authProvider: authProvider,
                                    ),
                          ),
                        for (final need in followedNeeds)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.bookmark_added_rounded,
                              color: colors.secondary,
                            ),
                            title: Text(need.title),
                            subtitle: Text(
                              'Followed need · ${need.status.label}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Unfollow need',
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () =>
                                  needsProvider?.toggleFollowNeed(need.id),
                            ),
                            onTap: needsProvider == null
                                ? null
                                : () => CommunityNeedDetailPage.open(
                                      context,
                                      needId: need.id,
                                      needsProvider: needsProvider!,
                                      authProvider: authProvider,
                                    ),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recent activity', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      if (recentActivity.isEmpty)
                        Text(
                          'Your requests, offers to help, and alerts will show up here.',
                          style: textTheme.bodyMedium,
                        )
                      else
                        for (final line in recentActivity)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(line, style: textTheme.bodyMedium),
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Appearance', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Choose how Tevora looks on your phone or desktop.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {themeMode},
                        onSelectionChanged: (selection) {
                          if (selection.isNotEmpty) {
                            onThemeModeChanged(selection.first);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.shield_outlined, color: colors.primary),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'Privacy & permissions',
                            style: textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '• Organizer and applicant email addresses are hidden from unauthorized users.\n'
                        '• Location is optional and only applied when you explicitly tap "Use my area".\n'
                        '• Account passwords are stored locally using salted SHA-256 hashes.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
