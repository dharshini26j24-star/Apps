import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../creative_commons/data/cc_license_guides.dart';
import '../../profile/data/user_profile.dart';
import '../data/legal_concepts_data.dart';
import 'concept_illustration.dart';

/// License Inventory & Plain-Language Legal Guide covering Copyright,
/// Creative Commons, Ownership, Permission, Restrictions, Licensing,
/// and Public Domain with visual illustrations and practical examples.
class LicensesScreen extends StatefulWidget {
  const LicensesScreen({super.key});

  @override
  State<LicensesScreen> createState() => _LicensesScreenState();
}

class _LicensesScreenState extends State<LicensesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedConceptId = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openConceptDetail(LegalConcept concept) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final textTheme = Theme.of(ctx).textTheme;
        return AlertDialog(
          title: Row(
            children: [
              Icon(concept.icon, color: LicensiaTheme.primaryBlue),
              const SizedBox(width: 10),
              Expanded(child: Text(concept.title)),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConceptIllustration(type: concept.illustrationType),
                  const SizedBox(height: 14),
                  Text(
                    concept.simpleExplanation,
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    concept.practicalExampleTitle,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: LicensiaTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    concept.practicalExampleScenario,
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Best Practices (Do)',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: LicensiaTheme.success,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final item in concept.doPoints)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 16,
                            color: LicensiaTheme.success,
                          ),
                          const SizedBox(width: 6),
                          Expanded(child: Text(item, style: textTheme.bodySmall)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    'Common Pitfalls (Avoid)',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: LicensiaTheme.danger,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final item in concept.dontPoints)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.cancel_rounded,
                            size: 16,
                            color: LicensiaTheme.danger,
                          ),
                          const SizedBox(width: 6),
                          Expanded(child: Text(item, style: textTheme.bodySmall)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            LicensiaButton(
              label: 'Got It',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final appState = AppStateScope.of(context);
    final query = _searchController.text.trim().toLowerCase();

    final filtered = LegalConceptsData.concepts.where((c) {
      final matchesChip =
          _selectedConceptId == 'all' || c.id == _selectedConceptId;
      final matchesQuery = query.isEmpty ||
          c.title.toLowerCase().contains(query) ||
          c.simpleExplanation.toLowerCase().contains(query) ||
          c.practicalExampleScenario.toLowerCase().contains(query);
      return matchesChip && matchesQuery;
    }).toList();

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: ListView(
            padding: ResponsiveLayout.pagePadding(context),
            children: [
              const AnimatedFadeSlide(
                duration: Duration(milliseconds: 280),
                child: PageHeader(
                  title: 'License Inventory',
                  subtitle:
                      'Plain-language legal guide with visual illustrations and real-world examples.',
                ),
              ),
              const SizedBox(height: 16),

              // Visual Rights Spectrum banner
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 340),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'The Rights Spectrum at a Glance',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          StatusChip(
                            label: 'Copyright: All Rights Reserved',
                            tone: StatusTone.danger,
                            icon: Icons.copyright_rounded,
                          ),
                          StatusChip(
                            label: 'Creative Commons / Licensing: Some Rights',
                            tone: StatusTone.info,
                            icon: Icons.vpn_key_rounded,
                          ),
                          StatusChip(
                            label: 'Public Domain: Free for Everyone',
                            tone: StatusTone.success,
                            icon: Icons.lock_open_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Creative Commons 4.0 Detailed Learning Pages',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final guide in CcLicenseGuides.all)
                            ActionChip(
                              key: ValueKey('open_cc_page_${guide.slug}'),
                              avatar: const Icon(
                                Icons.menu_book_rounded,
                                size: 16,
                              ),
                              label: Text(guide.code),
                              onPressed: () =>
                                  context.push('/cc/${guide.slug}'),
                            ),
                          ActionChip(
                            key: const ValueKey('licenses_cc_compare_chip'),
                            avatar: const Icon(
                              Icons.compare_arrows_rounded,
                              size: 16,
                            ),
                            label: const Text('Compare All 6'),
                            onPressed: () => context.push('/cc-compare'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Search & Concept Filter Chips
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      key: const ValueKey('licenses_search_field'),
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText:
                            'Search Copyright, Creative Commons, Public Domain...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('All (7)'),
                          selected: _selectedConceptId == 'all',
                          onSelected: (_) =>
                              setState(() => _selectedConceptId = 'all'),
                        ),
                        for (final c in LegalConceptsData.concepts)
                          ChoiceChip(
                            key: ValueKey('concept_chip_${c.id}'),
                            label: Text(c.title),
                            selected: _selectedConceptId == c.id,
                            onSelected: (_) =>
                                setState(() => _selectedConceptId = c.id),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 7 Core Concepts Cards
              if (filtered.isEmpty)
                SectionCard(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'No legal concepts match "$query".',
                        style: textTheme.bodyLarge,
                      ),
                    ),
                  ),
                )
              else
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 480),
                  child: ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 2,
                    children: [
                      for (final concept in filtered)
                        _ConceptCard(
                          concept: concept,
                          isBookmarked: appState.isBookmarked(concept.id),
                          onToggleBookmark: () {
                            appState.toggleBookmark(
                              BookmarkItem(
                                id: concept.id,
                                title: '${concept.title} Guide',
                                category: 'Legal Concepts',
                                routePath: '/licenses',
                                savedAt: '2026-12-29',
                              ),
                            );
                          },
                          onOpenDetail: () => _openConceptDetail(concept),
                          accentColor: colors.primary,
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

class _ConceptCard extends StatelessWidget {
  const _ConceptCard({
    required this.concept,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onOpenDetail,
    required this.accentColor,
  });

  final LegalConcept concept;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onOpenDetail;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SectionCard(
      onTap: onOpenDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(concept.icon, color: accentColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      concept.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      concept.tagline,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('bookmark_${concept.id}'),
                tooltip: isBookmarked ? 'Remove bookmark' : 'Save bookmark',
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isBookmarked ? accentColor : colors.onSurfaceVariant,
                ),
                onPressed: onToggleBookmark,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ConceptIllustration(type: concept.illustrationType),
          const SizedBox(height: 12),
          Text(
            concept.simpleExplanation,
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  concept.practicalExampleTitle,
                  style: textTheme.labelLarge?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  concept.practicalExampleScenario,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: ValueKey('detail_${concept.id}'),
              onPressed: onOpenDetail,
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: const Text('Do & Avoid Guide'),
            ),
          ),
        ],
      ),
    );
  }
}
