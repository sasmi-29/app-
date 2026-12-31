import 'package:material_ui/material_ui.dart';

import '../models/team_resource.dart';
import '../theme/app_spacing.dart';

class ResourceFormResult {
  const ResourceFormResult({
    required this.itemName,
    required this.details,
    required this.availability,
    required this.notes,
  });

  final String itemName;
  final String details;
  final ResourceAvailability availability;
  final String notes;
}

class ResourceFormSheet extends StatefulWidget {
  const ResourceFormSheet({super.key});

  static Future<ResourceFormResult?> show(BuildContext context) {
    return showModalBottomSheet<ResourceFormResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const ResourceFormSheet(),
    );
  }

  @override
  State<ResourceFormSheet> createState() => _ResourceFormSheetState();
}

class _ResourceFormSheetState extends State<ResourceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _itemController = TextEditingController();
  final _detailsController = TextEditingController();
  final _notesController = TextEditingController();
  ResourceAvailability _availability = ResourceAvailability.available;
  bool _submitted = false;

  @override
  void dispose() {
    _itemController.dispose();
    _detailsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ResourceFormResult(
        itemName: _itemController.text,
        details: _detailsController.text,
        availability: _availability,
        notes: _notesController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + bottomInset),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              autovalidateMode: _submitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Add shared resource',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Share equipment or supplies available for your team.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _itemController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Item name *',
                      hintText: 'e.g. Match footballs (size 5)',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                    ),
                    validator: (val) => (val?.trim().isEmpty ?? true)
                        ? 'Please enter an item name.'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _detailsController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Details *',
                      hintText: 'e.g. Quantity, size, or condition',
                      prefixIcon: Icon(Icons.description_outlined),
                    ),
                    validator: (val) => (val?.trim().isEmpty ?? true)
                        ? 'Please add item details.'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<ResourceAvailability>(
                    initialValue: _availability,
                    decoration: const InputDecoration(
                      labelText: 'Availability',
                      prefixIcon: Icon(Icons.check_circle_outline_rounded),
                    ),
                    items: ResourceAvailability.values
                        .map(
                          (a) => DropdownMenuItem<ResourceAvailability>(
                            value: a,
                            child: Text(a.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _availability = value);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      hintText: 'Pickup location, care tips, or return time',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add item'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
