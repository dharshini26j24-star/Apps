import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../localization/app_localizations.dart';
import '../theme/app_theme.dart';
import 'responsive_layout.dart';

/// Navigation item descriptor shared across mobile, tablet, and desktop shells.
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

/// Three-tier responsive application shell:
/// - Mobile (< 600px): Bottom [NavigationBar]
/// - Tablet (600px - 1199px): Compact [NavigationRail]
/// - Desktop (>= 1200px): Extended white & blue sidebar [NavigationRail]
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static List<ShellDestination> localizedDestinations(AppStrings s) =>
      <ShellDestination>[
        ShellDestination(
          label: s.navDashboard,
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
        ),
        ShellDestination(
          label: s.navLicenses,
          icon: Icons.verified_user_outlined,
          selectedIcon: Icons.verified_user_rounded,
        ),
        ShellDestination(
          label: s.navApplications,
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment_rounded,
        ),
        ShellDestination(
          label: s.navCompliance,
          icon: Icons.gavel_outlined,
          selectedIcon: Icons.gavel_rounded,
        ),
        ShellDestination(
          label: s.navSettings,
          icon: Icons.tune_outlined,
          selectedIcon: Icons.tune_rounded,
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
    final layout = ResponsiveLayout.of(context);
    final colors = Theme.of(context).colorScheme;
    final items = localizedDestinations(AppStrings.of(context));

    if (layout != DeviceLayout.mobile) {
      final isDesktop = layout == DeviceLayout.desktop;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelect,
              extended: isDesktop,
              minExtendedWidth: 248,
              labelType: isDesktop
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 16 : 8,
                  18,
                  isDesktop ? 16 : 8,
                  20,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LicensiaTheme.heroGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    if (isDesktop) ...[
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConfig.appName,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                          ),
                          Text(
                            AppConfig.platformLabel,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: colors.primary),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              destinations: [
                for (final item in items)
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
              color: colors.outlineVariant,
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
          for (final item in items)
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
