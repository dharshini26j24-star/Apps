import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_metric_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/progress_report_engine.dart';
import 'progress_charts.dart';

/// Learner Progress Reports screen (`/reports`) displaying:
/// - Completed lessons & learning time
/// - Quiz scores & quiz history
/// - Topic-wise performance chart
/// - Improvement trajectory chart
/// - JSON report export to Firebase Storage
class ProgressReportsScreen extends StatelessWidget {
  const ProgressReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final report = ProgressReportEngine.buildLearnerReport(appState.userProfile);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final deltaPrefix = report.improvementDeltaPercent >= 0 ? '+' : '';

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
        title: const Text('Progress Reports & Analytics'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 260),
                  child: PageHeader(
                    title: 'Learning Progress Report',
                    subtitle:
                        'Track quiz scores, completed lessons, learning time, topic-wise mastery, and score improvement over time.',
                    trailing: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        LicensiaButton(
                          key: const ValueKey('reports_export_btn'),
                          label: 'Export Report',
                          icon: Icons.download_rounded,
                          onPressed: () async {
                            final uid =
                                appState.currentUser?.uid ?? 'local_member';
                            final json =
                                ProgressReportEngine.exportLearnerReportJson(
                              report,
                            );
                            final asset = await appState.storageService
                                .uploadUserExport(
                              userId: uid,
                              fileName: 'progress_report_$uid.json',
                              jsonContent: json,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Progress report exported (${asset.storagePath}).',
                                  ),
                                ),
                              );
                          },
                        ),
                        LicensiaButton(
                          key: const ValueKey('reports_admin_analytics_btn'),
                          label: 'Admin Analytics',
                          icon: Icons.admin_panel_settings_outlined,
                          variant: LicensiaButtonVariant.secondary,
                          onPressed: () => context.push(AppRoutes.admin),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // 4 Core KPIs
                ResponsiveGrid(
                  mobileColumns: 1,
                  tabletColumns: 2,
                  desktopColumns: 4,
                  children: [
                    StatMetricCard(
                      label: 'Completed Lessons',
                      value:
                          '${report.completedLessons}/${report.totalLessons}',
                      subtitle: '${report.completionPercent}% curriculum done',
                      icon: Icons.check_circle_outline_rounded,
                      badgeLabel: '${report.completionPercent}%',
                      badgeTone: StatusTone.success,
                    ),
                    StatMetricCard(
                      label: 'Learning Time',
                      value: '${report.learningHours} hrs',
                      subtitle: '${report.streakDays}-day study streak',
                      icon: Icons.schedule_rounded,
                      badgeLabel: 'Active',
                      badgeTone: StatusTone.info,
                    ),
                    StatMetricCard(
                      label: 'Average Quiz Score',
                      value: '${report.averageQuizScorePercent}%',
                      subtitle:
                          'Best ${report.bestQuizScorePercent}% • ${report.quizzesTaken} quizzes',
                      icon: Icons.quiz_outlined,
                      badgeLabel: report.averageQuizScorePercent >= 75
                          ? 'Strong'
                          : 'Improving',
                      badgeTone: report.averageQuizScorePercent >= 75
                          ? StatusTone.success
                          : StatusTone.warning,
                    ),
                    StatMetricCard(
                      label: 'Score Improvement',
                      value: '$deltaPrefix${report.improvementDeltaPercent}%',
                      subtitle: 'Across assessments & quizzes',
                      icon: Icons.trending_up_rounded,
                      badgeLabel: report.improvementDeltaPercent >= 0
                          ? 'Upward'
                          : 'Review',
                      badgeTone: report.improvementDeltaPercent >= 0
                          ? StatusTone.success
                          : StatusTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Improvement Chart + Topic-Wise Performance side by side on wide screens
                ResponsiveGrid(
                  mobileColumns: 1,
                  tabletColumns: 1,
                  desktopColumns: 2,
                  children: [
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.show_chart_rounded,
                                  color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Improvement Chart',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              StatusChip(
                                label:
                                    '$deltaPrefix${report.improvementDeltaPercent}% trend',
                                tone: StatusTone.success,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Score progression from initial baseline through completed quizzes and post-learning assessment.',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 14),
                          ImprovementLineChart(points: report.trendPoints),
                        ],
                      ),
                    ),
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.bar_chart_rounded,
                                  color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Topic-Wise Performance',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Accuracy and lesson progress across LICENSIA’s five core licensing domains.',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 14),
                          TopicPerformanceBarChart(
                            metrics: report.topicMetrics,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Quiz Scores Breakdown & Completed Lessons
                ResponsiveGrid(
                  mobileColumns: 1,
                  tabletColumns: 1,
                  desktopColumns: 2,
                  children: [
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quiz Scores Breakdown',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (report.recentQuizzes.isEmpty)
                            Text(
                              'No quizzes completed yet. Take a quiz to populate your report.',
                              style: textTheme.bodyMedium,
                            )
                          else
                            for (var i = 0;
                                i < report.recentQuizzes.length;
                                i++) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          report.recentQuizzes[i].topicTitle,
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          '${report.recentQuizzes[i].score}/${report.recentQuizzes[i].totalQuestions} • ${report.recentQuizzes[i].completedAt}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusChip(
                                    label:
                                        '${report.recentQuizzes[i].percentage}%',
                                    tone: report.recentQuizzes[i].passed
                                        ? StatusTone.success
                                        : StatusTone.warning,
                                  ),
                                ],
                              ),
                              if (i < report.recentQuizzes.length - 1)
                                const Divider(height: 16),
                            ],
                        ],
                      ),
                    ),
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Completed Lessons (${report.completedLessonTitles.length})',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (report.completedLessonTitles.isEmpty)
                            Text(
                              'Start your first lesson in Learning Modules to track completed milestones.',
                              style: textTheme.bodyMedium,
                            )
                          else
                            for (final title in report.completedLessonTitles)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                      color: colors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
