import 'package:material_ui/material_ui.dart';

import '../models/membership_request.dart';
import '../providers/auth_provider.dart';
import '../providers/teams_provider.dart';
import '../theme/app_spacing.dart';
import 'section_header.dart';
import 'status_badge.dart';
import 'surface_card.dart';

class MembershipRequestsSection extends StatelessWidget {
  const MembershipRequestsSection({
    super.key,
    required this.teamId,
    required this.teamsProvider,
    required this.authProvider,
  });

  final String teamId;
  final TeamsProvider teamsProvider;
  final AuthProvider authProvider;

  Future<void> _decide(
    BuildContext context,
    MembershipRequest request, {
    required bool approve,
  }) async {
    final actor = authProvider.currentUser;
    if (actor == null) return;
    try {
      if (approve) {
        await teamsProvider.approveRequest(
          requestId: request.id,
          actorUserId: actor.id,
        );
      } else {
        await teamsProvider.declineRequest(
          requestId: request.id,
          actorUserId: actor.id,
        );
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? 'Approved ${request.userName}.'
                : 'Declined ${request.userName}\'s request.',
          ),
        ),
      );
    } on StateError catch (err) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([teamsProvider, authProvider]),
      builder: (context, _) {
        final team = teamsProvider.teamById(teamId);
        final actor = authProvider.currentUser;
        if (team == null ||
            !teamsProvider.canEditTeam(team, actor?.id)) {
          return const SizedBox.shrink();
        }

        final requests = teamsProvider.requestsForTeam(teamId);
        final pendingCount = requests.where((r) => r.isPending).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Membership requests',
              subtitle: pendingCount == 0
                  ? 'No pending requests to review right now.'
                  : '$pendingCount pending ${pendingCount == 1 ? 'request' : 'requests'} awaiting your decision.',
            ),
            const SizedBox(height: AppSpacing.sm),
            if (requests.isEmpty)
              SurfaceCard(
                child: Row(
                  children: [
                    Icon(Icons.inbox_outlined, color: colors.onSurfaceVariant),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Resident requests to join ${team.name} will appear here.',
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final req in requests) ...[
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: colors.primaryContainer,
                            child: Text(
                              req.userName.isEmpty
                                  ? '?'
                                  : req.userName[0].toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: colors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(req.userName, style: textTheme.titleSmall),
                                Text(req.userEmail, style: textTheme.bodySmall),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: req.status.label,
                            tone: switch (req.status) {
                              RequestStatus.pending => BadgeTone.warning,
                              RequestStatus.approved => BadgeTone.success,
                              RequestStatus.declined => BadgeTone.error,
                            },
                          ),
                        ],
                      ),
                      if (req.message.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '"${req.message}"',
                          style: textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      if (req.isPending) ...[
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            FilledButton.icon(
                              onPressed: () =>
                                  _decide(context, req, approve: true),
                              icon: const Icon(Icons.check_rounded, size: 18),
                              label: const Text('Approve'),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colors.error,
                                side: BorderSide(
                                  color: colors.error.withValues(alpha: 0.45),
                                ),
                              ),
                              onPressed: () =>
                                  _decide(context, req, approve: false),
                              icon: const Icon(Icons.close_rounded, size: 18),
                              label: const Text('Decline'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
          ],
        );
      },
    );
  }
}
