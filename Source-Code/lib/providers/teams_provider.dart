import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/sport_team.dart';
import '../services/team_seed_data.dart';

class TeamsProvider extends ChangeNotifier {
  TeamsProvider({List<SportTeam>? seedTeams})
      : _allTeams = seedTeams ?? TeamSeedData.teams;

  final List<SportTeam> _allTeams;
  final Set<String> _joinedTeamIds = <String>{};

  String _searchQuery = '';
  SportCategory? _selectedSport;
  SkillLevel? _selectedSkillLevel;
  String? _selectedLocation;
  bool _onlyOpenTeams = false;

  List<SportTeam> get allTeams => List.unmodifiable(_allTeams);
  String get searchQuery => _searchQuery;
  SportCategory? get selectedSport => _selectedSport;
  SkillLevel? get selectedSkillLevel => _selectedSkillLevel;
  String? get selectedLocation => _selectedLocation;
  bool get onlyOpenTeams => _onlyOpenTeams;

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

  int get joinedCount => _joinedTeamIds.length;

  bool isJoined(String teamId) => _joinedTeamIds.contains(teamId);

  Future<void> loadJoinedTeams() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(AppConstants.joinedTeamsKey) ?? [];
      _joinedTeamIds
        ..clear()
        ..addAll(saved);
      notifyListeners();
    } catch (_) {
      // Keep empty in-memory set if preferences cannot be read.
    }
  }

  Future<void> toggleJoin(String teamId) async {
    if (_joinedTeamIds.contains(teamId)) {
      _joinedTeamIds.remove(teamId);
    } else {
      _joinedTeamIds.add(teamId);
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        AppConstants.joinedTeamsKey,
        _joinedTeamIds.toList(),
      );
    } catch (_) {
      // Ignore persistence errors in restricted environments.
    }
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
