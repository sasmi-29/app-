import 'package:material_ui/material_ui.dart';

import '../../models/sport_team.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/team_card.dart';

class TeamDetailSheet extends StatelessWidget {
  const TeamDetailSheet({
    super.key,
    required this.team,
    required this.isJoined,
    required this.onToggleJoin,
  });

  final SportTeam team;
  final bool isJoined;
  final VoidCallback onToggleJoin;

  static Future<void> show(
    BuildContext context, {
    required SportTeam team,
    required bool isJoined,
    required VoidCallback onToggleJoin,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TeamDetailSheet(
        team: team,
        isJoined: isJoined,
        onToggleJoin: onToggleJoin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(
                      team.sport.icon,
                      color: colors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(team.name, style: textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          'Captained by ${team.captainName}',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusBadge(
                    icon: team.sport.icon,
                    label: team.sport.label,
                    tone: BadgeTone.primary,
                  ),
                  StatusBadge(
                    icon: Icons.bar_chart_rounded,
                    label: team.skillLevel.label,
                    tone: TeamCard.skillTone(team.skillLevel),
                  ),
                  StatusBadge(
                    icon: team.isOpenForNewPlayers
                        ? Icons.check_circle_outline_rounded
                        : Icons.hourglass_empty_rounded,
                    label: team.isOpenForNewPlayers
                        ? '${team.spotsLeft} spots open'
                        : 'Waitlist open',
                    tone: team.isOpenForNewPlayers
                        ? BadgeTone.success
                        : BadgeTone.neutral,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(team.description, style: textTheme.bodyLarge),
              const SizedBox(height: AppSpacing.md),
              _InfoRow(
                icon: Icons.location_on_outlined,
                label: 'Location',
                value: '${team.location} (${team.neighbourhood})',
              ),
              const SizedBox(height: AppSpacing.xs),
              _InfoRow(
                icon: Icons.schedule_rounded,
                label: 'Schedule',
                value: team.schedule,
              ),
              const SizedBox(height: AppSpacing.xs),
              _InfoRow(
                icon: Icons.groups_outlined,
                label: 'Squad size',
                value: '${team.memberCount} of ${team.maxMembers} residents',
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: () {
                  onToggleJoin();
                  Navigator.of(context).pop();
                },
                icon: Icon(
                  isJoined ? Icons.logout_rounded : Icons.group_add_rounded,
                ),
                label: Text(
                  isJoined
                      ? 'Leave team'
                      : (team.isOpenForNewPlayers
                          ? 'Join this team'
                          : 'Join waitlist'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: textTheme.bodyMedium,
              children: [
                TextSpan(
                  text: '$label: ',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
