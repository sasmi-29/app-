import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/section_header.dart';

class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key, this.onBrowseTeams});

  final VoidCallback? onBrowseTeams;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ResponsiveContainer(
        padding: Responsive.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'My Teams',
              subtitle: 'Keep track of the neighbourhood squads you have joined.',
            ),
            const SizedBox(height: AppSpacing.xl),
            Expanded(
              child: EmptyStateView(
                icon: Icons.groups_outlined,
                title: 'No teams joined yet',
                message:
                    'Explore friendly local teams by sport, location, and skill level to get started.',
                actionLabel: onBrowseTeams == null ? null : 'Browse teams',
                onAction: onBrowseTeams,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
