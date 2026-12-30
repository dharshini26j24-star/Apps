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
import '../../../core/widgets/stat_metric_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/assessment_data.dart';

/// Pre-Learning (Before) & Post-Learning (After) Assessment and Improvement
/// Analytics screen comparing scores, improvement percentages, and weak areas.
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  AssessmentPhase? _activePhase;
  int _questionIndex = 0;
  final Map<int, int> _answers = <int, int>{};

  void _startAssessment(AssessmentPhase phase) {
    setState(() {
      _activePhase = phase;
      _questionIndex = 0;
      _answers.clear();
    });
  }

  void _cancelAssessment() {
    setState(() {
      _activePhase = null;
      _questionIndex = 0;
      _answers.clear();
    });
  }

  Future<void> _selectAndAdvance(int optionIndex) async {
    final phase = _activePhase;
    if (phase == null) return;
    final questions = AssessmentBank.questionsFor(phase);
    _answers[_questionIndex] = optionIndex;

    if (_questionIndex + 1 < questions.length) {
      setState(() => _questionIndex++);
      return;
    }

    // Score across all 4 competency domains
    final domainScores = <String, int>{};
    final domainTotals = <String, int>{};
    final missedIds = <String>[];
    final masteredIds = <String>[];
    var totalCorrect = 0;

    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      domainTotals[q.domainId] = (domainTotals[q.domainId] ?? 0) + 1;
      if (_answers[i] == q.correctIndex) {
        totalCorrect++;
        domainScores[q.domainId] = (domainScores[q.domainId] ?? 0) + 1;
        masteredIds.add(q.id);
      } else {
        domainScores[q.domainId] = domainScores[q.domainId] ?? 0;
        missedIds.add(q.id);
      }
    }

    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final attempt = AssessmentAttempt(
      phase: phase,
      totalScore: totalCorrect,
      totalQuestions: questions.length,
      domainScores: domainScores,
      domainTotals: domainTotals,
      completedAt: dateStr,
    );

    final appState = AppStateScope.of(context);
    await appState.saveAssessmentAttempt(attempt);
    await appState.recordQuestionOutcomes(
      missedIds: missedIds,
      masteredIds: masteredIds,
    );
    if (!mounted) return;
    setState(() {
      _activePhase = null;
      _questionIndex = 0;
      _answers.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final comparison = appState.assessmentComparison;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            if (_activePhase != null) {
              _cancelAssessment();
            } else if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.dashboard);
            }
          },
        ),
        title: Text(
          _activePhase == null
              ? 'Pre & Post Assessment'
              : _activePhase == AssessmentPhase.pre
                  ? 'Pre-Learning Assessment'
                  : 'Post-Learning Assessment',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: _activePhase != null
                ? _buildRunner(context, textTheme, colors, _activePhase!)
                : _buildOverviewAndComparison(
                    context,
                    textTheme,
                    colors,
                    comparison,
                    appState,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildRunner(
    BuildContext context,
    TextTheme textTheme,
    ColorScheme colors,
    AssessmentPhase phase,
  ) {
    final questions = AssessmentBank.questionsFor(phase);
    final question = questions[_questionIndex];
    final domain = AssessmentBank.domainById(question.domainId);

    return ListView(
      padding: ResponsiveLayout.pagePadding(context),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Question ${_questionIndex + 1} of ${questions.length}',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            StatusChip(
              label: domain.label,
              tone: StatusTone.info,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (_questionIndex + 1) / questions.length,
            minHeight: 8,
            backgroundColor: colors.primaryContainer,
          ),
        ),
        const SizedBox(height: 18),
        AnimatedFadeSlide(
          key: ValueKey<String>(question.id),
          duration: const Duration(milliseconds: 240),
          child: SectionCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatusChip(
                  label: phase == AssessmentPhase.pre
                      ? 'Before Learning (Baseline)'
                      : 'After Learning (Reassessment)',
                  tone: phase == AssessmentPhase.pre
                      ? StatusTone.warning
                      : StatusTone.success,
                ),
                const SizedBox(height: 14),
                Text(
                  question.prompt,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                for (var i = 0; i < question.options.length; i++) ...[
                  InkWell(
                    key: ValueKey('assess_opt_$i'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _selectAndAdvance(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 13,
                            backgroundColor: colors.primaryContainer,
                            child: Text(
                              String.fromCharCode(65 + i),
                              style: TextStyle(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              question.options[i],
                              style: textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < question.options.length - 1)
                    const SizedBox(height: 10),
                ],
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _cancelAssessment,
                    child: const Text('Cancel Assessment'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewAndComparison(
    BuildContext context,
    TextTheme textTheme,
    ColorScheme colors,
    AssessmentComparison comparison,
    AppState appState,
  ) {
    final pre = comparison.pre;
    final post = comparison.post;
    final delta = comparison.improvementPoints;
    final weakAreas = comparison.areasRequiringImprovement;

    return ListView(
      padding: ResponsiveLayout.pagePadding(context),
      children: [
        AnimatedFadeSlide(
          duration: const Duration(milliseconds: 280),
          child: PageHeader(
            title: 'Before & After Learning Assessment',
            subtitle:
                'Compare your baseline knowledge against post-learning mastery, view improvement percentages, and focus on weak areas.',
            trailing: (pre != null || post != null)
                ? TextButton.icon(
                    key: const ValueKey('reset_assessments_btn'),
                    onPressed: appState.resetAssessments,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reset'),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 18),

        // 1. Score & Improvement Summary KPIs
        AnimatedFadeSlide(
          duration: const Duration(milliseconds: 350),
          child: ResponsiveGrid(
            mobileColumns: 1,
            tabletColumns: 3,
            desktopColumns: 3,
            children: [
              StatMetricCard(
                label: 'Before Learning Score',
                value: pre != null ? '${pre.percentage}%' : '--',
                subtitle: pre != null
                    ? '${pre.totalScore}/${pre.totalQuestions} correct • ${pre.completedAt}'
                    : 'Take baseline before studying',
                icon: Icons.flag_outlined,
                badgeLabel: pre != null ? 'Baseline' : 'Pending',
                badgeTone: pre != null ? StatusTone.info : StatusTone.warning,
              ),
              StatMetricCard(
                label: 'After Learning Score',
                value: post != null ? '${post.percentage}%' : '--',
                subtitle: post != null
                    ? '${post.totalScore}/${post.totalQuestions} correct • ${post.completedAt}'
                    : 'Take after completing lessons',
                icon: Icons.workspace_premium_rounded,
                badgeLabel: post != null ? 'Completed' : 'Pending',
                badgeTone:
                    post != null ? StatusTone.success : StatusTone.warning,
              ),
              StatMetricCard(
                label: 'Improvement Percentage',
                value: comparison.formattedImprovement,
                subtitle: delta == null
                    ? 'Complete both assessments to compare'
                    : delta > 0
                        ? 'Measured knowledge gain'
                        : delta == 0
                            ? 'Same score — review focus areas'
                            : 'Review weak domains below',
                icon: Icons.trending_up_rounded,
                badgeLabel: delta == null
                    ? 'Waiting'
                    : delta > 0
                        ? 'Improved'
                        : 'Review',
                badgeTone: delta == null
                    ? StatusTone.info
                    : delta > 0
                        ? StatusTone.success
                        : StatusTone.warning,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 2. Launch Pre-Learning & Post-Learning Cards
        AnimatedFadeSlide(
          duration: const Duration(milliseconds: 420),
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
                        Icon(Icons.looks_one_rounded, color: colors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Step 1: Pre-Learning Assessment',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '8 benchmark questions across 4 core licensing domains to record your starting baseline.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    LicensiaButton(
                      key: const ValueKey('start_pre_assessment_btn'),
                      label: pre == null
                          ? 'Start Pre-Assessment'
                          : 'Retake Pre-Assessment',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => _startAssessment(AssessmentPhase.pre),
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
                        Icon(Icons.looks_two_rounded, color: colors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Step 2: Post-Learning Assessment',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '8 parallel reassessment questions after studying the modules to measure your percentage improvement.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    LicensiaButton(
                      key: const ValueKey('start_post_assessment_btn'),
                      label: post == null
                          ? 'Start Post-Assessment'
                          : 'Retake Post-Assessment',
                      icon: Icons.task_alt_rounded,
                      variant: LicensiaButtonVariant.secondary,
                      onPressed: () => _startAssessment(AssessmentPhase.post),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 3. Competency Domain Comparison Table / Bars
        AnimatedFadeSlide(
          duration: const Duration(milliseconds: 480),
          child: SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bar_chart_rounded, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Domain-by-Domain Score Comparison',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Track your before-and-after mastery across all four legal awareness domains.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < comparison.domains.length; i++) ...[
                  _DomainComparisonRow(item: comparison.domains[i]),
                  if (i < comparison.domains.length - 1)
                    const Divider(height: 22),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // 4. Areas Requiring Improvement
        AnimatedFadeSlide(
          duration: const Duration(milliseconds: 540),
          child: SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: LicensiaTheme.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Areas Requiring Improvement',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    StatusChip(
                      label: '${weakAreas.length} Focus Areas',
                      tone: weakAreas.isEmpty
                          ? StatusTone.success
                          : StatusTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (pre == null && post == null)
                  Text(
                    'Complete your Pre-Learning or Post-Learning Assessment to receive personalized domain recommendations.',
                    style: textTheme.bodyMedium,
                  )
                else if (weakAreas.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: LicensiaTheme.success.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: LicensiaTheme.success.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          color: LicensiaTheme.success,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Excellent mastery! You scored 75% or higher in every competency domain.',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < weakAreas.length; i++) ...[
                    _WeakAreaTile(
                      item: weakAreas[i],
                      onStudy: () =>
                          context.go(weakAreas[i].domain.recommendedRoute),
                    ),
                    if (i < weakAreas.length - 1) const Divider(height: 18),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DomainComparisonRow extends StatelessWidget {
  const _DomainComparisonRow({required this.item});

  final DomainComparison item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final delta = item.improvementDelta;
    final deltaLabel = delta == null
        ? '—'
        : delta > 0
            ? '+$delta%'
            : '$delta%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              item.domain.label,
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Before: ${item.prePercent != null ? '${item.prePercent}%' : '--'}  •  After: ${item.postPercent != null ? '${item.postPercent}%' : '--'}',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(width: 8),
                StatusChip(
                  label: deltaLabel,
                  tone: delta == null
                      ? StatusTone.info
                      : delta > 0
                          ? StatusTone.success
                          : delta < 0
                              ? StatusTone.danger
                              : StatusTone.warning,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: item.latestPercent / 100.0,
            minHeight: 8,
            backgroundColor: colors.primaryContainer,
            color: item.requiresImprovement
                ? LicensiaTheme.warning
                : LicensiaTheme.success,
          ),
        ),
      ],
    );
  }
}

class _WeakAreaTile extends StatelessWidget {
  const _WeakAreaTile({required this.item, required this.onStudy});

  final DomainComparison item;
  final VoidCallback onStudy;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.domain.label,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusChip(
                    label: '${item.latestPercent}%',
                    tone: StatusTone.warning,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(item.domain.studyTip, style: textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 12),
        LicensiaButton(
          key: ValueKey('study_weak_${item.domain.id}'),
          label: 'Study',
          icon: Icons.menu_book_rounded,
          variant: LicensiaButtonVariant.outline,
          onPressed: onStudy,
        ),
      ],
    );
  }
}
