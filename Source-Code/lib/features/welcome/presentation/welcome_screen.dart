import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/language_switcher.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';

/// Introductory screen for LICENSIA explaining its purpose, key benefits,
/// and legal awareness objectives with working Get Started, Login, and Explore actions.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final layout = ResponsiveLayout.of(context);
    final isWide = layout != DeviceLayout.mobile;
    final s = AppStrings.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                // Top brand bar
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 280),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LicensiaTheme.heroGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.verified_user_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConfig.appName,
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.9,
                              ),
                            ),
                            Text(
                              AppConfig.appTagline,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (isWide) ...[
                        const LanguageSwitcher(compact: true),
                        const SizedBox(width: 10),
                        StatusChip(
                          label: AppConfig.platformLabel,
                          tone: StatusTone.info,
                          icon: AppConfig.isWebPortal
                              ? Icons.language_rounded
                              : Icons.phone_android_rounded,
                        ),
                        const SizedBox(width: 10),
                      ],
                      TextButton.icon(
                        onPressed: () => context.push(AppRoutes.login),
                        icon: const Icon(Icons.login_rounded, size: 18),
                        label: Text(s.btnLogin),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Hero introduction banner
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 380),
                  child: Container(
                    padding: EdgeInsets.all(isWide ? 36 : 24),
                    decoration: BoxDecoration(
                      gradient: LicensiaTheme.heroGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color:
                              LicensiaTheme.primaryBlue.withValues(alpha: 0.24),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            s.welcomeEyebrow,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s.welcomeHeadline,
                          style: (isWide
                                  ? textTheme.displaySmall
                                  : textTheme.headlineMedium)
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            height: 1.18,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: Text(
                            'LICENSIA is a unified Android and Web platform built to demystify licensing rules, centralize credentials, and empower citizens, professionals, and organizations with practical legal awareness.',
                            style: textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.90),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            FilledButton.icon(
                              key: const ValueKey('welcome_get_started_btn'),
                              onPressed: () =>
                                  context.go(AppRoutes.dashboard),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: LicensiaTheme.deepBlue,
                              ),
                              icon: const Icon(Icons.rocket_launch_rounded),
                              label: Text(s.btnGetStarted),
                            ),
                            OutlinedButton.icon(
                              key: const ValueKey('welcome_login_btn'),
                              onPressed: () => context.push(AppRoutes.login),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Colors.white70,
                                  width: 1.3,
                                ),
                              ),
                              icon: const Icon(Icons.login_rounded),
                              label: Text(s.btnLogin),
                            ),
                            TextButton.icon(
                              key: const ValueKey('welcome_explore_btn'),
                              onPressed: () => context.go(AppRoutes.licenses),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                minimumSize: const Size(48, 46),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 12,
                                ),
                              ),
                              icon: const Icon(Icons.explore_outlined),
                              label: Text(s.btnExplore),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),

                // Purpose section
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 460),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const StatusChip(
                          label: 'Our Purpose',
                          tone: StatusTone.info,
                          icon: Icons.lightbulb_outline_rounded,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.welcomePurposeTitle,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Navigating government permits, professional registrations, and renewal regulations is often fragmented and confusing. LICENSIA bridges the gap between complex legal statutes and everyday action—giving you one clear workspace to understand requirements, track active licenses, and meet deadlines without stress.',
                          style: textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),

                // Benefits section
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 540),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.welcomeBenefitsTitle,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Built for clarity, speed, and reliability across mobile and web.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      const ResponsiveGrid(
                        mobileColumns: 1,
                        tabletColumns: 2,
                        desktopColumns: 3,
                        children: [
                          _BenefitCard(
                            icon: Icons.folder_special_rounded,
                            title: 'Centralized License Hub',
                            description:
                                'Store, monitor, and organize every permit, certificate, and renewal date in a single structured registry.',
                          ),
                          _BenefitCard(
                            icon: Icons.devices_rounded,
                            title: 'One Codebase, Any Device',
                            description:
                                'Access the same responsive experience on Android APK or desktop Web Portal with offline-first persistence.',
                          ),
                          _BenefitCard(
                            icon: Icons.notifications_active_outlined,
                            title: 'Proactive Renewal Clarity',
                            description:
                                'Eliminate missed deadlines and costly late fees with clear status badges and guided renewal workflows.',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),

                // Legal Awareness Objectives section
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.welcomeObjectivesTitle,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Empowering informed compliance through accessible legal knowledge.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      const ResponsiveGrid(
                        mobileColumns: 1,
                        tabletColumns: 2,
                        desktopColumns: 2,
                        children: [
                          _ObjectiveCard(
                            icon: Icons.menu_book_rounded,
                            tag: 'Clarity',
                            title: 'Plain-Language Regulatory Guidance',
                            description:
                                'Translate statutory licensing obligations into simple, actionable checklists anyone can follow.',
                          ),
                          _ObjectiveCard(
                            icon: Icons.balance_rounded,
                            tag: 'Rights',
                            title: 'Applicant Rights & Statutory Timelines',
                            description:
                                'Educate citizens and businesses on official fees, processing SLAs, and legal remedies for delays.',
                          ),
                          _ObjectiveCard(
                            icon: Icons.fact_check_rounded,
                            tag: 'Compliance',
                            title: 'Proactive Audit Readiness',
                            description:
                                'Foster a culture of transparent compliance so renewals and inspections are always stress-free.',
                          ),
                          _ObjectiveCard(
                            icon: Icons.gpp_good_rounded,
                            tag: 'Safety',
                            title: 'Fraud & Misinformation Prevention',
                            description:
                                'Highlight verified documentation standards and official channels to protect applicants from scams.',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Bottom action strip
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 680),
                  child: SectionCard(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 16,
                      runSpacing: 14,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ready to take control of your licenses?',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Start immediately, sign in to your workspace, or explore modules first.',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            LicensiaButton(
                              label: 'Get Started',
                              icon: Icons.arrow_forward_rounded,
                              onPressed: () => context.go(AppRoutes.dashboard),
                            ),
                            LicensiaButton(
                              label: 'Login',
                              icon: Icons.login_rounded,
                              variant: LicensiaButtonVariant.outline,
                              onPressed: () => context.push(AppRoutes.login),
                            ),
                            LicensiaButton(
                              label: 'Explore',
                              icon: Icons.explore_outlined,
                              variant: LicensiaButtonVariant.secondary,
                              onPressed: () => context.go(AppRoutes.licenses),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  const _BenefitCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: colors.primary, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(description, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ObjectiveCard extends StatelessWidget {
  const _ObjectiveCard({
    required this.icon,
    required this.tag,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String tag;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.primary, size: 20),
              const SizedBox(width: 8),
              StatusChip(label: tag, tone: StatusTone.info),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(description, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
