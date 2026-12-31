import 'package:material_ui/material_ui.dart';

import '../../providers/teams_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/section_header.dart';
import '../../widgets/team_card.dart';
import '../discover/team_detail_sheet.dart';

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({
    super.key,
    required this.teamsProvider,
    this.onBrowseTeams,
  });

  final TeamsProvider teamsProvider;
  final VoidCallback? onBrowseTeams;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: teamsProvider,
        builder: (context, _) {
          final joined = teamsProvider.joinedTeams;
          final padding = Responsive.pagePadding(context);

          return ResponsiveContainer(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'My Teams',
                  subtitle: joined.isEmpty
                      ? 'Keep track of the neighbourhood squads you have joined.'
                      : 'You are part of ${joined.length} local ${joined.length == 1 ? 'team' : 'teams'}.',
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: joined.isEmpty
                      ? EmptyStateView(
                          icon: Icons.groups_outlined,
                          title: 'No teams joined yet',
                          message:
                              'Explore friendly local teams by sport, location, and skill level to get started.',
                          actionLabel:
                              onBrowseTeams == null ? null : 'Browse teams',
                          onAction: onBrowseTeams,
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final cols =
                                Responsive.gridColumns(constraints.maxWidth);
                            return GridView.builder(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                mainAxisExtent: 256,
                              ),
                              itemCount: joined.length,
                              itemBuilder: (context, index) {
                                final team = joined[index];
                                return TeamCard(
                                  team: team,
                                  isJoined: true,
                                  onToggleJoin: () =>
                                      teamsProvider.toggleJoin(team.id),
                                  onTap: () => TeamDetailSheet.show(
                                    context,
                                    team: team,
                                    isJoined: true,
                                    onToggleJoin: () =>
                                        teamsProvider.toggleJoin(team.id),
                                  ),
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
