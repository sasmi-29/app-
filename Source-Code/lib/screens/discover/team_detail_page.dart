import 'package:material_ui/material_ui.dart';

import '../../models/membership_request.dart';
import '../../models/sport_team.dart';
import '../../providers/auth_provider.dart';
import '../../providers/teams_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/privacy_guard.dart';
import '../../utils/responsive.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';
import '../../widgets/team_card.dart';

class TeamDetailPage extends StatelessWidget {
  const TeamDetailPage({
    super.key,
    required this.teamId,
    required this.teamsProvider,
    required this.authProvider,
    this.onRequestSignIn,
    this.onEditTeam,
    this.organizerRequestsBuilder,
    this.resourcesSectionBuilder,
  });

  final String teamId;
  final TeamsProvider teamsProvider;
  final AuthProvider authProvider;
  final VoidCallback? onRequestSignIn;
  final void Function(SportTeam team)? onEditTeam;
  final Widget Function(SportTeam team)? organizerRequestsBuilder;
  final Widget Function(SportTeam team)? resourcesSectionBuilder;

  static Future<void> open(
    BuildContext context, {
    required String teamId,
    required TeamsProvider teamsProvider,
    required AuthProvider authProvider,
    VoidCallback? onRequestSignIn,
    void Function(SportTeam team)? onEditTeam,
    Widget Function(SportTeam team)? organizerRequestsBuilder,
    Widget Function(SportTeam team)? resourcesSectionBuilder,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TeamDetailPage(
          teamId: teamId,
          teamsProvider: teamsProvider,
          authProvider: authProvider,
          onRequestSignIn: onRequestSignIn,
          onEditTeam: onEditTeam,
          organizerRequestsBuilder: organizerRequestsBuilder,
          resourcesSectionBuilder: resourcesSectionBuilder,
        ),
      ),
    );
  }

  Future<void> _showRequestDialog(
    BuildContext context,
    SportTeam team, {
    bool isReapply = false,
  }) async {
    final user = authProvider.currentUser;
    if (user == null) {
      if (onRequestSignIn != null) {
        onRequestSignIn!();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please sign in on Profile to request membership.'),
          ),
        );
      }
      return;
    }

    final controller = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isReapply ? 'Reapply to join' : 'Request membership'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Send a quick introduction to ${team.captainName} (organizer of ${team.name}).',
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller,
                maxLines: 3,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Short note (optional)',
                  hintText: 'Share your experience or preferred position...',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text('Send request'),
          ),
        ],
      ),
    );

    final note = controller.text;
    controller.dispose();

    if (submitted != true || !context.mounted) return;
    try {
      await teamsProvider.requestMembership(
        teamId: team.id,
        user: user,
        message: note,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Membership request sent to ${team.name}.'),
        ),
      );
    } on StateError catch (err) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.message)),
      );
    }
  }

  Future<void> _cancelRequest(
    BuildContext context,
    MembershipRequest request,
  ) async {
    final user = authProvider.currentUser;
    if (user == null) return;
    await teamsProvider.cancelRequest(
      requestId: request.id,
      actorUserId: user.id,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Membership request withdrawn.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([teamsProvider, authProvider]),
      builder: (context, _) {
        final team = teamsProvider.teamById(teamId);
        if (team == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Team details')),
            body: const Center(child: Text('This team is no longer available.')),
          );
        }

        final user = authProvider.currentUser;
        final isOrganizer = teamsProvider.canEditTeam(team, user?.id);
        final request = teamsProvider.userRequestForTeam(team.id, user?.id);
        final isSaved = teamsProvider.isSaved(team.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(team.name, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                onPressed: () => teamsProvider.toggleSaveTeam(team.id),
                tooltip: isSaved ? 'Remove saved team' : 'Save team',
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSaved ? colors.primary : null,
                ),
              ),
              if (isOrganizer && onEditTeam != null)
                TextButton.icon(
                  onPressed: () => onEditTeam!(team),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContainer(
              maxWidth: 880,
              child: ListView(
                padding: Responsive.pagePadding(context),
                children: [
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusMd),
                              ),
                              child: Icon(
                                team.sport.icon,
                                size: 32,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    team.name,
                                    style: textTheme.headlineSmall,
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      StatusBadge(
                                        icon: team.sport.icon,
                                        label: team.sport.label,
                                        tone: BadgeTone.primary,
                                      ),
                                      StatusBadge(
                                        icon: Icons.bar_chart_rounded,
                                        label: team.skillLevel.label,
                                        tone: TeamCard.skillTone(
                                          team.skillLevel,
                                        ),
                                      ),
                                      StatusBadge(
                                        icon: team.isOpenForNewPlayers
                                            ? Icons.check_circle_outline_rounded
                                            : Icons.hourglass_empty_rounded,
                                        label: team.isOpenForNewPlayers
                                            ? '${team.spotsLeft} spots open'
                                            : 'Waitlist only',
                                        tone: team.isOpenForNewPlayers
                                            ? BadgeTone.success
                                            : BadgeTone.neutral,
                                      ),
                                      if (isOrganizer)
                                        const StatusBadge(
                                          icon: Icons.verified_user_outlined,
                                          label: 'Organizer',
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
                        Text('About this team', style: textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text(team.description, style: textTheme.bodyLarge),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 620;
                      final cards = [
                        _DetailTile(
                          icon: Icons.schedule_rounded,
                          title: 'Schedule',
                          value: team.schedule,
                        ),
                        _DetailTile(
                          icon: Icons.location_on_outlined,
                          title: 'Venue',
                          value: '${team.location}\n${team.neighbourhood}',
                        ),
                        _DetailTile(
                          icon: Icons.person_outline_rounded,
                          title: 'Organizer',
                          value: (team.organizerEmail != null &&
                                  PrivacyGuard.canViewOrganizerEmail(
                                    team: team,
                                    viewerUserId: user?.id,
                                    viewerRequest: request,
                                  ))
                              ? '${team.captainName}\n${team.organizerEmail}'
                              : (team.organizerEmail == null
                                  ? team.captainName
                                  : '${team.captainName}\nContact hidden until approved'),
                        ),
                        _DetailTile(
                          icon: Icons.groups_outlined,
                          title: 'Squad size',
                          value:
                              '${team.memberCount} of ${team.maxMembers} players',
                        ),
                      ];

                      if (!isWide) {
                        return Column(
                          children: [
                            for (final card in cards) ...[
                              card,
                              const SizedBox(height: AppSpacing.sm),
                            ],
                          ],
                        );
                      }

                      return GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.8,
                        children: cards,
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _MembershipActionCard(
                    team: team,
                    isOrganizer: isOrganizer,
                    isSignedIn: user != null,
                    request: request,
                    onRequest: () => _showRequestDialog(
                      context,
                      team,
                      isReapply: request?.isDeclined ?? false,
                    ),
                    onCancel: request == null
                        ? null
                        : () => _cancelRequest(context, request),
                    onSignIn: onRequestSignIn,
                    onEdit: isOrganizer && onEditTeam != null
                        ? () => onEditTeam!(team)
                        : null,
                  ),
                  if (isOrganizer && organizerRequestsBuilder != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    organizerRequestsBuilder!(team),
                  ],
                  if (resourcesSectionBuilder != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    resourcesSectionBuilder!(team),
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

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: textTheme.labelMedium),
                const SizedBox(height: 3),
                Text(value, style: textTheme.titleSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MembershipActionCard extends StatelessWidget {
  const _MembershipActionCard({
    required this.team,
    required this.isOrganizer,
    required this.isSignedIn,
    required this.request,
    required this.onRequest,
    required this.onCancel,
    required this.onSignIn,
    required this.onEdit,
  });

  final SportTeam team;
  final bool isOrganizer;
  final bool isSignedIn;
  final MembershipRequest? request;
  final VoidCallback onRequest;
  final VoidCallback? onCancel;
  final VoidCallback? onSignIn;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (isOrganizer) {
      return SurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusBadge(
                    icon: Icons.verified_user_outlined,
                    label: 'You organize this team',
                    tone: BadgeTone.info,
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Only you can edit team details and review membership requests.',
                  ),
                ],
              ),
            ),
            if (onEdit != null) ...[
              const SizedBox(width: AppSpacing.sm),
              FilledButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit team'),
              ),
            ],
          ],
        ),
      );
    }

    if (request != null) {
      final (tone, title, subtitle) = switch (request!.status) {
        RequestStatus.pending => (
            BadgeTone.warning,
            'Membership request pending',
            '${team.captainName} will review your request shortly.',
          ),
        RequestStatus.approved => (
            BadgeTone.success,
            'You are an approved member',
            'Welcome to ${team.name}! Check the schedule for your next session.',
          ),
        RequestStatus.declined => (
            BadgeTone.error,
            'Request was declined',
            'You can send a fresh request if your availability changes.',
          ),
      };

      return SurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(label: request!.status.label, tone: tone),
            const SizedBox(height: 8),
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(subtitle, style: textTheme.bodyMedium),
            if (request!.isPending && onCancel != null) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: onCancel,
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('Withdraw request'),
              ),
            ] else if (request!.isDeclined) ...[
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: onRequest,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Request membership again'),
              ),
            ],
          ],
        ),
      );
    }

    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Want to play with ${team.name}?', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            isSignedIn
                ? 'Send a membership request directly to ${team.captainName}.'
                : 'Sign in with your Tevora account to request membership.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: isSignedIn ? onRequest : (onSignIn ?? onRequest),
                icon: Icon(
                  isSignedIn
                      ? Icons.person_add_alt_1_rounded
                      : Icons.login_rounded,
                  size: 18,
                ),
                label: Text(
                  isSignedIn ? 'Request membership' : 'Sign in to request',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
