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
import '../../learning/data/learning_modules_data.dart';
import '../../quizzes/data/quiz_bank.dart';
import '../data/recommendation_engine.dart';

/// Personalized Recommendations screen suggesting targeted lessons and
/// practice questions based on quiz performance, completed topics, and
/// incorrectly answered questions.
class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  StatusTone _toneForPriority(RecommendationPriority priority) {
    switch (priority) {
      case RecommendationPriority.high:
        return StatusTone.danger;
      case RecommendationPriority.medium:
        return StatusTone.warning;
      case RecommendationPriority.nextStep:
        return StatusTone.info;
    }
  }

  String _labelForPriority(RecommendationPriority priority) {
    switch (priority) {
      case RecommendationPriority.high:
        return 'High Priority';
      case RecommendationPriority.medium:
        return 'Recommended';
      case RecommendationPriority.nextStep:
        return 'Next Step';
    }
  }

  String _labelForLevel(LearningLevel level) {
    switch (level) {
      case LearningLevel.beginner:
        return 'Beginner';
      case LearningLevel.intermediate:
        return 'Intermediate';
      case LearningLevel.advanced:
        return 'Advanced';
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final plan = RecommendationEngine.generate(appState.userProfile);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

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
        title: const Text('Recommended For You'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 280),
                  child: PageHeader(
                    title: 'Personalized Recommendations',
                    subtitle: plan.summaryHeadline,
                    trailing: LicensiaButton(
                      key: const ValueKey('start_personalized_practice_btn'),
                      label: 'Practice Recommended',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () =>
                          context.push('/quizzes/recommended_practice'),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Signal Summary KPIs (3 inputs: Quiz Performance, Completed Topics, Incorrect Answers)
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 350),
                  child: ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 3,
                    desktopColumns: 3,
                    children: [
                      StatMetricCard(
                        label: 'Quiz Performance',
                        value: '${plan.averageQuizPercent}%',
                        subtitle: 'Average across quiz history',
                        icon: Icons.analytics_outlined,
                        badgeLabel: plan.averageQuizPercent >= 75
                            ? 'Strong'
                            : 'Boost Focus',
                        badgeTone: plan.averageQuizPercent >= 75
                            ? StatusTone.success
                            : StatusTone.warning,
                      ),
                      StatMetricCard(
                        label: 'Completed Topics',
                        value:
                            '${plan.completedLessonsCount}/${plan.totalLessonsCount}',
                        subtitle: 'Curriculum lessons finished',
                        icon: Icons.school_rounded,
                        badgeLabel: 'Progress',
                        badgeTone: StatusTone.info,
                      ),
                      StatMetricCard(
                        label: 'Incorrect Answers',
                        value: '${plan.missedCount}',
                        subtitle: plan.missedCount == 0
                            ? 'All recent questions mastered'
                            : 'Queued for targeted retry',
                        icon: Icons.error_outline_rounded,
                        badgeLabel: plan.missedCount == 0 ? 'Clear' : 'Review',
                        badgeTone: plan.missedCount == 0
                            ? StatusTone.success
                            : StatusTone.danger,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Recommended Lessons
                Text(
                  'Recommended Lessons',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ranked by your missed answers, assessment weak domains, and next uncompleted lessons.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 420),
                  child: ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 2,
                    children: [
                      for (final rec in plan.lessons)
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  StatusChip(
                                    label: _labelForPriority(rec.priority),
                                    tone: _toneForPriority(rec.priority),
                                  ),
                                  StatusChip(
                                    label: _labelForLevel(rec.lesson.level),
                                    tone: StatusTone.info,
                                  ),
                                  StatusChip(
                                    label: '${rec.lesson.durationMinutes} min',
                                    tone: StatusTone.info,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                rec.lesson.title,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                rec.lesson.summary,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer
                                      .withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 16,
                                      color: colors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        rec.reason,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 8,
                                children: [
                                  LicensiaButton(
                                    label: 'Open Lesson',
                                    icon: Icons.menu_book_rounded,
                                    variant: LicensiaButtonVariant.secondary,
                                    onPressed: () =>
                                        context.go(rec.routePath),
                                  ),
                                  LicensiaButton(
                                    key: ValueKey(
                                      'rec_complete_${rec.lesson.id}',
                                    ),
                                    label: appState
                                            .isLessonCompleted(rec.lesson.id)
                                        ? 'Completed'
                                        : 'Mark Complete',
                                    icon: Icons.check_circle_outline_rounded,
                                    variant: LicensiaButtonVariant.outline,
                                    onPressed: () => appState
                                        .toggleLessonCompletion(rec.lesson.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Recommended Practice Questions
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 500),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.quiz_rounded, color: colors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Recommended Practice Questions',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            StatusChip(
                              label: '${plan.practiceQuestions.length} Ready',
                              tone: StatusTone.info,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Retry previously missed questions and reinforce recommended concepts in a custom practice set.',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        for (var i = 0;
                            i < plan.practiceQuestions.length;
                            i++) ...[
                          _PracticeQuestionRow(
                            item: plan.practiceQuestions[i],
                            priorityLabel: _labelForPriority(
                              plan.practiceQuestions[i].priority,
                            ),
                            priorityTone: _toneForPriority(
                              plan.practiceQuestions[i].priority,
                            ),
                          ),
                          if (i < plan.practiceQuestions.length - 1)
                            const Divider(height: 18),
                        ],
                        const SizedBox(height: 16),
                        LicensiaButton(
                          key: const ValueKey('launch_recommended_quiz_btn'),
                          label: 'Start Personalized Practice Quiz',
                          icon: Icons.rocket_launch_rounded,
                          onPressed: () =>
                              context.push('/quizzes/recommended_practice'),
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

class _PracticeQuestionRow extends StatelessWidget {
  const _PracticeQuestionRow({
    required this.item,
    required this.priorityLabel,
    required this.priorityTone,
  });

  final PracticeQuestionRecommendation item;
  final String priorityLabel;
  final StatusTone priorityTone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            StatusChip(label: priorityLabel, tone: priorityTone),
            StatusChip(label: item.question.type.label, tone: StatusTone.info),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          item.question.prompt,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          item.reason,
          style: textTheme.bodySmall?.copyWith(
            color: item.priority == RecommendationPriority.high
                ? LicensiaTheme.danger
                : Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
