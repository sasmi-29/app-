import 'package:material_ui/material_ui.dart';

import '../../models/community_need.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_needs_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/surface_card.dart';

class PostNeedScreen extends StatefulWidget {
  const PostNeedScreen({
    super.key,
    required this.needsProvider,
    required this.authProvider,
  });

  final CommunityNeedsProvider needsProvider;
  final AuthProvider authProvider;

  static Future<bool?> open(
    BuildContext context, {
    required CommunityNeedsProvider needsProvider,
    required AuthProvider authProvider,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PostNeedScreen(
          needsProvider: needsProvider,
          authProvider: authProvider,
        ),
      ),
    );
  }

  @override
  State<PostNeedScreen> createState() => _PostNeedScreenState();
}

class _PostNeedScreenState extends State<PostNeedScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  late final TextEditingController _areaController;
  final _whatIsNeededController = TextEditingController();
  final _descriptionController = TextEditingController();
  NeedCategory? _selectedCategory;
  bool _submitted = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _areaController = TextEditingController(
      text: widget.authProvider.currentUser?.neighbourhood ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _areaController.dispose();
    _whatIsNeededController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final user = widget.authProvider.currentUser;
    final postedBy = user?.fullName ?? 'Local resident';
    await widget.needsProvider.postNeed(
      title: _titleController.text,
      category: _selectedCategory!,
      area: _areaController.text,
      whatIsNeeded: _whatIsNeededController.text,
      description: _descriptionController.text,
      postedBy: postedBy,
      ownerId: user?.id,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Community need posted.')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Post community need')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: ResponsiveContainer(
            maxWidth: 640,
            child: SurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Form(
                key: _formKey,
                autovalidateMode: _submitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Share a local sports need',
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ask neighbours for shared equipment, volunteer help, or an available venue.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: _titleController,
                      enabled: !_saving,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Title *',
                        hintText: 'e.g. Spare badminton rackets for beginners',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (val) {
                        final trimmed = val?.trim() ?? '';
                        if (trimmed.isEmpty) return 'Please enter a title.';
                        if (trimmed.length < 4) {
                          return 'Title must be at least 4 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<NeedCategory>(
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category *',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      hint: const Text('Choose a category'),
                      items: NeedCategory.values
                          .map(
                            (cat) => DropdownMenuItem<NeedCategory>(
                              value: cat,
                              child: Row(
                                children: [
                                  Icon(cat.icon, size: 18),
                                  const SizedBox(width: 8),
                                  Text(cat.label),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _saving
                          ? null
                          : (cat) => setState(() => _selectedCategory = cat),
                      validator: (val) =>
                          val == null ? 'Please select a category.' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _areaController,
                      enabled: !_saving,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Neighbourhood / location *',
                        hintText: 'e.g. Oakridge',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (val) => (val?.trim().isEmpty ?? true)
                          ? 'Please enter a neighbourhood or location.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _whatIsNeededController,
                      enabled: !_saving,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'What is needed (summary)',
                        hintText: 'e.g. 6 spare rackets or 2 volunteers',
                        prefixIcon: Icon(Icons.checklist_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _descriptionController,
                      enabled: !_saving,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Description *',
                        hintText:
                            'Explain what is needed, when it is needed, and how neighbours can help.',
                        alignLabelWithHint: true,
                      ),
                      validator: (val) {
                        final trimmed = val?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Please add a description.';
                        }
                        if (trimmed.length < 15) {
                          return 'Description should be at least 15 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: _saving ? null : _submit,
                      icon: const Icon(Icons.post_add_rounded),
                      label: const Text('Post need'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
