import 'package:material_ui/material_ui.dart';

import '../../models/sport_team.dart';
import '../../providers/auth_provider.dart';
import '../../providers/teams_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/form_error_banner.dart';
import '../../widgets/surface_card.dart';
import '../../widgets/team_form_fields.dart';

class CreateTeamScreen extends StatefulWidget {
  const CreateTeamScreen({
    super.key,
    required this.teamsProvider,
    required this.authProvider,
    this.onRequestSignIn,
  });

  final TeamsProvider teamsProvider;
  final AuthProvider authProvider;
  final VoidCallback? onRequestSignIn;

  static Future<SportTeam?> open(
    BuildContext context, {
    required TeamsProvider teamsProvider,
    required AuthProvider authProvider,
    VoidCallback? onRequestSignIn,
  }) {
    return Navigator.of(context).push<SportTeam>(
      MaterialPageRoute<SportTeam>(
        builder: (_) => CreateTeamScreen(
          teamsProvider: teamsProvider,
          authProvider: authProvider,
          onRequestSignIn: onRequestSignIn,
        ),
      ),
    );
  }

  @override
  State<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends State<CreateTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final TextEditingController _neighbourhoodController;
  final _venueController = TextEditingController();
  final _scheduleController = TextEditingController();
  final _maxMembersController = TextEditingController(text: '16');
  final _descriptionController = TextEditingController();

  SportCategory? _selectedSport;
  SkillLevel _selectedSkillLevel = SkillLevel.allLevels;
  bool _isOpenForNewPlayers = true;
  bool _submittedOnce = false;
  bool _saving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _neighbourhoodController = TextEditingController(
      text: widget.authProvider.currentUser?.neighbourhood ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _neighbourhoodController.dispose();
    _venueController.dispose();
    _scheduleController.dispose();
    _maxMembersController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final organizer = widget.authProvider.currentUser;
    if (organizer == null) return;

    setState(() {
      _submittedOnce = true;
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final created = await widget.teamsProvider.createTeam(
        organizer: organizer,
        name: _nameController.text,
        sport: _selectedSport!,
        neighbourhood: _neighbourhoodController.text,
        location: _venueController.text,
        skillLevel: _selectedSkillLevel,
        schedule: _scheduleController.text,
        maxMembers: int.parse(_maxMembersController.text.trim()),
        description: _descriptionController.text,
        isOpenForNewPlayers: _isOpenForNewPlayers,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Created team "${created.name}".')),
      );
      Navigator.of(context).pop(created);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not save your team right now. Please try again.';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.authProvider,
      builder: (context, _) {
        final user = widget.authProvider.currentUser;

        return Scaffold(
          appBar: AppBar(title: const Text('Create a team')),
          body: SafeArea(
            child: user == null
                ? EmptyStateView(
                    icon: Icons.lock_outline_rounded,
                    title: 'Sign in to create a team',
                    message:
                        'You need a Tevora account so residents know who organizes the team and so you can manage requests.',
                    actionLabel:
                        widget.onRequestSignIn == null ? null : 'Go to sign in',
                    onAction: widget.onRequestSignIn == null
                        ? null
                        : () {
                            Navigator.of(context).pop();
                            widget.onRequestSignIn!();
                          },
                  )
                : SingleChildScrollView(
                    padding: Responsive.pagePadding(context),
                    child: ResponsiveContainer(
                      maxWidth: 680,
                      child: SurfaceCard(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: _submittedOnce
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Start a neighbourhood team',
                                style: textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'You will be listed as the organizer (${user.fullName}). Fields marked * are required.',
                                style: textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              if (_errorMessage != null) ...[
                                FormErrorBanner(
                                  message: _errorMessage!,
                                  onDismiss: () =>
                                      setState(() => _errorMessage = null),
                                ),
                                const SizedBox(height: AppSpacing.md),
                              ],
                              TeamFormFields(
                                nameController: _nameController,
                                neighbourhoodController:
                                    _neighbourhoodController,
                                venueController: _venueController,
                                scheduleController: _scheduleController,
                                maxMembersController: _maxMembersController,
                                descriptionController: _descriptionController,
                                selectedSport: _selectedSport,
                                selectedSkillLevel: _selectedSkillLevel,
                                isOpenForNewPlayers: _isOpenForNewPlayers,
                                enabled: !_saving,
                                onSportChanged: (sport) =>
                                    setState(() => _selectedSport = sport),
                                onSkillLevelChanged: (level) => setState(
                                    () => _selectedSkillLevel = level),
                                onOpenChanged: (open) =>
                                    setState(() => _isOpenForNewPlayers = open),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              FilledButton.icon(
                                onPressed: _saving ? null : _submit,
                                icon: _saving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.add_circle_outline),
                                label: const Text('Create team'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
