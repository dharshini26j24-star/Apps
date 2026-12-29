import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/cc_license_guides.dart';

/// Interactive comparison matrix for all 6 Creative Commons 4.0 licenses
/// showing Commercial Use, Adaptations, Redistribution, and Sharing Conditions.
class CcComparisonScreen extends StatefulWidget {
  const CcComparisonScreen({super.key});

  @override
  State<CcComparisonScreen> createState() => _CcComparisonScreenState();
}

class _CcComparisonScreenState extends State<CcComparisonScreen> {
  bool _requireCommercial = false;
  bool _requireAdaptations = false;
  bool _avoidShareAlike = false;
  final Set<String> _selectedSlugs = <String>{};

  bool get _hasActiveFilters =>
      _requireCommercial || _requireAdaptations || _avoidShareAlike;

  void _resetFilters() {
    setState(() {
      _requireCommercial = false;
      _requireAdaptations = false;
      _avoidShareAlike = false;
      _selectedSlugs.clear();
    });
  }

  List<CcLicenseGuide> _filteredLicenses() {
    return CcLicenseGuides.all.where((guide) {
      if (_requireCommercial && !guide.allowsCommercial) return false;
      if (_requireAdaptations && !guide.allowsAdaptations) return false;
      if (_avoidShareAlike && guide.requiresShareAlike) return false;
      if (_selectedSlugs.isNotEmpty && !_selectedSlugs.contains(guide.slug)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final visibleLicenses = _filteredLicenses();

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
        title: const Text('License Comparison'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 280),
                  child: PageHeader(
                    title: 'Creative Commons Comparison Table',
                    subtitle:
                        'Compare all six licenses across commercial use, adaptations, redistribution, and sharing conditions.',
                    trailing: StatusChip(
                      label: '${visibleLicenses.length} of 6 shown',
                      tone: StatusTone.info,
                      icon: Icons.compare_arrows_rounded,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Interactive Requirement Filters
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 360),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.filter_alt_rounded,
                                color: colors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Interactive Requirement Filters',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (_hasActiveFilters || _selectedSlugs.isNotEmpty)
                              TextButton.icon(
                                key: const ValueKey('cc_compare_reset_btn'),
                                onPressed: _resetFilters,
                                icon: const Icon(Icons.refresh_rounded,
                                    size: 18),
                                label: const Text('Reset'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Toggle your project needs or pick specific licenses to compare side-by-side.',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilterChip(
                              key: const ValueKey('filter_commercial'),
                              avatar: const Icon(
                                Icons.attach_money_rounded,
                                size: 17,
                              ),
                              label: const Text('Commercial Use Allowed'),
                              selected: _requireCommercial,
                              onSelected: (val) =>
                                  setState(() => _requireCommercial = val),
                            ),
                            FilterChip(
                              key: const ValueKey('filter_adaptations'),
                              avatar: const Icon(
                                Icons.auto_fix_high_rounded,
                                size: 17,
                              ),
                              label: const Text('Adaptations / Remixes Allowed'),
                              selected: _requireAdaptations,
                              onSelected: (val) =>
                                  setState(() => _requireAdaptations = val),
                            ),
                            FilterChip(
                              key: const ValueKey('filter_no_sharealike'),
                              avatar: const Icon(
                                Icons.lock_open_rounded,
                                size: 17,
                              ),
                              label: const Text('No ShareAlike Required'),
                              selected: _avoidShareAlike,
                              onSelected: (val) =>
                                  setState(() => _avoidShareAlike = val),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Focus Specific Licenses (Optional)',
                          style: textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final item in CcLicenseGuides.all)
                              FilterChip(
                                key: ValueKey('compare_pick_${item.slug}'),
                                label: Text(item.code),
                                selected: _selectedSlugs.contains(item.slug),
                                onSelected: (selected) {
                                  setState(() {
                                    if (selected) {
                                      _selectedSlugs.add(item.slug);
                                    } else {
                                      _selectedSlugs.remove(item.slug);
                                    }
                                  });
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Interactive Comparison DataTable
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 440),
                  child: SectionCard(
                    padding: const EdgeInsets.all(16),
                    child: visibleLicenses.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 28),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.search_off_rounded, size: 40),
                                  const SizedBox(height: 8),
                                  Text(
                                    'No licenses match the active filter combination.',
                                    style: textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 12),
                                  LicensiaButton(
                                    label: 'Reset Filters',
                                    onPressed: _resetFilters,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              key: const ValueKey('cc_comparison_table'),
                              headingRowColor: WidgetStatePropertyAll(
                                colors.primaryContainer.withValues(alpha: 0.45),
                              ),
                              dataRowMinHeight: 62,
                              dataRowMaxHeight: 78,
                              columnSpacing: 22,
                              columns: const <DataColumn>[
                                DataColumn(label: Text('License')),
                                DataColumn(label: Text('Commercial Use')),
                                DataColumn(label: Text('Adaptations')),
                                DataColumn(label: Text('Redistribution')),
                                DataColumn(label: Text('Sharing Conditions')),
                                DataColumn(label: Text('Guide')),
                              ],
                              rows: <DataRow>[
                                for (final guide in visibleLicenses)
                                  DataRow(
                                    cells: <DataCell>[
                                      DataCell(
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              guide.code,
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                color: colors.primary,
                                              ),
                                            ),
                                            Text(
                                              guide.freedomLevel,
                                              style: textTheme.labelSmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      DataCell(
                                        _PermissionPill(
                                          allowed: guide.allowsCommercial,
                                          yesLabel: 'Allowed',
                                          noLabel: 'Non-Commercial',
                                        ),
                                      ),
                                      DataCell(
                                        _PermissionPill(
                                          allowed: guide.allowsAdaptations,
                                          yesLabel: 'Allowed',
                                          noLabel: 'No Derivatives',
                                        ),
                                      ),
                                      DataCell(
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 210,
                                          ),
                                          child: Text(
                                            guide.redistributionRule,
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                              color: colors.onSurface,
                                            ),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 220,
                                          ),
                                          child: Text(
                                            guide.sharingConditions,
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: colors.onSurface,
                                            ),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        TextButton.icon(
                                          key: ValueKey(
                                            'table_open_${guide.slug}',
                                          ),
                                          onPressed: () => context
                                              .push('/cc/${guide.slug}'),
                                          icon: const Icon(
                                            Icons.open_in_new_rounded,
                                            size: 16,
                                          ),
                                          label: const Text('Learn'),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 18),

                // Dynamic Recommendation Card
                if (visibleLicenses.isNotEmpty)
                  AnimatedFadeSlide(
                    duration: const Duration(milliseconds: 520),
                    child: SectionCard(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 14,
                        runSpacing: 12,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 680),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.recommend_rounded,
                                        color: colors.primary),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Top Match: ${visibleLicenses.first.code}',
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  visibleLicenses.first.shortSummary,
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          LicensiaButton(
                            label: 'Open ${visibleLicenses.first.code} Guide',
                            icon: Icons.menu_book_rounded,
                            onPressed: () => context
                                .push('/cc/${visibleLicenses.first.slug}'),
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

class _PermissionPill extends StatelessWidget {
  const _PermissionPill({
    required this.allowed,
    required this.yesLabel,
    required this.noLabel,
  });

  final bool allowed;
  final String yesLabel;
  final String noLabel;

  @override
  Widget build(BuildContext context) {
    final color = allowed ? LicensiaTheme.success : LicensiaTheme.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            allowed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            allowed ? yesLabel : noLabel,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
