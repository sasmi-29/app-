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

class EditTeamScreen extends StatefulWidget {
  const EditTeamScreen({
    super.key,
    required this.teamId,
    required this.teamsProvider,
    required this.authProvider,
  });

  final String teamId;
  final TeamsProvider teamsProvider;
  final AuthProvider authProvider;

  static Future<bool?> open(
    BuildContext context, {
    required String teamId,
    required TeamsProvider teamsProvider,
    required AuthProvider authProvider,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EditTeamScreen(
          teamId: teamId,
          teamsProvider: teamsProvider,
          authProvider: authProvider,
        ),
      ),
    );
  }

  @override
  State<EditTeamScreen> createState() => _EditTeamScreenState();
}

class _EditTeamScreenState extends State<EditTeamScreen> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController? _nameController;
  TextEditingController? _neighbourhoodController;
  TextEditingController? _venueController;
  TextEditingController? _scheduleController;
  TextEditingController? _maxMembersController;
  TextEditingController? _descriptionController;

  SportCategory? _selectedSport;
  SkillLevel _selectedSkillLevel = SkillLevel.allLevels;
  bool _isOpenForNewPlayers = true;
  bool _submittedOnce = false;
  bool _saving = false;
  bool _initializedForAuthorizedUser = false;
  String? _errorMessage;

  void _initFieldsIfNeeded(SportTeam team) {
    if (_initializedForAuthorizedUser) return;
    _initializedForAuthorizedUser = true;
    _nameController = TextEditingController(text: team.name);
    _neighbourhoodController = TextEditingController(text: team.neighbourhood);
    _venueController = TextEditingController(text: team.location);
    _scheduleController = TextEditingController(text: team.schedule);
    _maxMembersController =
        TextEditingController(text: team.maxMembers.toString());
    _descriptionController = TextEditingController(text: team.description);
    _selectedSport = team.sport;
    _selectedSkillLevel = team.skillLevel;
    _isOpenForNewPlayers = team.isOpenForNewPlayers;
  }

  @override
  void dispose() {
    _nameController?.dispose();
    _neighbourhoodController?.dispose();
    _venueController?.dispose();
    _scheduleController?.dispose();
    _maxMembersController?.dispose();
    _descriptionController?.dispose();
    super.dispose();
  }

  Future<void> _save(SportTeam team) async {
    final actor = widget.authProvider.currentUser;
    if (actor == null || !widget.teamsProvider.canEditTeam(team, actor.id)) {
      setState(() {
        _errorMessage =
            'Only the authorized team organizer can update this team.';
      });
      return;
    }

    setState(() {
      _submittedOnce = true;
      _errorMessage = null;
    });
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await widget.teamsProvider.updateTeam(
        teamId: team.id,
        actorUserId: actor.id,
        name: _nameController!.text,
        sport: _selectedSport!,
        neighbourhood: _neighbourhoodController!.text,
        location: _venueController!.text,
        skillLevel: _selectedSkillLevel,
        schedule: _scheduleController!.text,
        maxMembers: int.parse(_maxMembersController!.text.trim()),
        description: _descriptionController!.text,
        isOpenForNewPlayers: _isOpenForNewPlayers,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Team details updated.')),
      );
      Navigator.of(context).pop(true);
    } on StateError catch (err) {
      if (!mounted) return;
      setState(() {
        _errorMessage = err.message;
        _saving = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not save changes right now. Please try again.';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([widget.teamsProvider, widget.authProvider]),
      builder: (context, _) {
        final team = widget.teamsProvider.teamById(widget.teamId);
        final actor = widget.authProvider.currentUser;

        if (team == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit team')),
            body: const EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'Team not found',
              message: 'This team could not be loaded.',
            ),
          );
        }

        final isAuthorized = widget.teamsProvider.canEditTeam(team, actor?.id);
        if (!isAuthorized) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit team')),
            body: EmptyStateView(
              icon: Icons.shield_outlined,
              title: 'Access restricted',
              message:
                  'Only the authorized organizer (${team.captainName}) can view and edit this team\'s management details.',
              actionLabel: 'Go back',
              onAction: () => Navigator.of(context).pop(false),
            ),
          );
        }

        _initFieldsIfNeeded(team);

        return Scaffold(
          appBar: AppBar(title: const Text('Edit team details')),
          body: SafeArea(
            child: SingleChildScrollView(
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
                        Text('Update ${team.name}',
                            style: textTheme.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          'Authorized organizer access verified for ${actor!.fullName}.',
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
                          nameController: _nameController!,
                          neighbourhoodController: _neighbourhoodController!,
                          venueController: _venueController!,
                          scheduleController: _scheduleController!,
                          maxMembersController: _maxMembersController!,
                          descriptionController: _descriptionController!,
                          selectedSport: _selectedSport,
                          selectedSkillLevel: _selectedSkillLevel,
                          isOpenForNewPlayers: _isOpenForNewPlayers,
                          minMembersAllowed:
                              team.memberCount < 2 ? 2 : team.memberCount,
                          enabled: !_saving,
                          onSportChanged: (sport) =>
                              setState(() => _selectedSport = sport),
                          onSkillLevelChanged: (level) =>
                              setState(() => _selectedSkillLevel = level),
                          onOpenChanged: (open) =>
                              setState(() => _isOpenForNewPlayers = open),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton.icon(
                          onPressed: _saving ? null : () => _save(team),
                          icon: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_outlined),
                          label: const Text('Save changes'),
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
