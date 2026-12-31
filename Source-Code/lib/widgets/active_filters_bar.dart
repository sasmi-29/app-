import 'package:material_ui/material_ui.dart';

import '../models/sport_team.dart';
import '../theme/app_spacing.dart';

/// Displays removable pills for active discovery filters plus a Clear All button.
class ActiveFiltersBar extends StatelessWidget {
  const ActiveFiltersBar({
    super.key,
    required this.searchQuery,
    required this.selectedSport,
    required this.selectedLocation,
    required this.selectedSkillLevel,
    required this.onlyOpenTeams,
    required this.onClearSearch,
    required this.onClearSport,
    required this.onClearLocation,
    required this.onClearSkillLevel,
    required this.onClearOpenOnly,
    required this.onClearAll,
  });

  final String searchQuery;
  final SportCategory? selectedSport;
  final String? selectedLocation;
  final SkillLevel? selectedSkillLevel;
  final bool onlyOpenTeams;
  final VoidCallback onClearSearch;
  final VoidCallback onClearSport;
  final VoidCallback onClearLocation;
  final VoidCallback onClearSkillLevel;
  final VoidCallback onClearOpenOnly;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (searchQuery.trim().isNotEmpty)
        InputChip(
          label: Text('Search: "${searchQuery.trim()}"'),
          onDeleted: onClearSearch,
        ),
      if (selectedSport != null)
        InputChip(
          avatar: Icon(selectedSport!.icon, size: 16),
          label: Text('Sport: ${selectedSport!.label}'),
          onDeleted: onClearSport,
        ),
      if (selectedLocation != null)
        InputChip(
          avatar: const Icon(Icons.location_on_outlined, size: 16),
          label: Text('Neighbourhood: $selectedLocation'),
          onDeleted: onClearLocation,
        ),
      if (selectedSkillLevel != null)
        InputChip(
          avatar: const Icon(Icons.bar_chart_rounded, size: 16),
          label: Text('Skill: ${selectedSkillLevel!.label}'),
          onDeleted: onClearSkillLevel,
        ),
      if (onlyOpenTeams)
        InputChip(
          avatar: const Icon(Icons.check_circle_outline_rounded, size: 16),
          label: const Text('Open spots only'),
          onDeleted: onClearOpenOnly,
        ),
    ];

    if (chips.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ...chips,
          ActionChip(
            avatar: const Icon(Icons.clear_all_rounded, size: 17),
            label: const Text('Clear all filters'),
            onPressed: onClearAll,
          ),
        ],
      ),
    );
  }
}
