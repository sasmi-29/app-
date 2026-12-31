import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/app_notification.dart';

class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider({
    List<AppNotification>? seedNotifications,
    NotificationPreferences? initialPreferences,
  })  : _items = List<AppNotification>.from(
          seedNotifications ?? _defaultSeedNotifications(),
        ),
        _preferences = initialPreferences ?? const NotificationPreferences();

  final List<AppNotification> _items;
  NotificationPreferences _preferences;
  NotificationCategory? _selectedCategory;
  bool _isLoading = false;
  String? _loadError;

  NotificationPreferences get preferences => _preferences;
  NotificationCategory? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;

  List<AppNotification> get allNotifications => List.unmodifiable(_items);

  List<AppNotification> get filteredNotifications {
    if (_selectedCategory == null) return allNotifications;
    return _items.where((n) => n.category == _selectedCategory).toList();
  }

  int get unreadCount => _items.where((n) => !n.isRead).length;

  static List<AppNotification> _defaultSeedNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'ntf_seed_1',
        title: 'Saturday practice confirmed',
        body:
            'Oakridge Weekend Kickers meet at Oakridge Community Pitch, 8:00 AM.',
        category: NotificationCategory.eventChanges,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'ntf_seed_2',
        title: 'Community progress update',
        body: 'Priya Nair offered 12 cones for Greenfield youth kickabout.',
        category: NotificationCategory.communityUpdates,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      AppNotification(
        id: 'ntf_seed_3',
        title: 'Welcome to Tevora teams',
        body:
            'Save favourite squads or request membership from any team page.',
        category: NotificationCategory.teamRequests,
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];
  }

  void setCategory(NotificationCategory? category) {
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
      final rawItems = prefs.getString(AppConstants.notificationsStorageKey);
      if (rawItems != null && rawItems.isNotEmpty) {
        final decoded = jsonDecode(rawItems) as List<dynamic>;
        _items
          ..clear()
          ..addAll(
            decoded.map(
              (item) => AppNotification.fromJson(item as Map<String, dynamic>),
            ),
          );
      }

      final rawPrefs = prefs.getString(AppConstants.notificationPrefsKey);
      if (rawPrefs != null && rawPrefs.isNotEmpty) {
        _preferences = NotificationPreferences.fromJson(
          jsonDecode(rawPrefs) as Map<String, dynamic>,
        );
      }
    } catch (_) {
      _loadError =
          'Could not load saved notifications. Showing default alerts instead.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persistItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.notificationsStorageKey,
        jsonEncode(_items.map((n) => n.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> _persistPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.notificationPrefsKey,
        jsonEncode(_preferences.toJson()),
      );
    } catch (_) {}
  }

  /// Adds an in-app notification only when the user enables [category].
  Future<AppNotification?> notify({
    required String title,
    required String body,
    required NotificationCategory category,
  }) async {
    if (!_preferences.isEnabled(category)) return null;
    final item = AppNotification(
      id: 'ntf_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      body: body.trim(),
      category: category,
      createdAt: DateTime.now(),
    );
    _items.insert(0, item);
    notifyListeners();
    await _persistItems();
    return item;
  }

  Future<void> markRead(String notificationId) async {
    final idx = _items.indexWhere((n) => n.id == notificationId);
    if (idx == -1 || _items[idx].isRead) return;
    _items[idx] = _items[idx].copyWith(isRead: true);
    notifyListeners();
    await _persistItems();
  }

  Future<void> markAllRead() async {
    if (_items.every((n) => n.isRead)) return;
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    notifyListeners();
    await _persistItems();
  }

  Future<void> clearAll() async {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
    await _persistItems();
  }

  Future<void> updatePreferences(NotificationPreferences next) async {
    _preferences = next;
    notifyListeners();
    await _persistPrefs();
  }
}
