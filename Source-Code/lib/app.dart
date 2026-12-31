import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'routes/app_destinations.dart';
import 'screens/community/community_needs_screen.dart';
import 'screens/schedule/schedule_screen.dart';
import 'screens/shell/app_shell.dart';
import 'screens/teams/teams_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/empty_state_view.dart';

class TevoraApp extends StatefulWidget {
  const TevoraApp({super.key});

  @override
  State<TevoraApp> createState() => _TevoraAppState();
}

class _TevoraAppState extends State<TevoraApp> {
  int _selectedIndex = TevoraTab.discover.index;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const SafeArea(
        child: EmptyStateView(
          icon: Icons.explore_rounded,
          title: 'Discover Teams',
          message: 'Neighbourhood sports team discovery is coming next.',
        ),
      ),
      TeamsScreen(onBrowseTeams: () => _selectTab(TevoraTab.discover.index)),
      const ScheduleScreen(),
      const CommunityNeedsScreen(),
      const SafeArea(
        child: EmptyStateView(
          icon: Icons.person_rounded,
          title: 'Your Profile',
          message: 'Sign-in, sign-up, and account settings are coming next.',
        ),
      ),
    ];

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: AppShell(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        pages: pages,
      ),
    );
  }
}
