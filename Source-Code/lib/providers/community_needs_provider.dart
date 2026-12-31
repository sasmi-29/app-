import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/community_need.dart';
import '../models/user_account.dart';

class CommunityNeedsProvider extends ChangeNotifier {
  CommunityNeedsProvider({List<CommunityNeed>? seedNeeds})
      : _needs = List<CommunityNeed>.from(
          seedNeeds ?? _defaultSeedNeeds(),
        );

  final List<CommunityNeed> _needs;
  final Set<String> _followedNeedIds = <String>{};
  NeedCategory? _selectedCategory;
  bool _isLoading = false;
  String? _loadError;

  NeedCategory? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;

  List<CommunityNeed> get allNeeds => List.unmodifiable(_needs);

  List<CommunityNeed> get followedNeeds =>
      _needs.where((n) => _followedNeedIds.contains(n.id)).toList();

  bool isFollowing(String needId) => _followedNeedIds.contains(needId);

  CommunityNeed? needById(String needId) {
    for (final need in _needs) {
      if (need.id == needId) return need;
    }
    return null;
  }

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
        whatIsNeeded: '20 marker cones & 10 washable training bibs',
        description:
            'Saturday youth kickabout needs 20 extra marker cones and washable pinnies so every child can join drills.',
        postedBy: 'David Okafor',
        status: NeedStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 2)),
        helpers: [
          CommunityHelpOffer(
            id: 'hlp_seed_1',
            userId: 'seed_helper_1',
            userName: 'Priya Nair',
            message: 'Dropping off 12 orange cones on Friday evening.',
            offeredAt: now.subtract(const Duration(hours: 18)),
          ),
        ],
        updates: [
          NeedProgressUpdate(
            id: 'upd_seed_1',
            authorName: 'David Okafor',
            message: '12 cones pledged — still looking for washable bibs.',
            status: NeedStatus.inProgress,
            createdAt: now.subtract(const Duration(hours: 10)),
          ),
        ],
      ),
      CommunityNeed(
        id: 'need_timekeeper',
        title: 'Volunteer timekeeper for 5K walk',
        category: NeedCategory.volunteers,
        area: 'Maple Bend Trailhead',
        whatIsNeeded: '1 friendly volunteer for 90 minutes (Tue 6:30 PM)',
        description:
            'Friendly neighbour needed on Tuesday evening to welcome walkers and jot down finish times.',
        postedBy: 'Hannah Brooks',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      CommunityNeed(
        id: 'need_indoor_court',
        title: 'Rainy-day indoor hall for youth basketball',
        category: NeedCategory.venues,
        area: 'Parkview',
        whatIsNeeded: 'Indoor court or school gym, Mondays 6–7:30 PM',
        description:
            'Looking for an affordable community gym or school hall available Monday evenings during rainy weeks.',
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
    _isLoading = true;
    _loadError = null;
    notifyListeners();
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
      }

      final followed = prefs.getStringList(AppConstants.followedNeedsKey) ?? [];
      _followedNeedIds
        ..clear()
        ..addAll(followed);
    } catch (_) {
      _loadError =
          'Could not restore saved community needs. Showing default posts instead.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persistNeeds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.communityNeedsStorageKey,
        jsonEncode(_needs.map((n) => n.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> _persistFollowed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        AppConstants.followedNeedsKey,
        _followedNeedIds.toList(),
      );
    } catch (_) {}
  }

  Future<void> toggleFollowNeed(String needId) async {
    if (_followedNeedIds.contains(needId)) {
      _followedNeedIds.remove(needId);
    } else {
      _followedNeedIds.add(needId);
    }
    notifyListeners();
    await _persistFollowed();
  }

  Future<CommunityNeed> postNeed({
    required String title,
    required NeedCategory category,
    required String area,
    required String description,
    required String postedBy,
    String? ownerId,
    String whatIsNeeded = '',
  }) async {
    final need = CommunityNeed(
      id: 'need_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      category: category,
      area: area.trim(),
      whatIsNeeded: whatIsNeeded.trim(),
      description: description.trim(),
      postedBy: postedBy.trim(),
      ownerId: ownerId,
      createdAt: DateTime.now(),
    );
    _needs.insert(0, need);
    notifyListeners();
    await _persistNeeds();
    return need;
  }

  Future<CommunityHelpOffer> offerHelp({
    required String needId,
    required UserAccount user,
    required String message,
  }) async {
    final idx = _needs.indexWhere((n) => n.id == needId);
    if (idx == -1) throw StateError('Community need not found.');

    final existing = _needs[idx];
    final offer = CommunityHelpOffer(
      id: 'hlp_${DateTime.now().microsecondsSinceEpoch}',
      userId: user.id,
      userName: user.fullName,
      message: message.trim(),
      offeredAt: DateTime.now(),
    );

    final updatedHelpers = [
      offer,
      ...existing.helpers.where((h) => h.userId != user.id),
    ];

    final nextStatus =
        existing.status == NeedStatus.open ? NeedStatus.inProgress : existing.status;

    _needs[idx] = existing.copyWith(
      helpers: updatedHelpers,
      status: nextStatus,
    );
    notifyListeners();
    await _persistNeeds();
    return offer;
  }

  Future<void> withdrawHelp({
    required String needId,
    required String userId,
  }) async {
    final idx = _needs.indexWhere((n) => n.id == needId);
    if (idx == -1) return;
    final existing = _needs[idx];
    _needs[idx] = existing.copyWith(
      helpers: existing.helpers.where((h) => h.userId != userId).toList(),
    );
    notifyListeners();
    await _persistNeeds();
  }

  Future<void> updateStatus({
    required String needId,
    required String actorUserId,
    required NeedStatus status,
  }) async {
    final idx = _needs.indexWhere((n) => n.id == needId);
    if (idx == -1) throw StateError('Community need not found.');
    final existing = _needs[idx];
    if (!existing.isOwnedBy(actorUserId)) {
      throw StateError('Only the need owner can change this need\'s status.');
    }
    _needs[idx] = existing.copyWith(status: status);
    notifyListeners();
    await _persistNeeds();
  }

  Future<NeedProgressUpdate> postProgressUpdate({
    required String needId,
    required UserAccount owner,
    required String message,
    required NeedStatus status,
  }) async {
    final idx = _needs.indexWhere((n) => n.id == needId);
    if (idx == -1) throw StateError('Community need not found.');
    final existing = _needs[idx];
    if (!existing.isOwnedBy(owner.id)) {
      throw StateError('Only the need owner can post progress updates.');
    }

    final update = NeedProgressUpdate(
      id: 'upd_${DateTime.now().microsecondsSinceEpoch}',
      authorName: owner.fullName,
      message: message.trim(),
      status: status,
      createdAt: DateTime.now(),
    );

    _needs[idx] = existing.copyWith(
      status: status,
      updates: [update, ...existing.updates],
    );
    notifyListeners();
    await _persistNeeds();
    return update;
  }

  Future<void> toggleResolved(String needId) async {
    final idx = _needs.indexWhere((n) => n.id == needId);
    if (idx == -1) return;
    final existing = _needs[idx];
    final next =
        existing.isResolved ? NeedStatus.open : NeedStatus.resolved;
    _needs[idx] = existing.copyWith(status: next);
    notifyListeners();
    await _persistNeeds();
  }
}
