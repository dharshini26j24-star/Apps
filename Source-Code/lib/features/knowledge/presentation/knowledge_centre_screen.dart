import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/speak_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../profile/data/user_profile.dart';
import '../data/knowledge_base_data.dart';

/// Searchable LICENSIA Knowledge Centre for verified legal terms,
/// license information, educational Q&As, and legal-counsel boundaries.
class KnowledgeCentreScreen extends StatefulWidget {
  const KnowledgeCentreScreen({super.key});

  @override
  State<KnowledgeCentreScreen> createState() => _KnowledgeCentreScreenState();
}

class _KnowledgeCentreScreenState extends State<KnowledgeCentreScreen> {
  final TextEditingController _searchController = TextEditingController();
  KnowledgeCategory? _selectedCategory;

  static const List<String> _quickQueries = <String>[
    'TASL',
    'Fair Use',
    'Commercial',
    'Freelancer',
    'Takedown',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyQuickQuery(String term) {
    _searchController.text = term;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final query = _searchController.text.trim();
    final results = KnowledgeBase.search(
      query: query,
      category: _selectedCategory,
    );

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
        title: const Text('Knowledge Centre'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 280),
                  child: PageHeader(
                    title: 'Searchable Legal Knowledge Centre',
                    subtitle:
                        'Search verified legal terms, license summaries, and educational Q&As in plain language.',
                    trailing: StatusChip(
                      label: '${results.length} Verified Entries',
                      tone: StatusTone.info,
                      icon: Icons.verified_rounded,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Professional Legal Advice Disclaimer Card
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 340),
                  child: Container(
                    key: const ValueKey('legal_advice_disclaimer_banner'),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: LicensiaTheme.warning.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: LicensiaTheme.warning.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.balance_rounded,
                              color: LicensiaTheme.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Educational Information Only — When Professional Legal Advice Is Needed',
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'LICENSIA provides plain-language summaries from verified licensing standards for education, not formal legal counsel. Consult a qualified intellectual property attorney whenever:',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final bullet
                            in KnowledgeBase.legalAdviceSituations)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.arrow_right_rounded,
                                  size: 18,
                                  color: LicensiaTheme.warning,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    bullet,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Search Bar + Quick Queries + Category Filter Chips
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 400),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          key: const ValueKey('knowledge_search_field'),
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText:
                                'Search legal terms, CC licenses, Fair Use, DMCA takedown, freelancer IP...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: query.isNotEmpty
                                ? IconButton(
                                    key: const ValueKey('knowledge_clear_btn'),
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
                              key: const ValueKey('kb_cat_all'),
                              label: const Text('All'),
                              selected: _selectedCategory == null,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = null),
                            ),
                            ChoiceChip(
                              key: const ValueKey('kb_cat_terms'),
                              label: const Text('Legal Terms'),
                              selected:
                                  _selectedCategory == KnowledgeCategory.legalTerm,
                              onSelected: (_) => setState(
                                () => _selectedCategory =
                                    KnowledgeCategory.legalTerm,
                              ),
                            ),
                            ChoiceChip(
                              key: const ValueKey('kb_cat_licenses'),
                              label: const Text('License Info'),
                              selected: _selectedCategory ==
                                  KnowledgeCategory.licenseInfo,
                              onSelected: (_) => setState(
                                () => _selectedCategory =
                                    KnowledgeCategory.licenseInfo,
                              ),
                            ),
                            ChoiceChip(
                              key: const ValueKey('kb_cat_qa'),
                              label: const Text('Educational Q&As'),
                              selected: _selectedCategory ==
                                  KnowledgeCategory.educationalQuestion,
                              onSelected: (_) => setState(
                                () => _selectedCategory =
                                    KnowledgeCategory.educationalQuestion,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Quick search:',
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            for (final term in _quickQueries)
                              ActionChip(
                                key: ValueKey('kb_quick_$term'),
                                label: Text(term),
                                onPressed: () => _applyQuickQuery(term),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Results Grid or Safe Escalation Empty State
                if (results.isEmpty)
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.help_outline_rounded,
                                color: colors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'No verified entry matched "$query"',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'LICENSIA only shows answers backed by verified legal education content. Try searching a broader keyword (like "Copyright", "CC BY", or "Attribution"), or consult a licensed IP attorney for case-specific legal advice.',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        LicensiaButton(
                          label: 'Show All Verified Entries',
                          variant: LicensiaButtonVariant.secondary,
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _selectedCategory = null);
                          },
                        ),
                      ],
                    ),
                  )
                else
                  AnimatedFadeSlide(
                    duration: const Duration(milliseconds: 460),
                    child: ResponsiveGrid(
                      mobileColumns: 1,
                      tabletColumns: 2,
                      desktopColumns: 2,
                      children: [
                        for (final article in results)
                          _KnowledgeArticleCard(
                            article: article,
                            isBookmarked: appState.isBookmarked(article.id),
                            onToggleBookmark: () {
                              appState.toggleBookmark(
                                BookmarkItem(
                                  id: article.id,
                                  title: article.title,
                                  category: article.category.label,
                                  routePath: AppRoutes.knowledge,
                                  savedAt: '2026-12-30',
                                ),
                              );
                            },
                            onOpenRelated: article.relatedRoute == null
                                ? null
                                : () => context.push(article.relatedRoute!),
                          ),
                      ],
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

class _KnowledgeArticleCard extends StatelessWidget {
  const _KnowledgeArticleCard({
    required this.article,
    required this.isBookmarked,
    required this.onToggleBookmark,
    this.onOpenRelated,
  });

  final KnowledgeArticle article;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback? onOpenRelated;

  StatusTone _toneForCategory(KnowledgeCategory cat) {
    switch (cat) {
      case KnowledgeCategory.legalTerm:
        return StatusTone.info;
      case KnowledgeCategory.licenseInfo:
        return StatusTone.success;
      case KnowledgeCategory.educationalQuestion:
        return StatusTone.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    StatusChip(
                      label: article.category.label,
                      tone: _toneForCategory(article.category),
                    ),
                    if (article.requiresLegalCounsel)
                      const StatusChip(
                        label: 'Consult Attorney When Applying',
                        tone: StatusTone.danger,
                        icon: Icons.gavel_rounded,
                      ),
                  ],
                ),
              ),
              SpeakButton(
                key: ValueKey('speak_${article.id}'),
                compact: true,
                text: '${article.title}. ${article.simpleAnswer}',
              ),
              IconButton(
                key: ValueKey('bookmark_${article.id}'),
                tooltip: isBookmarked ? 'Remove bookmark' : 'Save bookmark',
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color:
                      isBookmarked ? colors.primary : colors.onSurfaceVariant,
                ),
                onPressed: onToggleBookmark,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            article.title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            article.simpleAnswer,
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.verified_rounded,
                size: 15,
                color: LicensiaTheme.success,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Verified Source: ${article.verifiedSource}',
                  style: textTheme.labelSmall?.copyWith(
                    color: LicensiaTheme.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (article.requiresLegalCounsel
                      ? LicensiaTheme.warning
                      : colors.primary)
                  .withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: (article.requiresLegalCounsel
                        ? LicensiaTheme.warning
                        : colors.outlineVariant)
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.balance_rounded,
                  size: 16,
                  color: article.requiresLegalCounsel
                      ? LicensiaTheme.warning
                      : colors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    article.legalCounselGuidance,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (onOpenRelated != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onOpenRelated,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(article.relatedRouteLabel ?? 'Explore Guide'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
