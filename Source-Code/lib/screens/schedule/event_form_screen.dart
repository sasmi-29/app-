import 'package:material_ui/material_ui.dart';

import '../../models/sport_team.dart';
import '../../models/team_event.dart';
import '../../providers/auth_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/teams_provider.dart';
import '../../theme/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/form_error_banner.dart';
import '../../widgets/surface_card.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({
    super.key,
    required this.eventsProvider,
    required this.teamsProvider,
    required this.authProvider,
    this.existingEvent,
    this.onRequestSignIn,
  });

  final EventsProvider eventsProvider;
  final TeamsProvider teamsProvider;
  final AuthProvider authProvider;
  final TeamEvent? existingEvent;
  final VoidCallback? onRequestSignIn;

  static Future<bool?> openCreate(
    BuildContext context, {
    required EventsProvider eventsProvider,
    required TeamsProvider teamsProvider,
    required AuthProvider authProvider,
    VoidCallback? onRequestSignIn,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EventFormScreen(
          eventsProvider: eventsProvider,
          teamsProvider: teamsProvider,
          authProvider: authProvider,
          onRequestSignIn: onRequestSignIn,
        ),
      ),
    );
  }

  static Future<bool?> openEdit(
    BuildContext context, {
    required TeamEvent event,
    required EventsProvider eventsProvider,
    required TeamsProvider teamsProvider,
    required AuthProvider authProvider,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => EventFormScreen(
          eventsProvider: eventsProvider,
          teamsProvider: teamsProvider,
          authProvider: authProvider,
          existingEvent: event,
        ),
      ),
    );
  }

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _timeRangeController;
  late final TextEditingController _venueController;
  late final TextEditingController _notesController;

  String? _selectedTeamId;
  EventType _selectedType = EventType.practice;
  late DateTime _selectedDate;
  bool _submittedOnce = false;
  bool _saving = false;
  String? _errorMessage;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEvent;
    final organizedTeams = widget.teamsProvider.teamsOrganizedBy(
      widget.authProvider.currentUser?.id,
    );
    _titleController = TextEditingController(text: existing?.title ?? '');
    _timeRangeController = TextEditingController(
      text: existing?.timeRange ?? '08:00 AM – 09:30 AM',
    );
    _venueController = TextEditingController(
      text: existing?.venue ??
          (organizedTeams.isNotEmpty ? organizedTeams.first.location : ''),
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _selectedTeamId = existing?.teamId ??
        (organizedTeams.isNotEmpty ? organizedTeams.first.id : null);
    _selectedType = existing?.type ?? EventType.practice;
    _selectedDate = existing?.date ??
        DateTime.now().add(const Duration(days: 2));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _timeRangeController.dispose();
    _venueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    final user = widget.authProvider.currentUser;
    if (user == null) return;

    setState(() {
      _submittedOnce = true;
      _errorMessage = null;
    });
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await widget.eventsProvider.updateEvent(
          eventId: widget.existingEvent!.id,
          actorUserId: user.id,
          title: _titleController.text,
          type: _selectedType,
          date: _selectedDate,
          timeRange: _timeRangeController.text,
          venue: _venueController.text,
          notes: _notesController.text,
        );
      } else {
        final team = widget.teamsProvider.teamById(_selectedTeamId ?? '');
        if (team == null) {
          setState(() {
            _errorMessage = 'Please select one of your teams.';
            _saving = false;
          });
          return;
        }
        await widget.eventsProvider.createEvent(
          team: team,
          organizer: user,
          title: _titleController.text,
          type: _selectedType,
          date: _selectedDate,
          timeRange: _timeRangeController.text,
          venue: _venueController.text,
          notes: _notesController.text,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Event updated.' : 'Event created.'),
        ),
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
        _errorMessage = 'Could not save event right now. Please try again.';
        _saving = false;
      });
    }
  }

  Future<void> _confirmCancelEvent() async {
    final event = widget.existingEvent;
    final user = widget.authProvider.currentUser;
    if (event == null || user == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this event?'),
        content: Text(
          '"${event.title}" will be marked as Cancelled and attendance responses will be closed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep event'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel event'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await widget.eventsProvider.cancelEvent(
        eventId: event.id,
        actorUserId: user.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event marked as cancelled.')),
      );
      Navigator.of(context).pop(true);
    } on StateError catch (err) {
      if (!mounted) return;
      setState(() => _errorMessage = err.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authProvider.currentUser;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(_isEditing ? 'Edit event' : 'New event')),
        body: EmptyStateView(
          icon: Icons.lock_outline_rounded,
          title: 'Sign in required',
          message: 'Sign in as a team organizer to create or manage events.',
          actionLabel:
              widget.onRequestSignIn == null ? null : 'Go to sign in',
          onAction: widget.onRequestSignIn == null
              ? null
              : () {
                  Navigator.of(context).pop();
                  widget.onRequestSignIn!();
                },
        ),
      );
    }

    if (_isEditing &&
        !widget.eventsProvider.canManageEvent(widget.existingEvent!, user.id)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit event')),
        body: EmptyStateView(
          icon: Icons.shield_outlined,
          title: 'Access restricted',
          message: 'Only the event organizer can edit or cancel this event.',
          actionLabel: 'Go back',
          onAction: () => Navigator.of(context).pop(false),
        ),
      );
    }

    final organizedTeams = widget.teamsProvider.teamsOrganizedBy(user.id);
    if (!_isEditing && organizedTeams.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('New event')),
        body: const EmptyStateView(
          icon: Icons.groups_outlined,
          title: 'Create a team first',
          message:
              'Once you organize a neighbourhood team, you can schedule practices, games, and events here.',
        ),
      );
    }

    final dateLabel =
        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit event' : 'Create team event'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: Responsive.pagePadding(context),
          child: ResponsiveContainer(
            maxWidth: 640,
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
                      _isEditing
                          ? 'Update event details'
                          : 'Schedule a team event',
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Keep teammates informed with clear dates, times, and venues.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (_errorMessage != null) ...[
                      FormErrorBanner(
                        message: _errorMessage!,
                        onDismiss: () => setState(() => _errorMessage = null),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (!_isEditing) ...[
                      DropdownButtonFormField<String>(
                        initialValue: _selectedTeamId,
                        decoration: const InputDecoration(
                          labelText: 'Team *',
                          prefixIcon: Icon(Icons.groups_outlined),
                        ),
                        items: organizedTeams
                            .map(
                              (SportTeam team) => DropdownMenuItem<String>(
                                value: team.id,
                                child: Text(team.name),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          setState(() => _selectedTeamId = id);
                          final team = widget.teamsProvider.teamById(id ?? '');
                          if (team != null &&
                              _venueController.text.trim().isEmpty) {
                            _venueController.text = team.location;
                          }
                        },
                        validator: (val) =>
                            val == null ? 'Please select a team.' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    TextFormField(
                      controller: _titleController,
                      enabled: !_saving,
                      decoration: const InputDecoration(
                        labelText: 'Event title *',
                        hintText: 'e.g. Wednesday Evening Practice',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (val) {
                        final trimmed = val?.trim() ?? '';
                        if (trimmed.isEmpty) return 'Please enter a title.';
                        if (trimmed.length < 3) {
                          return 'Title must be at least 3 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<EventType>(
                      initialValue: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Event type',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: EventType.values
                          .map(
                            (type) => DropdownMenuItem<EventType>(
                              value: type,
                              child: Row(
                                children: [
                                  Icon(type.icon, size: 18),
                                  const SizedBox(width: 8),
                                  Text(type.label),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (type) {
                        if (type != null) setState(() => _selectedType = type);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: _saving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text('Date: $dateLabel (tap to change)'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _timeRangeController,
                      enabled: !_saving,
                      decoration: const InputDecoration(
                        labelText: 'Time *',
                        hintText: 'e.g. 08:00 AM – 09:30 AM',
                        prefixIcon: Icon(Icons.schedule_rounded),
                      ),
                      validator: (val) => (val?.trim().isEmpty ?? true)
                          ? 'Please enter the event time.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _venueController,
                      enabled: !_saving,
                      decoration: const InputDecoration(
                        labelText: 'Venue *',
                        hintText: 'e.g. Oakridge Community Pitch',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (val) => (val?.trim().isEmpty ?? true)
                          ? 'Please enter the venue.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _notesController,
                      enabled: !_saving,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        hintText: 'What to bring, arrival instructions, etc.',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(_isEditing ? 'Save event' : 'Create event'),
                    ),
                    if (_isEditing && !widget.existingEvent!.isCancelled) ...[
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(
                            color: colors.error.withValues(alpha: 0.45),
                          ),
                        ),
                        onPressed: _saving ? null : _confirmCancelEvent,
                        icon: const Icon(Icons.event_busy_outlined),
                        label: const Text('Cancel event'),
                      ),
                    ],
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
