import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../config/app_config.dart';

/// Navigation item descriptor shared across mobile bottom bar and web rail.
class ShellDestination {
  const ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Responsive application shell that adapts seamlessly between:
/// - Android APK / narrow screens: bottom [NavigationBar]
/// - Web Portal / tablet & desktop (>= 840px): collapsible/extended [NavigationRail]
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const List<ShellDestination> destinations = <ShellDestination>[
    ShellDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
    ),
    ShellDestination(
      label: 'Licenses',
      icon: Icons.verified_user_outlined,
      selectedIcon: Icons.verified_user,
    ),
    ShellDestination(
      label: 'Applications',
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment,
    ),
    ShellDestination(
      label: 'Compliance',
      icon: Icons.gavel_outlined,
      selectedIcon: Icons.gavel,
    ),
    ShellDestination(
      label: 'Settings',
      icon: Icons.tune_outlined,
      selectedIcon: Icons.tune,
    ),
  ];

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useWebPortalRail = width >= AppConfig.webPortalBreakpoint;
    final extendedRail = width >= AppConfig.wideDesktopBreakpoint;
    final colors = Theme.of(context).colorScheme;

    if (useWebPortalRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelect,
              extended: extendedRail,
              minExtendedWidth: 230,
              leading: Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.verified_user,
                        color: colors.onPrimary,
                        size: 20,
                      ),
                    ),
                    if (extendedRail) ...[
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConfig.appName,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            AppConfig.platformLabel,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              destinations: [
                for (final item in destinations)
                  NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: Text(item.label),
                  ),
              ],
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: colors.outlineVariant.withValues(alpha: 0.5),
            ),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onSelect,
        destinations: [
          for (final item in destinations)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: item.label,
            ),
        ],
      ),
    );
  }
}
