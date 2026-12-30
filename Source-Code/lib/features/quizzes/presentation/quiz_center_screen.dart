import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_content.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_metric_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/quiz_bank.dart';

/// LICENSIA Quiz Center featuring Multiple-Choice, True/False, and
/// Scenario-Based quiz packs, format-focused practice modes, and live Quiz History.
class QuizCenterScreen extends StatelessWidget {
  const QuizCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final lang = appState.language;
    final s = AppStrings.forLanguage(lang);
    final history = appState.userProfile.quizHistory;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final avgScore = history.isEmpty
        ? 0
        : (history.map((e) => e.percentage).reduce((a, b) => a + b) /
                history.length)
            .round();
    final bestScore = history.isEmpty
        ? 0
        : history.map((e) => e.percentage).reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to Dashboard',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.dashboard);
            }
          },
        ),
        title: Text(s.btnQuizCenter),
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
                    title: s.quizCenterTitle,
                    subtitle: s.quizCenterSubtitle,
                  ),
                ),
                const SizedBox(height: 18),

                // Quiz Performance Summary KPIs
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 350),
                  child: ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 3,
                    desktopColumns: 3,
                    children: [
                      StatMetricCard(
                        label: 'Quizzes Taken',
                        value: '${history.length}',
                        subtitle: 'Saved offline-first',
                        icon: Icons.quiz_rounded,
                        badgeLabel: 'History',
                        badgeTone: StatusTone.info,
                      ),
                      StatMetricCard(
                        label: 'Average Score',
                        value: '$avgScore%',
                        subtitle: 'Across recorded attempts',
                        icon: Icons.analytics_outlined,
                        badgeLabel: avgScore >= 60 ? 'Strong' : 'Keep Going',
                        badgeTone: avgScore >= 60
                            ? StatusTone.success
                            : StatusTone.warning,
                      ),
                      StatMetricCard(
                        label: 'Best Score',
                        value: '$bestScore%',
                        subtitle: 'Personal record',
                        icon: Icons.emoji_events_rounded,
                        badgeLabel: 'Top',
                        badgeTone: StatusTone.success,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Practice by Format Strip
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 410),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.quizPracticeByFormat,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Launch a focused drill for Multiple-Choice, True/False, or Scenario-Based questions.',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            LicensiaButton(
                              key: const ValueKey('practice_mcq_btn'),
                              label: s.quizTypeMcq,
                              icon: Icons.list_alt_rounded,
                              variant: LicensiaButtonVariant.secondary,
                              onPressed: () =>
                                  context.push('/quizzes/practice_mcq'),
                            ),
                            LicensiaButton(
                              key: const ValueKey('practice_tf_btn'),
                              label: s.quizTypeTf,
                              icon: Icons.rule_rounded,
                              variant: LicensiaButtonVariant.secondary,
                              onPressed: () =>
                                  context.push('/quizzes/practice_tf'),
                            ),
                            LicensiaButton(
                              key: const ValueKey('practice_scenario_btn'),
                              label: s.quizTypeScenario,
                              icon: Icons.cases_outlined,
                              variant: LicensiaButtonVariant.secondary,
                              onPressed: () =>
                                  context.push('/quizzes/practice_scenario'),
                            ),
                            LicensiaButton(
                              key: const ValueKey('open_assessment_btn'),
                              label: s.btnAssessment,
                              icon: Icons.trending_up_rounded,
                              onPressed: () =>
                                  context.push(AppRoutes.assessment),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Curated Mixed Quiz Packs
                Text(
                  s.quizAssessmentPacks,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 470),
                  child: ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 3,
                    children: [
                      for (final pack in QuizBank.packs)
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  StatusChip(
                                    label: pack.difficulty,
                                    tone: pack.difficulty == 'Beginner'
                                        ? StatusTone.success
                                        : pack.difficulty == 'Intermediate'
                                            ? StatusTone.info
                                            : StatusTone.warning,
                                  ),
                                  StatusChip(
                                    label: '${pack.questions.length} Questions',
                                    tone: StatusTone.info,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                LocalizedContent.quizPackTitle(pack, lang),
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                LocalizedContent.quizPackDescription(
                                  pack,
                                  lang,
                                ),
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Includes: '
                                '${pack.countByType(QuizQuestionType.multipleChoice)} MCQ • '
                                '${pack.countByType(QuizQuestionType.trueFalse)} T/F • '
                                '${pack.countByType(QuizQuestionType.scenarioBased)} Scenario',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 14),
                              LicensiaButton(
                                key: ValueKey('launch_pack_${pack.id}'),
                                label: s.btnStartQuiz,
                                icon: Icons.play_arrow_rounded,
                                onPressed: () =>
                                    context.push('/quizzes/${pack.id}'),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Live Quiz History
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 540),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.history_rounded, color: colors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.quizHistoryTitle,
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            StatusChip(
                              key: const ValueKey('quiz_history_count_chip'),
                              label: '${history.length} Recorded',
                              tone: StatusTone.info,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (history.isEmpty)
                          Text(
                            'No quizzes taken yet. Start any quiz above to record your score.',
                            style: textTheme.bodyMedium,
                          )
                        else
                          for (var i = 0; i < history.length; i++) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        history[i].topicTitle,
                                        style: textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Score: ${history[i].score}/${history[i].totalQuestions} • ${history[i].completedAt}',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusChip(
                                  label: '${history[i].percentage}%',
                                  tone: history[i].passed
                                      ? StatusTone.success
                                      : StatusTone.warning,
                                ),
                              ],
                            ),
                            if (i < history.length - 1)
                              const Divider(height: 16),
                          ],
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
