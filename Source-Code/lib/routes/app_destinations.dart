import 'package:material_ui/material_ui.dart';

enum TevoraTab { discover, teams, schedule, communityNeeds, profile }

class AppDestination {
  const AppDestination({
    required this.tab,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.selectedIcon,
    required this.tooltip,
  });

  final TevoraTab tab;
  final String label;
  final String shortLabel;
  final IconData icon;
  final IconData selectedIcon;
  final String tooltip;
}

abstract final class AppDestinations {
  static const items = <AppDestination>[
    AppDestination(
      tab: TevoraTab.discover,
      label: 'Discover',
      shortLabel: 'Discover',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore_rounded,
      tooltip: 'Browse neighbourhood sports teams',
    ),
    AppDestination(
      tab: TevoraTab.teams,
      label: 'Teams',
      shortLabel: 'Teams',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups_rounded,
      tooltip: 'View teams you have joined',
    ),
    AppDestination(
      tab: TevoraTab.schedule,
      label: 'Schedule',
      shortLabel: 'Schedule',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
      tooltip: 'Upcoming practices and matches',
    ),
    AppDestination(
      tab: TevoraTab.communityNeeds,
      label: 'Community Needs',
      shortLabel: 'Needs',
      icon: Icons.volunteer_activism_outlined,
      selectedIcon: Icons.volunteer_activism_rounded,
      tooltip: 'Local sports equipment and volunteer needs',
    ),
    AppDestination(
      tab: TevoraTab.profile,
      label: 'Profile',
      shortLabel: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      tooltip: 'Account access and app settings',
    ),
  ];
}
