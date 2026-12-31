import 'package:material_ui/material_ui.dart';

import '../../routes/app_destinations.dart';
import '../../utils/responsive.dart';
import '../../widgets/tevora_logo.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.pages,
    this.railTrailing,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<Widget> pages;
  final Widget? railTrailing;

  @override
  Widget build(BuildContext context) {
    final sizeClass = Responsive.of(context);
    final isPhone = sizeClass == ScreenSizeClass.phone;
    final isDesktop = sizeClass == ScreenSizeClass.desktop;
    final colors = Theme.of(context).colorScheme;
    final divider = Theme.of(context).dividerColor;

    final body = FocusTraversalGroup(
      child: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
    );

    if (isPhone) {
      return Scaffold(
        body: body,
        bottomNavigationBar: FocusTraversalGroup(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: divider)),
            ),
            child: Semantics(
              label: 'Primary navigation',
              child: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinations: AppDestinations.items
                    .map(
                      (dest) => NavigationDestination(
                        icon: Icon(dest.icon),
                        selectedIcon: Icon(dest.selectedIcon),
                        label: dest.shortLabel,
                        tooltip: dest.tooltip,
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          FocusTraversalGroup(
            child: Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(right: BorderSide(color: divider)),
              ),
              child: Semantics(
                label: 'Primary navigation',
                child: NavigationRail(
              extended: isDesktop,
              minExtendedWidth: 236,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              labelType: isDesktop
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 16 : 0,
                  20,
                  isDesktop ? 16 : 0,
                  20,
                ),
                child: TevoraLogo(
                  compact: !isDesktop,
                  showTagline: isDesktop,
                  iconSize: 38,
                ),
              ),
              trailing: railTrailing == null
                  ? null
                  : Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: railTrailing,
                        ),
                      ),
                    ),
              destinations: AppDestinations.items
                  .map(
                    (dest) => NavigationRailDestination(
                      icon: Tooltip(
                        message: dest.tooltip,
                        child: Icon(dest.icon),
                      ),
                      selectedIcon: Tooltip(
                        message: dest.tooltip,
                        child: Icon(dest.selectedIcon),
                      ),
                      label: Text(dest.label),
                    ),
                  )
                  .toList(),
                ),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
