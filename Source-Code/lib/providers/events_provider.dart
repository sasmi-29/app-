import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/sport_team.dart';
import '../models/team_event.dart';
import '../models/user_account.dart';
import '../services/event_seed_data.dart';

class EventsProvider extends ChangeNotifier {
  EventsProvider({
    List<TeamEvent>? seedEvents,
    Map<String, Map<String, AttendanceStatus>>? seedAttendance,
  })  : _events = List<TeamEvent>.from(
          seedEvents ?? EventSeedData.buildInitialEvents(),
        ),
        _attendance = {
          for (final entry in (seedAttendance ??
                  EventSeedData.buildInitialAttendance())
              .entries)
            entry.key: Map<String, AttendanceStatus>.from(entry.value),
        };

  final List<TeamEvent> _events;
  final Map<String, Map<String, AttendanceStatus>> _attendance;

  EventType? _selectedType;
  bool _showCancelled = true;
  bool _isLoading = false;
  String? _loadError;

  EventType? get selectedType => _selectedType;
  bool get showCancelled => _showCancelled;
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;

  List<TeamEvent> get allEvents {
    final sorted = List<TeamEvent>.from(_events)
      ..sort((a, b) => a.date.compareTo(b.date));
    return sorted;
  }

  List<TeamEvent> get filteredEvents {
    return allEvents.where((event) {
      if (_selectedType != null && event.type != _selectedType) {
        return false;
      }
      if (!_showCancelled && event.isCancelled) {
        return false;
      }
      return true;
    }).toList();
  }

  TeamEvent? eventById(String eventId) {
    for (final event in _events) {
      if (event.id == eventId) return event;
    }
    return null;
  }

  bool canManageEvent(TeamEvent event, String? userId) =>
      event.isOrganizedBy(userId);

  AttendanceStatus? userResponse(String eventId, String? userId) {
    if (userId == null || userId.isEmpty) return null;
    return _attendance[eventId]?[userId];
  }

  AttendanceSummary attendanceSummary(String eventId) {
    final map = _attendance[eventId];
    if (map == null || map.isEmpty) {
      return const AttendanceSummary(going: 0, maybe: 0, cantAttend: 0);
    }
    var going = 0;
    var maybe = 0;
    var cantAttend = 0;
    for (final status in map.values) {
      switch (status) {
        case AttendanceStatus.going:
          going++;
        case AttendanceStatus.maybe:
          maybe++;
        case AttendanceStatus.cantAttend:
          cantAttend++;
      }
    }
    return AttendanceSummary(
      going: going,
      maybe: maybe,
      cantAttend: cantAttend,
    );
  }

  void setSelectedType(EventType? type) {
    final next = _selectedType == type ? null : type;
    if (_selectedType == next) return;
    _selectedType = next;
    notifyListeners();
  }

  void setShowCancelled(bool value) {
    if (_showCancelled == value) return;
    _showCancelled = value;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawEvents = prefs.getString(AppConstants.eventsStorageKey);
      if (rawEvents != null && rawEvents.isNotEmpty) {
        final decoded = jsonDecode(rawEvents) as List<dynamic>;
        _events
          ..clear()
          ..addAll(
            decoded.map(
              (item) => TeamEvent.fromJson(item as Map<String, dynamic>),
            ),
          );
      }

      final rawAttendance = prefs.getString(AppConstants.attendanceStorageKey);
      if (rawAttendance != null && rawAttendance.isNotEmpty) {
        final decoded = jsonDecode(rawAttendance) as Map<String, dynamic>;
        _attendance.clear();
        decoded.forEach((eventId, responses) {
          final inner = <String, AttendanceStatus>{};
          (responses as Map<String, dynamic>).forEach((userId, statusName) {
            inner[userId] = AttendanceStatus.values.firstWhere(
              (s) => s.name == statusName,
              orElse: () => AttendanceStatus.going,
            );
          });
          _attendance[eventId] = inner;
        });
      }

    } catch (_) {
      _loadError =
          'Could not load saved schedule updates. Showing default events instead.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persistEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.eventsStorageKey,
        jsonEncode(_events.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> _persistAttendance() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final serializable = _attendance.map(
        (eventId, responses) => MapEntry(
          eventId,
          responses.map((userId, status) => MapEntry(userId, status.name)),
        ),
      );
      await prefs.setString(
        AppConstants.attendanceStorageKey,
        jsonEncode(serializable),
      );
    } catch (_) {}
  }

  Future<TeamEvent> createEvent({
    required SportTeam team,
    required UserAccount organizer,
    required String title,
    required EventType type,
    required DateTime date,
    required String timeRange,
    required String venue,
    String notes = '',
  }) async {
    if (!team.isOrganizedBy(organizer.id)) {
      throw StateError(
        'Only the authorized team organizer can create events for this team.',
      );
    }

    final event = TeamEvent(
      id: 'ev_${DateTime.now().microsecondsSinceEpoch}',
      teamId: team.id,
      teamName: team.name,
      title: title.trim(),
      type: type,
      date: DateTime(date.year, date.month, date.day),
      timeRange: timeRange.trim(),
      venue: venue.trim(),
      neighbourhood: team.neighbourhood,
      organizerName: organizer.fullName,
      organizerId: organizer.id,
      notes: notes.trim(),
    );

    _events.add(event);
    _attendance[event.id] = {organizer.id: AttendanceStatus.going};
    notifyListeners();
    await _persistEvents();
    await _persistAttendance();
    return event;
  }

  Future<TeamEvent> updateEvent({
    required String eventId,
    required String actorUserId,
    required String title,
    required EventType type,
    required DateTime date,
    required String timeRange,
    required String venue,
    String notes = '',
  }) async {
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) throw StateError('Event not found.');
    final existing = _events[idx];
    if (!existing.isOrganizedBy(actorUserId)) {
      throw StateError('Only the event organizer can edit this event.');
    }

    final updated = existing.copyWith(
      title: title.trim(),
      type: type,
      date: DateTime(date.year, date.month, date.day),
      timeRange: timeRange.trim(),
      venue: venue.trim(),
      notes: notes.trim(),
    );
    _events[idx] = updated;
    notifyListeners();
    await _persistEvents();
    return updated;
  }

  Future<void> cancelEvent({
    required String eventId,
    required String actorUserId,
  }) async {
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx == -1) throw StateError('Event not found.');
    final existing = _events[idx];
    if (!existing.isOrganizedBy(actorUserId)) {
      throw StateError('Only the event organizer can cancel this event.');
    }

    _events[idx] = existing.copyWith(status: EventStatus.cancelled);
    notifyListeners();
    await _persistEvents();
  }

  Future<void> respondToEvent({
    required String eventId,
    required String userId,
    required AttendanceStatus status,
  }) async {
    final event = eventById(eventId);
    if (event == null) throw StateError('Event not found.');
    if (event.isCancelled) {
      throw StateError('Cannot update attendance for a cancelled event.');
    }

    final responses =
        _attendance.putIfAbsent(eventId, () => <String, AttendanceStatus>{});
    responses[userId] = status;
    notifyListeners();
    await _persistAttendance();
  }
}
