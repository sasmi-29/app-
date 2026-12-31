import 'package:material_ui/material_ui.dart';

import '../models/sport_team.dart';
import '../theme/app_spacing.dart';
import '../utils/team_validators.dart';

class TeamFormFields extends StatelessWidget {
  const TeamFormFields({
    super.key,
    required this.nameController,
    required this.neighbourhoodController,
    required this.venueController,
    required this.scheduleController,
    required this.maxMembersController,
    required this.descriptionController,
    required this.selectedSport,
    required this.selectedSkillLevel,
    required this.isOpenForNewPlayers,
    required this.onSportChanged,
    required this.onSkillLevelChanged,
    required this.onOpenChanged,
    this.minMembersAllowed = 2,
    this.enabled = true,
  });

  final TextEditingController nameController;
  final TextEditingController neighbourhoodController;
  final TextEditingController venueController;
  final TextEditingController scheduleController;
  final TextEditingController maxMembersController;
  final TextEditingController descriptionController;
  final SportCategory? selectedSport;
  final SkillLevel selectedSkillLevel;
  final bool isOpenForNewPlayers;
  final ValueChanged<SportCategory?> onSportChanged;
  final ValueChanged<SkillLevel> onSkillLevelChanged;
  final ValueChanged<bool> onOpenChanged;
  final int minMembersAllowed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: nameController,
          enabled: enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Team name *',
            hintText: 'e.g. Riverbend Morning Strikers',
            prefixIcon: Icon(Icons.groups_outlined),
          ),
          validator: TeamValidators.teamName,
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<SportCategory>(
          initialValue: selectedSport,
          decoration: const InputDecoration(
            labelText: 'Sport *',
            prefixIcon: Icon(Icons.sports_rounded),
          ),
          hint: const Text('Select a sport'),
          items: SportCategory.values
              .map(
                (sport) => DropdownMenuItem<SportCategory>(
                  value: sport,
                  child: Row(
                    children: [
                      Icon(sport.icon, size: 18),
                      const SizedBox(width: 8),
                      Text(sport.label),
                    ],
                  ),
                ),
              )
              .toList(),
          onChanged: enabled ? onSportChanged : null,
          validator: (val) => val == null ? 'Please select a sport.' : null,
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: neighbourhoodController,
          enabled: enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Neighbourhood *',
            hintText: 'e.g. Oakridge',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
          validator: TeamValidators.neighbourhood,
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: venueController,
          enabled: enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Venue / ground *',
            hintText: 'e.g. Oakridge Community Pitch',
            prefixIcon: Icon(Icons.place_outlined),
          ),
          validator: TeamValidators.venue,
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<SkillLevel>(
          initialValue: selectedSkillLevel,
          decoration: const InputDecoration(
            labelText: 'Skill level',
            prefixIcon: Icon(Icons.bar_chart_rounded),
          ),
          items: SkillLevel.values
              .map(
                (level) => DropdownMenuItem<SkillLevel>(
                  value: level,
                  child: Text(level.label),
                ),
              )
              .toList(),
          onChanged: enabled
              ? (level) {
                  if (level != null) onSkillLevelChanged(level);
                }
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: scheduleController,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Schedule *',
            hintText: 'e.g. Saturdays · 8:00 AM',
            prefixIcon: Icon(Icons.schedule_rounded),
          ),
          validator: TeamValidators.schedule,
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: maxMembersController,
          enabled: enabled,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Maximum players *',
            hintText: 'e.g. 16',
            prefixIcon: Icon(Icons.people_outline_rounded),
          ),
          validator: (val) =>
              TeamValidators.maxMembers(val, minAllowed: minMembersAllowed),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: descriptionController,
          enabled: enabled,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Description *',
            hintText:
                'Tell neighbours what your team is about, pace, and what to bring.',
            alignLabelWithHint: true,
          ),
          validator: TeamValidators.description,
        ),
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: isOpenForNewPlayers,
          onChanged: enabled ? onOpenChanged : null,
          title: const Text('Open for new players'),
          subtitle: const Text(
            'Turn off to mark the team as waitlist only.',
          ),
        ),
      ],
    );
  }
}
