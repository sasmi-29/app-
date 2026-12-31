import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/community_need.dart';

class CommunityNeedsProvider extends ChangeNotifier {
  CommunityNeedsProvider({List<CommunityNeed>? seedNeeds})
      : _needs = List<CommunityNeed>.from(
          seedNeeds ?? _defaultSeedNeeds(),
        );

  final List<CommunityNeed> _needs;
  NeedCategory? _selectedCategory;

  NeedCategory? get selectedCategory => _selectedCategory;

  List<CommunityNeed> get allNeeds => List.unmodifiable(_needs);

  List<CommunityNeed> get filteredNeeds {
    return _needs.where((need) {
      if (_selectedCategory != null && need.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();
  }

  static List<CommunityNeed> _defaultSeedNeeds() {
    final now = DateTime.now();
    return [
      CommunityNeed(
        id: 'need_cones',
        title: 'Spare youth football cones & bibs',
        category: NeedCategory.equipment,
        area: 'Greenfield Park',
        description:
            'Saturday youth kickabout needs 20 extra marker cones and washable pinnies.',
        postedBy: 'David Okafor',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      CommunityNeed(
        id: 'need_timekeeper',
        title: 'Volunteer timekeeper for 5K walk',
        category: NeedCategory.volunteers,
        area: 'Maple Bend Trailhead',
        description:
            'Friendly neighbour needed for 90 minutes on Tuesday evening to welcome walkers and note times.',
        postedBy: 'Hannah Brooks',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      CommunityNeed(
        id: 'need_indoor_court',
        title: 'Rainy-day indoor hall for youth basketball',
        category: NeedCategory.venues,
        area: 'Parkview',
        description:
            'Looking for an affordable community gym or school hall available Monday evenings 6–7:30 PM.',
        postedBy: 'Nadia Hassan',
        createdAt: now,
      ),
    ];
  }

  void setCategory(NeedCategory? category) {
    final next = _selectedCategory == category ? null : category;
    if (_selectedCategory == next) return;
    _selectedCategory = next;
    notifyListeners();
  }

  Future<void> loadAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.communityNeedsStorageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _needs
          ..clear()
          ..addAll(
            decoded.map(
              (item) => CommunityNeed.fromJson(item as Map<String, dynamic>),
            ),
          );
        notifyListeners();
      }
    } catch (_) {
      // Keep default seed needs when preferences cannot be read.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.communityNeedsStorageKey,
        jsonEncode(_needs.map((n) => n.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<CommunityNeed> postNeed({
    required String title,
    required NeedCategory category,
    required String area,
    required String description,
    required String postedBy,
  }) async {
    final need = CommunityNeed(
      id: 'need_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      category: category,
      area: area.trim(),
      description: description.trim(),
      postedBy: postedBy.trim(),
      createdAt: DateTime.now(),
    );
    _needs.insert(0, need);
    notifyListeners();
    await _persist();
    return need;
  }

  Future<void> toggleResolved(String needId) async {
    final idx = _needs.indexWhere((n) => n.id == needId);
    if (idx == -1) return;
    _needs[idx] = _needs[idx].copyWith(isOpen: !_needs[idx].isOpen);
    notifyListeners();
    await _persist();
  }
}
