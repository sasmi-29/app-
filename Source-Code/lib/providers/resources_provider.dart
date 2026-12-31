import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/team_resource.dart';

class ResourcesProvider extends ChangeNotifier {
  ResourcesProvider({List<TeamResource>? seedResources})
      : _resources = List<TeamResource>.from(
          seedResources ?? _defaultSeedResources(),
        );

  final List<TeamResource> _resources;

  static List<TeamResource> _defaultSeedResources() {
    final now = DateTime.now();
    return [
      TeamResource(
        id: 'res_cones',
        teamId: 'tm_oakridge_kickers',
        itemName: 'Marker cones (set of 24)',
        details: 'High-visibility orange & yellow training cones in mesh bag.',
        availability: ResourceAvailability.available,
        sharedBy: 'David Okafor',
        notes: 'Stored in the Oakridge equipment locker.',
        updatedAt: now,
      ),
      TeamResource(
        id: 'res_bibs',
        teamId: 'tm_oakridge_kickers',
        itemName: 'Reversible team bibs (14)',
        details: 'Blue/green washable training pinnies for 7-a-side scrimmages.',
        availability: ResourceAvailability.inUse,
        sharedBy: 'David Okafor',
        notes: 'Being washed — ready for Saturday morning.',
        updatedAt: now,
      ),
      TeamResource(
        id: 'res_shuttles',
        teamId: 'tm_civic_shuttles',
        itemName: 'Nylon shuttlecocks (2 tubes)',
        details: 'Medium speed white shuttles ideal for indoor hall play.',
        availability: ResourceAvailability.available,
        sharedBy: 'Priya Nair',
        updatedAt: now,
      ),
      TeamResource(
        id: 'res_first_aid',
        teamId: 'tm_maple_runners',
        itemName: 'Compact trail first-aid kit',
        details: 'Bandages, antiseptic wipes, and cold pack for evening runs.',
        availability: ResourceAvailability.available,
        sharedBy: 'Hannah Brooks',
        notes: 'Carried by the tail runner each session.',
        updatedAt: now,
      ),
    ];
  }

  List<TeamResource> resourcesForTeam(String teamId) {
    return _resources.where((r) => r.teamId == teamId).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> loadAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.resourcesStorageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _resources
          ..clear()
          ..addAll(
            decoded.map(
              (item) => TeamResource.fromJson(item as Map<String, dynamic>),
            ),
          );
        notifyListeners();
      }
    } catch (_) {
      // Keep default seed items when preferences cannot be loaded.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.resourcesStorageKey,
        jsonEncode(_resources.map((r) => r.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<TeamResource> addResource({
    required String teamId,
    required String itemName,
    required String details,
    required ResourceAvailability availability,
    required String sharedBy,
    String notes = '',
  }) async {
    final resource = TeamResource(
      id: 'res_${DateTime.now().microsecondsSinceEpoch}',
      teamId: teamId,
      itemName: itemName.trim(),
      details: details.trim(),
      availability: availability,
      sharedBy: sharedBy.trim(),
      notes: notes.trim(),
      updatedAt: DateTime.now(),
    );
    _resources.insert(0, resource);
    notifyListeners();
    await _persist();
    return resource;
  }

  Future<void> updateAvailability(
    String resourceId,
    ResourceAvailability availability,
  ) async {
    final idx = _resources.indexWhere((r) => r.id == resourceId);
    if (idx == -1) return;
    _resources[idx] = _resources[idx].copyWith(
      availability: availability,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  Future<void> removeResource(String resourceId) async {
    _resources.removeWhere((r) => r.id == resourceId);
    notifyListeners();
    await _persist();
  }
}
