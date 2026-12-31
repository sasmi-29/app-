import 'package:material_ui/material_ui.dart';

import '../models/sport_team.dart';
import '../theme/app_spacing.dart';
import 'status_badge.dart';
import 'surface_card.dart';

class TeamCard extends StatelessWidget {
  const TeamCard({
    super.key,
    required this.team,
    required this.isJoined,
    required this.onTap,
    required this.onToggleJoin,
    this.isSaved = false,
    this.onToggleSave,
  });

  final SportTeam team;
  final bool isJoined;
  final VoidCallback onTap;
  final VoidCallback onToggleJoin;
  final bool isSaved;
  final VoidCallback? onToggleSave;

  static BadgeTone skillTone(SkillLevel level) {
    return switch (level) {
      SkillLevel.allLevels => BadgeTone.info,
      SkillLevel.beginner => BadgeTone.success,
      SkillLevel.intermediate => BadgeTone.warning,
      SkillLevel.competitive => BadgeTone.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label:
          '${team.name}, ${team.sport.label}, ${team.skillLevel.label}, ${team.location}, ${team.neighbourhood}',
      child: SurfaceCard(
        onTap: onTap,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  team.sport.icon,
                  color: colors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      team.schedule,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onToggleSave != null)
                IconButton(
                  onPressed: onToggleSave,
                  visualDensity: VisualDensity.compact,
                  tooltip: isSaved ? 'Remove saved team' : 'Save team',
                  icon: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: isSaved ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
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
                tone: skillTone(team.skillLevel),
              ),
              if (!team.isOpenForNewPlayers)
                const StatusBadge(
                  icon: Icons.hourglass_empty_rounded,
                  label: 'Waitlist',
                  tone: BadgeTone.neutral,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${team.location} · ${team.neighbourhood}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(
                Icons.group_outlined,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${team.memberCount}/${team.maxMembers} players'
                  '${team.isOpenForNewPlayers ? ' · ${team.spotsLeft} open' : ''}',
                  style: textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const Spacer(),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: isJoined
                    ? OutlinedButton.icon(
                        onPressed: onToggleJoin,
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('Joined'),
                      )
                    : FilledButton.icon(
                        onPressed: onToggleJoin,
                        icon: Icon(
                          team.isOpenForNewPlayers
                              ? Icons.add_rounded
                              : Icons.bookmark_add_outlined,
                          size: 18,
                        ),
                        label: Text(
                          team.isOpenForNewPlayers
                              ? 'Join team'
                              : 'Join waitlist',
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
