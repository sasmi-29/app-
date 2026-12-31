import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app_constants.dart';
import 'models/app_notification.dart';
import 'providers/auth_provider.dart';
import 'providers/community_needs_provider.dart';
import 'providers/events_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/resources_provider.dart';
import 'providers/teams_provider.dart';
import 'routes/app_destinations.dart';
import 'screens/community/community_needs_screen.dart';
import 'screens/discover/discover_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/schedule/schedule_screen.dart';
import 'screens/shell/app_shell.dart';
import 'screens/teams/teams_screen.dart';
import 'theme/app_theme.dart';

class TevoraApp extends StatefulWidget {
  const TevoraApp({
    super.key,
    this.authProvider,
    this.teamsProvider,
    this.eventsProvider,
    this.resourcesProvider,
    this.needsProvider,
    this.notificationsProvider,
  });

  final AuthProvider? authProvider;
  final TeamsProvider? teamsProvider;
  final EventsProvider? eventsProvider;
  final ResourcesProvider? resourcesProvider;
  final CommunityNeedsProvider? needsProvider;
  final NotificationsProvider? notificationsProvider;

  @override
  State<TevoraApp> createState() => _TevoraAppState();
}

class _TevoraAppState extends State<TevoraApp> {
  late final AuthProvider _authProvider;
  late final bool _ownsAuthProvider;
  late final TeamsProvider _teamsProvider;
  late final bool _ownsTeamsProvider;
  late final EventsProvider _eventsProvider;
  late final bool _ownsEventsProvider;
  late final ResourcesProvider _resourcesProvider;
  late final bool _ownsResourcesProvider;
  late final CommunityNeedsProvider _needsProvider;
  late final bool _ownsNeedsProvider;
  late final NotificationsProvider _notificationsProvider;
  late final bool _ownsNotificationsProvider;

  int _selectedIndex = TevoraTab.discover.index;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _ownsAuthProvider = widget.authProvider == null;
    _authProvider = widget.authProvider ?? AuthProvider();
    _ownsTeamsProvider = widget.teamsProvider == null;
    _teamsProvider = widget.teamsProvider ?? TeamsProvider();
    _ownsEventsProvider = widget.eventsProvider == null;
    _eventsProvider = widget.eventsProvider ?? EventsProvider();
    _ownsResourcesProvider = widget.resourcesProvider == null;
    _resourcesProvider = widget.resourcesProvider ?? ResourcesProvider();
    _ownsNeedsProvider = widget.needsProvider == null;
    _needsProvider = widget.needsProvider ?? CommunityNeedsProvider();
    _ownsNotificationsProvider = widget.notificationsProvider == null;
    _notificationsProvider =
        widget.notificationsProvider ?? NotificationsProvider();

    _authProvider.loadSession();
    _teamsProvider.loadAll();
    _eventsProvider.loadAll();
    _resourcesProvider.loadAll();
    _needsProvider.loadAll();
    _notificationsProvider.loadAll();
    _loadThemeMode();
  }

  @override
  void dispose() {
    if (_ownsAuthProvider) {
      _authProvider.dispose();
    }
    if (_ownsTeamsProvider) {
      _teamsProvider.dispose();
    }
    if (_ownsEventsProvider) {
      _eventsProvider.dispose();
    }
    if (_ownsResourcesProvider) {
      _resourcesProvider.dispose();
    }
    if (_ownsNeedsProvider) {
      _needsProvider.dispose();
    }
    if (_ownsNotificationsProvider) {
      _notificationsProvider.dispose();
    }
    super.dispose();
  }

  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(AppConstants.themeModeKey);
      if (!mounted || saved == null) return;
      final mode = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
      if (mode != null) {
        setState(() => _themeMode = mode);
      }
    } catch (_) {
      // Keep system default when preferences are unavailable.
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.themeModeKey, mode.name);
    } catch (_) {
      // Ignore persistence errors in restricted environments.
    }
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _goToProfile() => _selectTab(TevoraTab.profile.index);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _teamsProvider,
      builder: (context, _) {
        final pages = <Widget>[
          DiscoverScreen(
            teamsProvider: _teamsProvider,
            authProvider: _authProvider,
            resourcesProvider: _resourcesProvider,
            notificationsProvider: _notificationsProvider,
            onRequestSignIn: _goToProfile,
          ),
          TeamsScreen(
            teamsProvider: _teamsProvider,
            authProvider: _authProvider,
            resourcesProvider: _resourcesProvider,
            onBrowseTeams: () => _selectTab(TevoraTab.discover.index),
            onRequestSignIn: _goToProfile,
          ),
          ScheduleScreen(
            eventsProvider: _eventsProvider,
            teamsProvider: _teamsProvider,
            authProvider: _authProvider,
            onRequestSignIn: _goToProfile,
            onEventChanged: (title, body) => _notificationsProvider.notify(
              title: title,
              body: body,
              category: NotificationCategory.eventChanges,
            ),
          ),
          CommunityNeedsScreen(
            needsProvider: _needsProvider,
            authProvider: _authProvider,
            onRequestSignIn: _goToProfile,
            onCommunityUpdated: (title, body) => _notificationsProvider.notify(
              title: title,
              body: body,
              category: NotificationCategory.communityUpdates,
            ),
          ),
          ProfileScreen(
            authProvider: _authProvider,
            teamsProvider: _teamsProvider,
            eventsProvider: _eventsProvider,
            needsProvider: _needsProvider,
            notificationsProvider: _notificationsProvider,
            themeMode: _themeMode,
            onThemeModeChanged: _setThemeMode,
            joinedTeamsCount: _teamsProvider.joinedCount,
          ),
        ];

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _themeMode,
          home: AppShell(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            pages: pages,
          ),
        );
      },
    );
  }
}
