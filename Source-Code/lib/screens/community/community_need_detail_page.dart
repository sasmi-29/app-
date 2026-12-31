import 'package:material_ui/material_ui.dart';

import '../../models/community_need.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_needs_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/surface_card.dart';

class CommunityNeedDetailPage extends StatefulWidget {
  const CommunityNeedDetailPage({
    super.key,
    required this.needId,
    required this.needsProvider,
    required this.authProvider,
    this.onRequestSignIn,
    this.onCommunityUpdated,
  });

  final String needId;
  final CommunityNeedsProvider needsProvider;
  final AuthProvider authProvider;
  final VoidCallback? onRequestSignIn;
  final void Function(String title, String body)? onCommunityUpdated;

  static Future<void> open(
    BuildContext context, {
    required String needId,
    required CommunityNeedsProvider needsProvider,
    required AuthProvider authProvider,
    VoidCallback? onRequestSignIn,
    void Function(String title, String body)? onCommunityUpdated,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CommunityNeedDetailPage(
          needId: needId,
          needsProvider: needsProvider,
          authProvider: authProvider,
          onRequestSignIn: onRequestSignIn,
          onCommunityUpdated: onCommunityUpdated,
        ),
      ),
    );
  }

  static BadgeTone statusTone(NeedStatus status) {
    return switch (status) {
      NeedStatus.open => BadgeTone.info,
      NeedStatus.inProgress => BadgeTone.warning,
      NeedStatus.resolved => BadgeTone.success,
    };
  }

  @override
  State<CommunityNeedDetailPage> createState() =>
      _CommunityNeedDetailPageState();
}

class _CommunityNeedDetailPageState extends State<CommunityNeedDetailPage> {
  final _updateController = TextEditingController();
  NeedStatus? _draftStatus;

  @override
  void dispose() {
    _updateController.dispose();
    super.dispose();
  }

  Future<void> _openOfferHelpDialog(
    BuildContext context,
    CommunityNeed need,
  ) async {
    final user = widget.authProvider.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in to offer help.'),
          action: widget.onRequestSignIn == null
              ? null
              : SnackBarAction(
                  label: 'Sign in',
                  onPressed: widget.onRequestSignIn!,
                ),
        ),
      );
      return;
    }

    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Offer help'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Needed: ${need.displayWhatIsNeeded}',
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'How can you help? *',
                  hintText: 'e.g. I can lend 10 cones on Saturday morning.',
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
            icon: const Icon(Icons.volunteer_activism_outlined, size: 18),
            label: const Text('Send offer'),
          ),
        ],
      ),
    );
    final message = controller.text.trim();
    controller.dispose();

    if (ok != true || !context.mounted) return;
    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please share a short note on how you can help.')),
      );
      return;
    }

    await widget.needsProvider.offerHelp(
      needId: need.id,
      user: user,
      message: message,
    );
    widget.onCommunityUpdated?.call(
      'Help offered: ${need.title}',
      '${user.fullName} offered to help: "$message"',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thank you! Your offer to help is visible.')),
    );
  }

  Future<void> _postOwnerUpdate(CommunityNeed need) async {
    final user = widget.authProvider.currentUser;
    if (user == null) return;
    final message = _updateController.text.trim();
    final nextStatus = _draftStatus ?? need.status;
    if (message.isEmpty) {
      await widget.needsProvider.updateStatus(
        needId: need.id,
        actorUserId: user.id,
        status: nextStatus,
      );
      widget.onCommunityUpdated?.call(
        'Need status updated',
        '"${need.title}" is now ${nextStatus.label}.',
      );
    } else {
      await widget.needsProvider.postProgressUpdate(
        needId: need.id,
        owner: user,
        message: message,
        status: nextStatus,
      );
      _updateController.clear();
      widget.onCommunityUpdated?.call(
        'Progress update: ${need.title}',
        '${nextStatus.label} — $message',
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Progress update saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([widget.needsProvider, widget.authProvider]),
      builder: (context, _) {
        final need = widget.needsProvider.needById(widget.needId);
        if (need == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Community need')),
            body: const Center(child: Text('This need could not be found.')),
          );
        }

        final user = widget.authProvider.currentUser;
        final isOwner = need.isOwnedBy(user?.id);
        final isFollowing = widget.needsProvider.isFollowing(need.id);
        final isHelping = need.isHelpedBy(user?.id);
        final currentDraft = _draftStatus ?? need.status;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Community need'),
            actions: [
              IconButton(
                onPressed: () =>
                    widget.needsProvider.toggleFollowNeed(need.id),
                tooltip: isFollowing ? 'Unfollow need' : 'Follow need',
                icon: Icon(
                  isFollowing
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_none_rounded,
                  color: isFollowing ? colors.primary : null,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContainer(
              maxWidth: 820,
              child: ListView(
                padding: Responsive.pagePadding(context),
                children: [
                  SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            StatusBadge(
                              icon: need.category.icon,
                              label: need.category.label,
                              tone: BadgeTone.primary,
                            ),
                            StatusBadge(
                              label: need.status.label,
                              tone: CommunityNeedDetailPage.statusTone(
                                need.status,
                              ),
                            ),
                            if (isOwner)
                              const StatusBadge(
                                icon: Icons.verified_user_outlined,
                                label: 'Owner',
                                tone: BadgeTone.neutral,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(need.title, style: textTheme.headlineSmall),
                        const SizedBox(height: 6),
                        Text(
                          '${need.area} · Posted by ${need.postedBy}',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withValues(alpha: 0.45),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'What is needed',
                                style: textTheme.labelLarge?.copyWith(
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                need.displayWhatIsNeeded,
                                style: textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(need.description, style: textTheme.bodyLarge),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            if (!need.isResolved)
                              FilledButton.icon(
                                onPressed: () =>
                                    _openOfferHelpDialog(context, need),
                                icon: const Icon(
                                  Icons.volunteer_activism_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  isHelping
                                      ? 'Update my offer'
                                      : 'Offer help',
                                ),
                              ),
                            if (isHelping && user != null)
                              OutlinedButton(
                                onPressed: () => widget.needsProvider
                                    .withdrawHelp(
                                  needId: need.id,
                                  userId: user.id,
                                ),
                                child: const Text('Withdraw offer'),
                              ),
                            OutlinedButton.icon(
                              onPressed: () => widget.needsProvider
                                  .toggleFollowNeed(need.id),
                              icon: Icon(
                                isFollowing
                                    ? Icons.bookmark_added_rounded
                                    : Icons.bookmark_add_outlined,
                                size: 18,
                              ),
                              label: Text(
                                isFollowing ? 'Following' : 'Follow need',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Who is helping (${need.helpers.length})',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (need.helpers.isEmpty)
                          Text(
                            'No neighbours have offered help yet. Be the first to pitch in!',
                            style: textTheme.bodyMedium,
                          )
                        else
                          for (final helper in need.helpers) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 17,
                                  backgroundColor: colors.primaryContainer,
                                  child: Text(
                                    helper.userName.isEmpty
                                        ? '?'
                                        : helper.userName[0].toUpperCase(),
                                    style: TextStyle(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        helper.userName,
                                        style: textTheme.titleSmall,
                                      ),
                                      Text(
                                        helper.message,
                                        style: textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (isOwner) ...[
                    SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Owner progress update',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Update the status and let helpers know how things are moving.',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<NeedStatus>(
                            initialValue: currentDraft,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                              prefixIcon: Icon(Icons.flag_outlined),
                            ),
                            items: NeedStatus.values
                                .map(
                                  (status) => DropdownMenuItem<NeedStatus>(
                                    value: status,
                                    child: Text(status.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (status) {
                              if (status != null) {
                                setState(() => _draftStatus = status);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            controller: _updateController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Progress note (optional)',
                              hintText:
                                  'e.g. Received 10 cones, still need 10 more.',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          FilledButton.icon(
                            onPressed: () => _postOwnerUpdate(need),
                            icon: const Icon(Icons.update_rounded, size: 18),
                            label: const Text('Save progress update'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Progress updates (${need.updates.length})',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (need.updates.isEmpty)
                          Text(
                            'No progress updates posted yet.',
                            style: textTheme.bodyMedium,
                          )
                        else
                          for (final update in need.updates) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.timeline_rounded,
                                  size: 18,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            update.authorName,
                                            style: textTheme.titleSmall,
                                          ),
                                          StatusBadge(
                                            label: update.status.label,
                                            tone: CommunityNeedDetailPage
                                                .statusTone(update.status),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        update.message,
                                        style: textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
