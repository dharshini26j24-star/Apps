import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/speak_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../profile/data/user_profile.dart';
import '../data/cc_license_guides.dart';

/// Detailed learning page for any of the 6 Creative Commons 4.0 licenses:
/// CC BY, CC BY-SA, CC BY-ND, CC BY-NC, CC BY-NC-SA, and CC BY-NC-ND.
class CcLicenseDetailScreen extends StatefulWidget {
  const CcLicenseDetailScreen({
    super.key,
    required this.slug,
  });

  final String slug;

  @override
  State<CcLicenseDetailScreen> createState() => _CcLicenseDetailScreenState();
}

class _CcLicenseDetailScreenState extends State<CcLicenseDetailScreen> {
  bool _copied = false;

  Future<void> _copyAttribution(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sample attribution copied to clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final guide = CcLicenseGuides.bySlug(widget.slug);
    final appState = AppStateScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final bookmarkId = 'cc_${guide.slug}';
    final isBookmarked = appState.isBookmarked(bookmarkId);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.dashboard);
            }
          },
        ),
        title: Text(guide.versionLabel),
        actions: [
          SpeakButton(
            key: ValueKey('cc_speak_${guide.slug}'),
            compact: true,
            text: '${guide.code}, ${guide.fullName}. ${guide.shortSummary}',
          ),
          IconButton(
            key: ValueKey('cc_bookmark_${guide.slug}'),
            tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark this guide',
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? colors.primary : null,
            ),
            onPressed: () {
              appState.toggleBookmark(
                BookmarkItem(
                  id: bookmarkId,
                  title: '${guide.code} — ${guide.fullName}',
                  category: 'Creative Commons',
                  routePath: '/cc/${guide.slug}',
                  savedAt: '2026-12-29',
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                // 1. Hero License Banner
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LicensiaTheme.heroGradient,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color:
                              LicensiaTheme.primaryBlue.withValues(alpha: 0.24),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final badge in guide.badges)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  badge,
                                  style: const TextStyle(
                                    color: LicensiaTheme.deepBlue,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                guide.freedomLevel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '${guide.code} — ${guide.fullName}',
                          style: textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          guide.shortSummary,
                          style: textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Permissions & Restrictions Grid
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 400),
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
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: LicensiaTheme.success,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Permissions (What You Can Do)',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            for (final perm in guide.permissions)
                              _BulletRow(
                                icon: Icons.check_rounded,
                                color: LicensiaTheme.success,
                                text: perm,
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
                                const Icon(
                                  Icons.gpp_maybe_rounded,
                                  color: LicensiaTheme.warning,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Restrictions & Conditions',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            for (final item in guide.restrictions)
                              _BulletRow(
                                icon: Icons.block_rounded,
                                color: LicensiaTheme.danger,
                                text: item,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 3. Attribution Requirements & Copyable Template
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 480),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.assignment_turned_in_rounded,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Attribution Requirements (TASL)',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const StatusChip(
                              label: 'Mandatory',
                              tone: StatusTone.info,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final req in guide.attributionRequirements)
                          _BulletRow(
                            icon: Icons.info_outline_rounded,
                            color: colors.primary,
                            text: req,
                          ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withValues(
                              alpha: 0.35,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colors.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sample Attribution Format',
                                style: textTheme.labelLarge?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                guide.sampleAttribution,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 10),
                              LicensiaButton(
                                key: const ValueKey('cc_copy_attribution_btn'),
                                label: _copied
                                    ? 'Attribution Copied'
                                    : 'Copy Sample Attribution',
                                icon: _copied
                                    ? Icons.check_rounded
                                    : Icons.copy_rounded,
                                variant: LicensiaButtonVariant.secondary,
                                onPressed: () =>
                                    _copyAttribution(guide.sampleAttribution),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Ideal Use Cases
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 540),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lightbulb_rounded, color: colors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Best Suited For',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final useCase in guide.idealUseCases)
                          _BulletRow(
                            icon: Icons.star_outline_rounded,
                            color: colors.primary,
                            text: useCase,
                          ),
                        const SizedBox(height: 6),
                        Text(
                          'Official Legal Deed: ${guide.legalUrl}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 5. Switch Between All 6 CC License Pages
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 600),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Explore All 6 Creative Commons Licenses',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  context.push(AppRoutes.ccCompare),
                              icon: const Icon(Icons.compare_arrows_rounded,
                                  size: 18),
                              label: const Text('Compare Table'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final item in CcLicenseGuides.all)
                              ChoiceChip(
                                key: ValueKey('cc_switcher_${item.slug}'),
                                label: Text(item.code),
                                selected: item.slug == guide.slug,
                                onSelected: (_) {
                                  setState(() => _copied = false);
                                  context.go('/cc/${item.slug}');
                                },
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

class _BulletRow extends StatelessWidget {
  const _BulletRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
