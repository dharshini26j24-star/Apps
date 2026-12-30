import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../profile/data/user_profile.dart';
import '../data/practical_examples_data.dart';
import 'attribution_builder_card.dart';

/// Practical Licensing Examples & Attribution Studio covering Photographs,
/// Videos, Music, Educational Resources, Research Papers, Social Media,
/// and Digital Artwork.
class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  String _selectedMediaId = 'all';

  Future<void> _copyExampleAttribution(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Correct attribution example copied to clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final appState = AppStateScope.of(context);

    final visibleExamples = _selectedMediaId == 'all'
        ? PracticalExamplesData.examples
        : PracticalExamplesData.examples
            .where((e) => e.id == _selectedMediaId)
            .toList();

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
                  title: 'Practical Examples & Attribution',
                  subtitle:
                      'Real-world license requirements and correct TASL attribution across 7 media formats.',
                ),
              ),
              const SizedBox(height: 16),

              // Media Format Filter Chips
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 340),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('media_filter_all'),
                      label: const Text('All Formats (7)'),
                      selected: _selectedMediaId == 'all',
                      onSelected: (_) =>
                          setState(() => _selectedMediaId = 'all'),
                    ),
                    for (final ex in PracticalExamplesData.examples)
                      ChoiceChip(
                        key: ValueKey('media_filter_${ex.id}'),
                        avatar: Icon(ex.icon, size: 16),
                        label: Text(ex.mediaType),
                        selected: _selectedMediaId == ex.id,
                        onSelected: (_) =>
                            setState(() => _selectedMediaId = ex.id),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 7 Practical Examples Grid
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 420),
                child: ResponsiveGrid(
                  mobileColumns: 1,
                  tabletColumns: 2,
                  desktopColumns: 2,
                  children: [
                    for (final example in visibleExamples)
                      _PracticalExampleCard(
                        example: example,
                        isBookmarked: appState.isBookmarked(example.id),
                        onToggleBookmark: () {
                          appState.toggleBookmark(
                            BookmarkItem(
                              id: example.id,
                              title:
                                  '${example.mediaType}: ${example.scenarioTitle}',
                              category: 'Practical Examples',
                              routePath: '/applications',
                              savedAt: '2026-12-29',
                            ),
                          );
                        },
                        onCopy: () => _copyExampleAttribution(
                          example.correctAttribution,
                        ),
                        onOpenLicense: () =>
                            context.push('/cc/${example.licenseSlug}'),
                        accentColor: colors.primary,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Interactive TASL Attribution Builder
              const AnimatedFadeSlide(
                duration: Duration(milliseconds: 500),
                child: AttributionBuilderCard(),
              ),
              const SizedBox(height: 12),
              Text(
                'Tip: Always verify the exact license deed linked from the original source before commercial distribution.',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PracticalExampleCard extends StatelessWidget {
  const _PracticalExampleCard({
    required this.example,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onCopy,
    required this.onOpenLicense,
    required this.accentColor,
  });

  final PracticalMediaExample example;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onCopy;
  final VoidCallback onOpenLicense;
  final Color accentColor;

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
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(example.icon, color: accentColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      example.mediaType,
                      style: textTheme.labelLarge?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      example.scenarioTitle,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('bookmark_example_${example.id}'),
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
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ActionChip(
                avatar: const Icon(Icons.verified_user_outlined, size: 15),
                label: Text(example.licenseCode),
                onPressed: onOpenLicense,
              ),
              const StatusChip(label: 'TASL Required', tone: StatusTone.info),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            example.scenarioDescription,
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
          ),
          const SizedBox(height: 12),
          Text(
            'License Requirements',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          for (final req in example.licenseRequirements)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_rounded,
                      size: 15, color: accentColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(req, style: textTheme.bodySmall),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LicensiaTheme.success.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: LicensiaTheme.success.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: LicensiaTheme.success,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Correct Attribution',
                        style: textTheme.labelMedium?.copyWith(
                          color: LicensiaTheme.success,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      key: ValueKey('copy_example_${example.id}'),
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Copy attribution',
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      onPressed: onCopy,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  example.correctAttribution,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: LicensiaTheme.danger.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: LicensiaTheme.danger.withValues(alpha: 0.28),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.cancel_outlined,
                  size: 15,
                  color: LicensiaTheme.danger,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Avoid: ${example.incorrectAttribution}',
                    style: textTheme.bodySmall?.copyWith(
                      color: LicensiaTheme.danger,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.place_outlined, size: 15, color: colors.primary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  example.placementTip,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
