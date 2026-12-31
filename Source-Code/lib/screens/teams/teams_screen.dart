import 'package:material_ui/material_ui.dart';

import '../../models/membership_request.dart';
import '../../models/sport_team.dart';
import '../../providers/auth_provider.dart';
import '../../providers/resources_provider.dart';
import '../../providers/teams_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/loading_state_view.dart';
import '../../widgets/membership_requests_section.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';
import '../../widgets/team_card.dart';
import '../../widgets/team_resources_section.dart';
import '../discover/team_detail_page.dart';
import 'create_team_screen.dart';
import 'edit_team_screen.dart';

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({
    super.key,
    required this.teamsProvider,
    required this.authProvider,
    this.resourcesProvider,
    this.onBrowseTeams,
    this.onRequestSignIn,
  });

  final TeamsProvider teamsProvider;
  final AuthProvider authProvider;
  final ResourcesProvider? resourcesProvider;
  final VoidCallback? onBrowseTeams;
  final VoidCallback? onRequestSignIn;

  void _openTeamDetails(BuildContext context, SportTeam team) {
    TeamDetailPage.open(
      context,
      teamId: team.id,
      teamsProvider: teamsProvider,
      authProvider: authProvider,
      onRequestSignIn: onRequestSignIn,
      onEditTeam: (editable) => EditTeamScreen.open(
        context,
        teamId: editable.id,
        teamsProvider: teamsProvider,
        authProvider: authProvider,
      ),
      organizerRequestsBuilder: (managed) => MembershipRequestsSection(
        teamId: managed.id,
        teamsProvider: teamsProvider,
        authProvider: authProvider,
      ),
      resourcesSectionBuilder: resourcesProvider == null
          ? null
          : (itemTeam) => TeamResourcesSection(
                teamId: itemTeam.id,
                resourcesProvider: resourcesProvider!,
                authProvider: authProvider,
              ),
    );
  }

  void _openCreateTeam(BuildContext context) {
    CreateTeamScreen.open(
      context,
      teamsProvider: teamsProvider,
      authProvider: authProvider,
      onRequestSignIn: onRequestSignIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([teamsProvider, authProvider]),
        builder: (context, _) {
          final user = authProvider.currentUser;
          if (teamsProvider.isLoading && teamsProvider.allTeams.isEmpty) {
            return const LoadingStateView(
              title: 'Loading your teams...',
              message: 'Restoring saved squads and membership requests.',
            );
          }
          final joined = teamsProvider.joinedTeams;
          final organized = teamsProvider.teamsOrganizedBy(user?.id);
          final pendingForOrganizer =
              teamsProvider.pendingRequestsForOrganizer(user?.id);
          final myRequests = teamsProvider.requestsByUser(user?.id);
          final padding = Responsive.pagePadding(context);

          final isEmptyAll =
              joined.isEmpty && organized.isEmpty && myRequests.isEmpty;

          return ResponsiveContainer(
            child: ListView(
              padding: padding,
              children: [
                SectionHeader(
                  title: 'My Teams',
                  subtitle: organized.isEmpty && joined.isEmpty
                      ? 'Create a team or browse squads around your neighbourhood.'
                      : 'Manage your organized teams, requests, and joined squads.',
                  trailing: FilledButton.icon(
                    onPressed: () => _openCreateTeam(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Create team'),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (teamsProvider.loadError != null) ...[
                  FeedbackBanner(
                    message: teamsProvider.loadError!,
                    tone: FeedbackTone.warning,
                    actionLabel: 'Retry',
                    onAction: teamsProvider.loadAll,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (isEmptyAll)
                  EmptyStateView(
                    icon: Icons.groups_outlined,
                    title: 'No teams yet',
                    message:
                        'Explore friendly local teams or start a new team for your neighbourhood.',
                    actionLabel:
                        onBrowseTeams == null ? null : 'Browse teams',
                    onAction: onBrowseTeams,
                  )
                else ...[
                  if (pendingForOrganizer.isNotEmpty) ...[
                    const SectionHeader(
                      title: 'Requests to review',
                      subtitle:
                          'Approve or decline neighbours asking to join your teams.',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final team in organized)
                      if (teamsProvider
                          .pendingRequestsForTeam(team.id)
                          .isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(team.name, style: textTheme.titleSmall),
                        ),
                        MembershipRequestsSection(
                          teamId: team.id,
                          teamsProvider: teamsProvider,
                          authProvider: authProvider,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                  ],
                  if (organized.isNotEmpty) ...[
                    const SectionHeader(
                      title: 'Teams you organize',
                      subtitle:
                          'Tap Edit to update details or open a team to review requests.',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final team in organized) ...[
                      SurfaceCard(
                        onTap: () => _openTeamDetails(context, team),
                        child: Row(
                          children: [
                            Icon(team.sport.icon, size: 28),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(team.name, style: textTheme.titleMedium),
                                  Text(
                                    '${team.sport.label} · ${team.neighbourhood} · ${team.skillLevel.label}',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => EditTeamScreen.open(
                                context,
                                teamId: team.id,
                                teamsProvider: teamsProvider,
                                authProvider: authProvider,
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 17),
                              label: const Text('Edit'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (myRequests.isNotEmpty) ...[
                    const SectionHeader(
                      title: 'My membership requests',
                      subtitle: 'Track the status of teams you asked to join.',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final req in myRequests) ...[
                      _ResidentRequestTile(
                        request: req,
                        team: teamsProvider.teamById(req.teamId),
                        onTapTeam: () {
                          final team = teamsProvider.teamById(req.teamId);
                          if (team != null) _openTeamDetails(context, team);
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (joined.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Joined squads',
                      subtitle:
                          '${joined.length} local ${joined.length == 1 ? 'team' : 'teams'} saved to your list.',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols =
                            Responsive.gridColumns(constraints.maxWidth);
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 296,
                          ),
                          itemCount: joined.length,
                          itemBuilder: (context, index) {
                            final team = joined[index];
                            return TeamCard(
                              team: team,
                              isJoined: true,
                              isSaved: teamsProvider.isSaved(team.id),
                              onToggleSave: () =>
                                  teamsProvider.toggleSaveTeam(team.id),
                              onToggleJoin: () =>
                                  teamsProvider.toggleJoin(team.id),
                              onTap: () => _openTeamDetails(context, team),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ResidentRequestTile extends StatelessWidget {
  const _ResidentRequestTile({
    required this.request,
    required this.team,
    required this.onTapTeam,
  });

  final MembershipRequest request;
  final SportTeam? team;
  final VoidCallback onTapTeam;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tone = switch (request.status) {
      RequestStatus.pending => BadgeTone.warning,
      RequestStatus.approved => BadgeTone.success,
      RequestStatus.declined => BadgeTone.error,
    };

    return SurfaceCard(
      onTap: team == null ? null : onTapTeam,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  team?.name ?? 'Team',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  team == null
                      ? 'Status updated'
                      : '${team!.sport.label} · ${team!.neighbourhood}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          StatusBadge(label: request.status.label, tone: tone),
        ],
      ),
    );
  }
}
