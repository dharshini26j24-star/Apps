import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_metric_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../profile/presentation/profile_avatar.dart';

/// Executive overview landing screen for LICENSIA across Mobile, Tablet, and Desktop.
class LicensiaDashboardScreen extends StatelessWidget {
  const LicensiaDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final appState = AppStateScope.of(context);
    final padding = ResponsiveLayout.pagePadding(context);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: ListView(
            padding: padding,
            children: [
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 320),
                child: PageHeader(
                  title: AppConfig.appName,
                  subtitle:
                      '${appState.workspaceName} • ${AppConfig.appTagline}',
                  showLayoutBadge: true,
                  trailing: InkWell(
                    key: const ValueKey('dashboard_profile_btn'),
                    onTap: () => context.push(AppRoutes.profile),
                    borderRadius: BorderRadius.circular(999),
                    child: ProfileAvatar(
                      profile: appState.userProfile,
                      radius: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 420),
                child: Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    gradient: LicensiaTheme.heroGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: LicensiaTheme.primaryBlue.withValues(alpha: 0.24),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'MATERIAL 3 • WHITE & BLUE PORTAL',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Manage licenses, renewals, and compliance from one shared codebase.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Seamless experience tailored for Android APK, tablet workspaces, and desktop web portals.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => context.go(AppRoutes.licenses),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: LicensiaTheme.deepBlue,
                            ),
                            icon: const Icon(Icons.verified_user_rounded),
                            label: const Text('Explore Licenses'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.go(AppRoutes.applications),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                            ),
                            icon: const Icon(Icons.add_circle_outline_rounded),
                            label: const Text('New Application'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 520),
                child: ResponsiveGrid(
                  mobileColumns: 1,
                  tabletColumns: 2,
                  desktopColumns: 4,
                  children: [
                    StatMetricCard(
                      label: 'Active Licenses',
                      value: '18',
                      subtitle: 'All credentials verified',
                      icon: Icons.verified_user_rounded,
                      badgeLabel: 'Healthy',
                      badgeTone: StatusTone.success,
                      onTap: () => context.go(AppRoutes.licenses),
                    ),
                    StatMetricCard(
                      label: 'Pending Renewals',
                      value: '3',
                      subtitle: 'Due within 30 days',
                      icon: Icons.schedule_rounded,
                      badgeLabel: 'Action',
                      badgeTone: StatusTone.warning,
                      onTap: () => context.go(AppRoutes.applications),
                    ),
                    StatMetricCard(
                      label: 'Compliance Score',
                      value: '98%',
                      subtitle: 'Audit-ready documentation',
                      icon: Icons.gavel_rounded,
                      badgeLabel: 'Verified',
                      badgeTone: StatusTone.info,
                      onTap: () => context.go(AppRoutes.compliance),
                    ),
                    StatMetricCard(
                      label: 'Shared Targets',
                      value: '2',
                      subtitle: 'Android APK + Web Portal',
                      icon: Icons.devices_rounded,
                      badgeLabel: 'Unified',
                      badgeTone: StatusTone.info,
                      onTap: () => context.go(AppRoutes.settings),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 620),
                child: ResponsiveGrid(
                  mobileColumns: 1,
                  tabletColumns: 2,
                  desktopColumns: 2,
                  children: [
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.bolt_rounded, color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Quick Workspace Actions',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              LicensiaButton(
                                label: 'License Registry',
                                icon: Icons.verified_user_outlined,
                                onPressed: () =>
                                    context.go(AppRoutes.licenses),
                              ),
                              LicensiaButton(
                                label: 'Submit Renewal',
                                icon: Icons.assignment_outlined,
                                variant: LicensiaButtonVariant.secondary,
                                onPressed: () =>
                                    context.go(AppRoutes.applications),
                              ),
                              LicensiaButton(
                                label: 'Compliance Check',
                                icon: Icons.fact_check_outlined,
                                variant: LicensiaButtonVariant.outline,
                                onPressed: () =>
                                    context.go(AppRoutes.compliance),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.history_rounded,
                                  color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Portal Readiness',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const _ReadinessRow(
                            icon: Icons.palette_outlined,
                            title: 'Material 3 White & Blue Theme',
                            status: 'Active',
                            tone: StatusTone.success,
                          ),
                          const Divider(height: 20),
                          const _ReadinessRow(
                            icon: Icons.devices_other_rounded,
                            title: 'Mobile, Tablet & Desktop Layouts',
                            status: 'Adaptive',
                            tone: StatusTone.info,
                          ),
                          const Divider(height: 20),
                          const _ReadinessRow(
                            icon: Icons.offline_bolt_outlined,
                            title: 'Offline-First Local Persistence',
                            status: 'Configured',
                            tone: StatusTone.success,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow({
    required this.icon,
    required this.title,
    required this.status,
    required this.tone,
  });

  final IconData icon;
  final String title;
  final String status;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
        StatusChip(label: status, tone: tone),
      ],
    );
  }
}
