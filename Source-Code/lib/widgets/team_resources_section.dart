import 'package:material_ui/material_ui.dart';

import '../models/team_resource.dart';
import '../providers/auth_provider.dart';
import '../providers/resources_provider.dart';
import '../theme/app_spacing.dart';
import 'resource_form_sheet.dart';
import 'section_header.dart';
import 'status_badge.dart';
import 'surface_card.dart';

class TeamResourcesSection extends StatelessWidget {
  const TeamResourcesSection({
    super.key,
    required this.teamId,
    required this.resourcesProvider,
    required this.authProvider,
  });

  final String teamId;
  final ResourcesProvider resourcesProvider;
  final AuthProvider authProvider;

  BadgeTone _toneFor(ResourceAvailability availability) {
    return switch (availability) {
      ResourceAvailability.available => BadgeTone.success,
      ResourceAvailability.inUse => BadgeTone.warning,
      ResourceAvailability.needed => BadgeTone.error,
    };
  }

  Future<void> _addItem(BuildContext context) async {
    final result = await ResourceFormSheet.show(context);
    if (result == null || !context.mounted) return;
    final sharedBy = authProvider.currentUser?.fullName ?? 'Resident';
    await resourcesProvider.addResource(
      teamId: teamId,
      itemName: result.itemName,
      details: result.details,
      availability: result.availability,
      sharedBy: sharedBy,
      notes: result.notes,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${result.itemName}" to shared resources.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: resourcesProvider,
      builder: (context, _) {
        final items = resourcesProvider.resourcesForTeam(teamId);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Shared equipment & supplies',
              subtitle:
                  'Track shared gear, availability, and helpful team notes.',
              trailing: FilledButton.tonalIcon(
                onPressed: () => _addItem(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add item'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (items.isEmpty)
              SurfaceCard(
                child: Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'No shared resources listed yet. Add cones, balls, kits, or supplies your team shares.',
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final item in items) ...[
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.itemName, style: textTheme.titleSmall),
                                const SizedBox(height: 2),
                                Text(item.details, style: textTheme.bodyMedium),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            icon: item.availability.icon,
                            label: item.availability.label,
                            tone: _toneFor(item.availability),
                          ),
                        ],
                      ),
                      if (item.notes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Note: ${item.notes}',
                          style: textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Shared by ${item.sharedBy}',
                              style: textTheme.bodySmall,
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: 'Manage item',
                            onSelected: (value) {
                              if (value == 'delete') {
                                resourcesProvider.removeResource(item.id);
                              } else {
                                final next = ResourceAvailability.values
                                    .firstWhere((a) => a.name == value);
                                resourcesProvider.updateAvailability(
                                  item.id,
                                  next,
                                );
                              }
                            },
                            itemBuilder: (_) => [
                              ...ResourceAvailability.values.map(
                                (a) => PopupMenuItem<String>(
                                  value: a.name,
                                  child: Text('Mark ${a.label}'),
                                ),
                              ),
                              const PopupMenuDivider(),
                              const PopupMenuItem<String>(
                                value: 'delete',
                                child: Text('Remove item'),
                              ),
                            ],
                          ),
                        ],
                      ),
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
