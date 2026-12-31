import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/membership_request.dart';
import '../models/sport_team.dart';
import '../models/user_account.dart';
import '../services/team_seed_data.dart';

class TeamsProvider extends ChangeNotifier {
  TeamsProvider({List<SportTeam>? seedTeams})
      : _baseTeams = seedTeams ?? TeamSeedData.teams,
        _allTeams = List<SportTeam>.from(seedTeams ?? TeamSeedData.teams);

  final List<SportTeam> _baseTeams;
  final List<SportTeam> _allTeams;
  final List<SportTeam> _customTeams = <SportTeam>[];
  final Map<String, SportTeam> _teamOverrides = <String, SportTeam>{};
  final Set<String> _joinedTeamIds = <String>{};
  final Set<String> _savedTeamIds = <String>{};
  final List<MembershipRequest> _requests = <MembershipRequest>[];

  String _searchQuery = '';
  SportCategory? _selectedSport;
  SkillLevel? _selectedSkillLevel;
  String? _selectedLocation;
  bool _onlyOpenTeams = false;
  bool _isLoading = false;
  String? _loadError;

  List<SportTeam> get allTeams => List.unmodifiable(_allTeams);
  List<MembershipRequest> get allRequests => List.unmodifiable(_requests);
  String get searchQuery => _searchQuery;
  SportCategory? get selectedSport => _selectedSport;
  SkillLevel? get selectedSkillLevel => _selectedSkillLevel;
  String? get selectedLocation => _selectedLocation;
  bool get onlyOpenTeams => _onlyOpenTeams;
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;

  int get activeFilterCount {
    var count = 0;
    if (_searchQuery.trim().isNotEmpty) count++;
    if (_selectedSport != null) count++;
    if (_selectedSkillLevel != null) count++;
    if (_selectedLocation != null) count++;
    if (_onlyOpenTeams) count++;
    return count;
  }

  bool get hasActiveFilters => activeFilterCount > 0;

  SportTeam? teamById(String teamId) {
    for (final team in _allTeams) {
      if (team.id == teamId) return team;
    }
    return null;
  }

  List<String> get availableLocations {
    final locations = _allTeams.map((t) => t.neighbourhood).toSet().toList()
      ..sort();
    return locations;
  }

  List<SportTeam> get filteredTeams {
    final query = _searchQuery.trim().toLowerCase();
    return _allTeams.where((team) {
      if (_selectedSport != null && team.sport != _selectedSport) {
        return false;
      }
      if (_selectedSkillLevel != null &&
          team.skillLevel != _selectedSkillLevel) {
        return false;
      }
      if (_selectedLocation != null &&
          team.neighbourhood != _selectedLocation) {
        return false;
      }
      if (_onlyOpenTeams && !team.isOpenForNewPlayers) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack =
            '${team.name} ${team.sport.label} ${team.location} ${team.neighbourhood} ${team.skillLevel.label} ${team.captainName} ${team.description}'
                .toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  List<SportTeam> get joinedTeams =>
      _allTeams.where((team) => _joinedTeamIds.contains(team.id)).toList();

  List<SportTeam> get savedTeams =>
      _allTeams.where((team) => _savedTeamIds.contains(team.id)).toList();

  List<SportTeam> teamsOrganizedBy(String? userId) {
    if (userId == null || userId.isEmpty) return const [];
    return _allTeams.where((team) => team.isOrganizedBy(userId)).toList();
  }

  int get joinedCount => _joinedTeamIds.length;

  int get savedCount => _savedTeamIds.length;

  bool isJoined(String teamId) => _joinedTeamIds.contains(teamId);

  bool isSaved(String teamId) => _savedTeamIds.contains(teamId);

  bool canEditTeam(SportTeam team, String? userId) =>
      team.isOrganizedBy(userId);

  MembershipRequest? userRequestForTeam(String teamId, String? userId) {
    if (userId == null || userId.isEmpty) return null;
    for (final req in _requests) {
      if (req.teamId == teamId && req.userId == userId) {
        return req;
      }
    }
    return null;
  }

  List<MembershipRequest> requestsForTeam(String teamId) {
    return _requests.where((r) => r.teamId == teamId).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<MembershipRequest> pendingRequestsForTeam(String teamId) {
    return requestsForTeam(teamId).where((r) => r.isPending).toList();
  }

  List<MembershipRequest> pendingRequestsForOrganizer(String? userId) {
    if (userId == null || userId.isEmpty) return const [];
    final managedIds =
        teamsOrganizedBy(userId).map((team) => team.id).toSet();
    return _requests
        .where((r) => managedIds.contains(r.teamId) && r.isPending)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<MembershipRequest> requestsByUser(String? userId) {
    if (userId == null || userId.isEmpty) return const [];
    return _requests.where((r) => r.userId == userId).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  void _rebuildAllTeams() {
    _allTeams
      ..clear()
      ..addAll(_customTeams.map((t) => _teamOverrides[t.id] ?? t))
      ..addAll(_baseTeams.map((t) => _teamOverrides[t.id] ?? t));
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedJoined = prefs.getStringList(AppConstants.joinedTeamsKey) ?? [];
      _joinedTeamIds
        ..clear()
        ..addAll(savedJoined);

      final savedBookmarks =
          prefs.getStringList(AppConstants.savedTeamsKey) ?? [];
      _savedTeamIds
        ..clear()
        ..addAll(savedBookmarks);

      final customRaw = prefs.getString(AppConstants.customTeamsKey);
      _customTeams.clear();
      if (customRaw != null && customRaw.isNotEmpty) {
        final decoded = jsonDecode(customRaw) as List<dynamic>;
        _customTeams.addAll(
          decoded
              .map((item) => SportTeam.fromJson(item as Map<String, dynamic>)),
        );
      }

      final overridesRaw = prefs.getString(AppConstants.teamOverridesKey);
      _teamOverrides.clear();
      if (overridesRaw != null && overridesRaw.isNotEmpty) {
        final decoded = jsonDecode(overridesRaw) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          _teamOverrides[key] =
              SportTeam.fromJson(value as Map<String, dynamic>);
        });
      }

      final requestsRaw = prefs.getString(AppConstants.membershipRequestsKey);
      _requests.clear();
      if (requestsRaw != null && requestsRaw.isNotEmpty) {
        final decoded = jsonDecode(requestsRaw) as List<dynamic>;
        _requests.addAll(
          decoded.map(
            (item) => MembershipRequest.fromJson(item as Map<String, dynamic>),
          ),
        );
      }

      _rebuildAllTeams();
    } catch (_) {
      _loadError =
          'Could not restore saved teams from this device. Showing default teams instead.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadJoinedTeams() => loadAll();

  Future<void> _persistJoined() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        AppConstants.joinedTeamsKey,
        _joinedTeamIds.toList(),
      );
    } catch (_) {}
  }

  Future<void> _persistSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        AppConstants.savedTeamsKey,
        _savedTeamIds.toList(),
      );
    } catch (_) {}
  }

  Future<void> toggleSaveTeam(String teamId) async {
    if (_savedTeamIds.contains(teamId)) {
      _savedTeamIds.remove(teamId);
    } else {
      _savedTeamIds.add(teamId);
    }
    notifyListeners();
    await _persistSaved();
  }

  Future<void> _persistTeams() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.customTeamsKey,
        jsonEncode(_customTeams.map((t) => t.toJson()).toList()),
      );
      await prefs.setString(
        AppConstants.teamOverridesKey,
        jsonEncode(
          _teamOverrides.map((k, v) => MapEntry(k, v.toJson())),
        ),
      );
    } catch (_) {}
  }

  Future<void> _persistRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.membershipRequestsKey,
        jsonEncode(_requests.map((r) => r.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> toggleJoin(String teamId) async {
    if (_joinedTeamIds.contains(teamId)) {
      _joinedTeamIds.remove(teamId);
    } else {
      _joinedTeamIds.add(teamId);
    }
    notifyListeners();
    await _persistJoined();
  }

  Future<SportTeam> createTeam({
    required UserAccount organizer,
    required String name,
    required SportCategory sport,
    required String neighbourhood,
    required String location,
    required SkillLevel skillLevel,
    required String schedule,
    required int maxMembers,
    required String description,
    bool isOpenForNewPlayers = true,
  }) async {
    final team = SportTeam(
      id: 'tm_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      sport: sport,
      location: location.trim(),
      neighbourhood: neighbourhood.trim(),
      skillLevel: skillLevel,
      schedule: schedule.trim(),
      captainName: organizer.fullName,
      memberCount: 1,
      maxMembers: maxMembers,
      description: description.trim(),
      organizerId: organizer.id,
      organizerEmail: organizer.email,
      isOpenForNewPlayers: isOpenForNewPlayers,
    );

    _customTeams.insert(0, team);
    _joinedTeamIds.add(team.id);
    _rebuildAllTeams();
    notifyListeners();
    await _persistTeams();
    await _persistJoined();
    return team;
  }

  Future<SportTeam> updateTeam({
    required String teamId,
    required String actorUserId,
    required String name,
    required SportCategory sport,
    required String neighbourhood,
    required String location,
    required SkillLevel skillLevel,
    required String schedule,
    required int maxMembers,
    required String description,
    required bool isOpenForNewPlayers,
  }) async {
    final existing = teamById(teamId);
    if (existing == null) {
      throw StateError('Team not found.');
    }
    if (!existing.isOrganizedBy(actorUserId)) {
      throw StateError(
        'Only the authorized team organizer can update this team.',
      );
    }

    final updated = existing.copyWith(
      name: name.trim(),
      sport: sport,
      neighbourhood: neighbourhood.trim(),
      location: location.trim(),
      skillLevel: skillLevel,
      schedule: schedule.trim(),
      maxMembers: maxMembers,
      description: description.trim(),
      isOpenForNewPlayers: isOpenForNewPlayers,
    );

    final customIdx = _customTeams.indexWhere((t) => t.id == teamId);
    if (customIdx != -1) {
      _customTeams[customIdx] = updated;
    }
    _teamOverrides[teamId] = updated;
    _rebuildAllTeams();
    notifyListeners();
    await _persistTeams();
    return updated;
  }

  Future<MembershipRequest> requestMembership({
    required String teamId,
    required UserAccount user,
    String message = '',
  }) async {
    final team = teamById(teamId);
    if (team == null) {
      throw StateError('Team not found.');
    }
    if (team.isOrganizedBy(user.id)) {
      throw StateError('You are already the organizer of this team.');
    }

    final now = DateTime.now();
    final existingIdx = _requests.indexWhere(
      (r) => r.teamId == teamId && r.userId == user.id,
    );

    late final MembershipRequest request;
    if (existingIdx != -1) {
      request = _requests[existingIdx].copyWith(
        message: message.trim(),
        status: RequestStatus.pending,
        updatedAt: now,
      );
      _requests[existingIdx] = request;
    } else {
      request = MembershipRequest(
        id: 'req_${now.microsecondsSinceEpoch}',
        teamId: teamId,
        userId: user.id,
        userName: user.fullName,
        userEmail: user.email,
        message: message.trim(),
        status: RequestStatus.pending,
        createdAt: now,
        updatedAt: now,
      );
      _requests.insert(0, request);
    }

    notifyListeners();
    await _persistRequests();
    return request;
  }

  Future<void> cancelRequest({
    required String requestId,
    required String actorUserId,
  }) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    if (_requests[idx].userId != actorUserId) {
      throw StateError('You can only cancel your own membership request.');
    }
    _requests.removeAt(idx);
    notifyListeners();
    await _persistRequests();
  }

  Future<void> approveRequest({
    required String requestId,
    required String actorUserId,
  }) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) {
      throw StateError('Membership request not found.');
    }
    final req = _requests[idx];
    final team = teamById(req.teamId);
    if (team == null) {
      throw StateError('Team not found.');
    }
    if (!team.isOrganizedBy(actorUserId)) {
      throw StateError(
        'Only the authorized team organizer can approve membership requests.',
      );
    }

    _requests[idx] = req.copyWith(
      status: RequestStatus.approved,
      updatedAt: DateTime.now(),
    );

    final nextCount = (team.memberCount + 1).clamp(0, team.maxMembers);
    final updatedTeam = team.copyWith(memberCount: nextCount);
    final customIdx = _customTeams.indexWhere((t) => t.id == team.id);
    if (customIdx != -1) {
      _customTeams[customIdx] = updatedTeam;
    }
    _teamOverrides[team.id] = updatedTeam;
    _rebuildAllTeams();

    notifyListeners();
    await _persistRequests();
    await _persistTeams();
  }

  Future<void> declineRequest({
    required String requestId,
    required String actorUserId,
  }) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) {
      throw StateError('Membership request not found.');
    }
    final req = _requests[idx];
    final team = teamById(req.teamId);
    if (team == null) {
      throw StateError('Team not found.');
    }
    if (!team.isOrganizedBy(actorUserId)) {
      throw StateError(
        'Only the authorized team organizer can decline membership requests.',
      );
    }

    _requests[idx] = req.copyWith(
      status: RequestStatus.declined,
      updatedAt: DateTime.now(),
    );

    notifyListeners();
    await _persistRequests();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSport(SportCategory? sport) {
    final next = _selectedSport == sport ? null : sport;
    if (_selectedSport == next) return;
    _selectedSport = next;
    notifyListeners();
  }

  void setSkillLevel(SkillLevel? level) {
    final next = _selectedSkillLevel == level ? null : level;
    if (_selectedSkillLevel == next) return;
    _selectedSkillLevel = next;
    notifyListeners();
  }

  void setLocation(String? location) {
    if (_selectedLocation == location) return;
    _selectedLocation = location;
    notifyListeners();
  }

  void setOnlyOpenTeams(bool value) {
    if (_onlyOpenTeams == value) return;
    _onlyOpenTeams = value;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _searchQuery = '';
    _selectedSport = null;
    _selectedSkillLevel = null;
    _selectedLocation = null;
    _onlyOpenTeams = false;
    notifyListeners();
  }
}
