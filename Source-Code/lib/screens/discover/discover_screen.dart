import 'package:material_ui/material_ui.dart';

import '../../models/sport_team.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import '../../providers/resources_provider.dart';
import '../../providers/teams_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/privacy_guard.dart';
import '../../utils/responsive.dart';
import '../../widgets/active_filters_bar.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/loading_state_view.dart';
import '../../widgets/membership_requests_section.dart';
import '../../widgets/team_card.dart';
import '../../widgets/team_resources_section.dart';
import '../notifications/notifications_screen.dart';
import '../teams/create_team_screen.dart';
import '../teams/edit_team_screen.dart';
import 'team_detail_page.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({
    super.key,
    required this.teamsProvider,
    required this.authProvider,
    this.resourcesProvider,
    this.notificationsProvider,
    this.onRequestSignIn,
  });

  final TeamsProvider teamsProvider;
  final AuthProvider authProvider;
  final ResourcesProvider? resourcesProvider;
  final NotificationsProvider? notificationsProvider;
  final VoidCallback? onRequestSignIn;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openTeamDetails(BuildContext context, SportTeam team) {
    TeamDetailPage.open(
      context,
      teamId: team.id,
      teamsProvider: widget.teamsProvider,
      authProvider: widget.authProvider,
      onRequestSignIn: widget.onRequestSignIn,
      onEditTeam: (editable) => EditTeamScreen.open(
        context,
        teamId: editable.id,
        teamsProvider: widget.teamsProvider,
        authProvider: widget.authProvider,
      ),
      organizerRequestsBuilder: (managed) => MembershipRequestsSection(
        teamId: managed.id,
        teamsProvider: widget.teamsProvider,
        authProvider: widget.authProvider,
      ),
      resourcesSectionBuilder: widget.resourcesProvider == null
          ? null
          : (itemTeam) => TeamResourcesSection(
                teamId: itemTeam.id,
                resourcesProvider: widget.resourcesProvider!,
                authProvider: widget.authProvider,
              ),
    );
  }

  void _handleToggleJoin(BuildContext context, SportTeam team) {
    final wasJoined = widget.teamsProvider.isJoined(team.id);
    widget.teamsProvider.toggleJoin(team.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasJoined
              ? 'Removed ${team.name} from your teams.'
              : 'Joined ${team.name}!',
        ),
      ),
    );
  }

  void _resetFilters() {
    _searchController.clear();
    widget.teamsProvider.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListenableBuilder(
        listenable: widget.teamsProvider,
        builder: (context, _) {
          final provider = widget.teamsProvider;
          if (provider.isLoading && provider.allTeams.isEmpty) {
            return const LoadingStateView(
              title: 'Loading teams...',
              message: 'Fetching neighbourhood sports teams on this device.',
            );
          }
          final teams = provider.filteredTeams;
          final locations = provider.availableLocations;

          return ResponsiveContainer(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: Responsive.pagePadding(context).copyWith(bottom: 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (provider.loadError != null) ...[
                          FeedbackBanner(
                            message: provider.loadError!,
                            tone: FeedbackTone.warning,
                            actionLabel: 'Retry',
                            onAction: provider.loadAll,
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusXl),
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.md,
                            children: [
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 560),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'NEIGHBOURHOOD SPORTS',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'Find your local team on Tevora',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Browse ${provider.allTeams.length} friendly teams by sport, neighbourhood, and skill level.',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (widget.notificationsProvider != null)
                                    ListenableBuilder(
                                      listenable: widget.notificationsProvider!,
                                      builder: (ctx, _) {
                                        final count = widget
                                            .notificationsProvider!.unreadCount;
                                        return OutlinedButton.icon(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.white,
                                            side: const BorderSide(
                                              color: Colors.white70,
                                            ),
                                          ),
                                          onPressed: () =>
                                              NotificationsScreen.open(
                                            ctx,
                                            notificationsProvider:
                                                widget.notificationsProvider!,
                                          ),
                                          icon: Icon(
                                            count > 0
                                                ? Icons
                                                    .notifications_active_rounded
                                                : Icons.notifications_outlined,
                                            size: 18,
                                          ),
                                          label: Text(
                                            count > 0
                                                ? 'Alerts ($count)'
                                                : 'Alerts',
                                          ),
                                        );
                                      },
                                    ),
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppColors.primaryDark,
                                    ),
                                    onPressed: () => CreateTeamScreen.open(
                                      context,
                                      teamsProvider: widget.teamsProvider,
                                      authProvider: widget.authProvider,
                                      onRequestSignIn: widget.onRequestSignIn,
                                    ),
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text('Create team'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 680;
                            final searchField = TextField(
                              controller: _searchController,
                              onChanged: provider.setSearchQuery,
                              decoration: InputDecoration(
                                hintText:
                                    'Search teams, sports, parks, organizer, or skill...',
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: provider.searchQuery.isEmpty
                                    ? null
                                    : IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          provider.setSearchQuery('');
                                        },
                                        tooltip: 'Clear search',
                                        icon: const Icon(Icons.close_rounded),
                                      ),
                              ),
                            );

                            final locationDropdown =
                                DropdownButtonFormField<String?>(
                              initialValue: provider.selectedLocation,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Neighbourhood',
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                              items: [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text('All neighbourhoods'),
                                ),
                                ...locations.map(
                                  (loc) => DropdownMenuItem<String?>(
                                    value: loc,
                                    child: Text(
                                      loc,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: provider.setLocation,
                            );

                            if (isWide) {
                              return Row(
                                children: [
                                  Expanded(flex: 3, child: searchField),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(flex: 2, child: locationDropdown),
                                ],
                              );
                            }

                            return Column(
                              children: [
                                searchField,
                                const SizedBox(height: AppSpacing.sm),
                                locationDropdown,
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text('Sport', style: textTheme.labelLarge),
                        const SizedBox(height: AppSpacing.xs),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: const Text('All sports'),
                                  selected: provider.selectedSport == null,
                                  onSelected: (_) => provider.setSport(null),
                                ),
                              ),
                              ...SportCategory.values.map(
                                (sport) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    avatar: Icon(sport.icon, size: 17),
                                    label: Text(sport.label),
                                    selected: provider.selectedSport == sport,
                                    onSelected: (_) => provider.setSport(sport),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text('Skill level', style: textTheme.labelLarge),
                              TextButton.icon(
                              onPressed: () async {
                                final userArea = widget
                                        .authProvider.currentUser?.neighbourhood
                                        .trim() ??
                                    '';
                                if (userArea.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Sign in and add your neighbourhood on Profile to filter to your area.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                final allowed =
                                    await PrivacyGuard.confirmUseNeighbourhood(
                                  context,
                                  neighbourhood: userArea,
                                );
                                if (!allowed || !context.mounted) return;
                                final matched = locations
                                    .where((l) =>
                                        l.toLowerCase() ==
                                        userArea.toLowerCase())
                                    .firstOrNull;
                                if (matched != null) {
                                  provider.setLocation(matched);
                                } else {
                                  _searchController.text = userArea;
                                  provider.setSearchQuery(userArea);
                                }
                              },
                              icon: const Icon(
                                Icons.my_location_rounded,
                                size: 16,
                              ),
                              label: const Text('Use my area'),
                            ),
                          ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilterChip(
                              label: const Text('Any skill'),
                              selected: provider.selectedSkillLevel == null,
                              onSelected: (_) => provider.setSkillLevel(null),
                            ),
                            ...SkillLevel.values.map(
                              (level) => FilterChip(
                                label: Text(level.label),
                                selected: provider.selectedSkillLevel == level,
                                onSelected: (_) =>
                                    provider.setSkillLevel(level),
                              ),
                            ),
                            FilterChip(
                              avatar: Icon(
                                Icons.check_circle_outline_rounded,
                                size: 17,
                                color: provider.onlyOpenTeams
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                              label: const Text('Open spots only'),
                              selected: provider.onlyOpenTeams,
                              onSelected: provider.setOnlyOpenTeams,
                            ),
                          ],
                        ),
                        ActiveFiltersBar(
                          searchQuery: provider.searchQuery,
                          selectedSport: provider.selectedSport,
                          selectedLocation: provider.selectedLocation,
                          selectedSkillLevel: provider.selectedSkillLevel,
                          onlyOpenTeams: provider.onlyOpenTeams,
                          onClearSearch: () {
                            _searchController.clear();
                            provider.setSearchQuery('');
                          },
                          onClearSport: () => provider.setSport(null),
                          onClearLocation: () => provider.setLocation(null),
                          onClearSkillLevel: () => provider.setSkillLevel(null),
                          onClearOpenOnly: () =>
                              provider.setOnlyOpenTeams(false),
                          onClearAll: _resetFilters,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Text(
                              '${teams.length} ${teams.length == 1 ? 'team' : 'teams'} found'
                              '${provider.hasActiveFilters ? ' (${provider.activeFilterCount} active)' : ''}',
                              style: textTheme.titleSmall,
                            ),
                            const Spacer(),
                            if (provider.hasActiveFilters)
                              TextButton.icon(
                                onPressed: _resetFilters,
                                icon: const Icon(Icons.refresh_rounded,
                                    size: 18),
                                label: const Text('Clear filters'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (teams.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'No matching teams',
                      message:
                          'Try clearing a sport, skill level, or neighbourhood filter to see more teams.',
                      actionLabel: 'Clear filters',
                      onAction: _resetFilters,
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      Responsive.pagePadding(context).left,
                      0,
                      Responsive.pagePadding(context).right,
                      28,
                    ),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final cols =
                            Responsive.gridColumns(constraints.crossAxisExtent);
                        return SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 296,
                          ),
                          itemCount: teams.length,
                          itemBuilder: (context, index) {
                            final team = teams[index];
                            final joined = provider.isJoined(team.id);
                            return TeamCard(
                              team: team,
                              isJoined: joined,
                              isSaved: provider.isSaved(team.id),
                              onToggleSave: () =>
                                  provider.toggleSaveTeam(team.id),
                              onToggleJoin: () =>
                                  _handleToggleJoin(context, team),
                              onTap: () => _openTeamDetails(context, team),
                            );
                          },
                        );
                      },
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
