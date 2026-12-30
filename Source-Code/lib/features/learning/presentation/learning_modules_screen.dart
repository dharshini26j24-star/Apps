import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../licenses/presentation/concept_illustration.dart';
import '../data/learning_modules_data.dart';

/// Interactive Beginner, Intermediate, and Advanced learning modules with
/// lessons, visual illustrations, practical examples, and saved completion tracking.
class LearningModulesScreen extends StatefulWidget {
  const LearningModulesScreen({super.key});

  @override
  State<LearningModulesScreen> createState() => _LearningModulesScreenState();
}

class _LearningModulesScreenState extends State<LearningModulesScreen> {
  LearningLevel? _selectedLevel;

  StatusTone _toneForLevel(LearningLevel level) {
    switch (level) {
      case LearningLevel.beginner:
        return StatusTone.success;
      case LearningLevel.intermediate:
        return StatusTone.info;
      case LearningLevel.advanced:
        return StatusTone.warning;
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

  void _openLessonReader(LearningLesson lesson) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final appState = AppStateScope.of(ctx);
        final textTheme = Theme.of(ctx).textTheme;
        final colors = Theme.of(ctx).colorScheme;
        return AnimatedBuilder(
          animation: appState,
          builder: (ctx, _) {
            final completed = appState.isLessonCompleted(lesson.id);
            return AlertDialog(
              title: Row(
                children: [
                  Expanded(child: Text(lesson.title)),
                  const SizedBox(width: 8),
                  StatusChip(
                    label: _labelForLevel(lesson.level),
                    tone: _toneForLevel(lesson.level),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ConceptIllustration(type: lesson.illustrationType),
                      const SizedBox(height: 14),
                      Text(lesson.summary, style: textTheme.bodyLarge),
                      const SizedBox(height: 14),
                      Text(
                        'Key Takeaways',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final point in lesson.keyPoints)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(point, style: textTheme.bodyMedium),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color:
                              colors.primaryContainer.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lesson.practicalExampleTitle,
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lesson.practicalExample,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Close'),
                ),
                LicensiaButton(
                  key: ValueKey('reader_complete_${lesson.id}'),
                  label: completed ? 'Completed' : 'Mark Complete',
                  icon: completed
                      ? Icons.check_circle_rounded
                      : Icons.task_alt_rounded,
                  variant: completed
                      ? LicensiaButtonVariant.secondary
                      : LicensiaButtonVariant.primary,
                  onPressed: () => appState.toggleLessonCompletion(lesson.id),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final progress = appState.userProfile.learningProgress;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final visibleModules = _selectedLevel == null
        ? LearningModulesData.modules
        : LearningModulesData.modules
            .where((m) => m.level == _selectedLevel)
            .toList();

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: ListView(
            padding: ResponsiveLayout.pagePadding(context),
            children: [
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 280),
                child: PageHeader(
                  title: 'Learning Modules & Compliance',
                  subtitle:
                      'Beginner, Intermediate, and Advanced lessons with illustrations, examples, and saved progress.',
                  trailing: StatusChip(
                    key: const ValueKey('modules_progress_chip'),
                    label:
                        '${progress.completedLessonIds.length}/${LearningModulesData.totalLessonCount} Completed',
                    tone: StatusTone.success,
                    icon: Icons.school_rounded,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Overall Curriculum Progress Card
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 350),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.track_changes_rounded,
                              color: colors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Curriculum Progress Tracker',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          StatusChip(
                            label: '${progress.completionPercent}%',
                            tone: StatusTone.info,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress.completionRate,
                          minHeight: 10,
                          backgroundColor: colors.primaryContainer,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          for (final module in LearningModulesData.modules)
                            StatusChip(
                              label:
                                  '${module.levelLabel}: ${module.lessons.where((l) => appState.isLessonCompleted(l.id)).length}/${module.lessons.length}',
                              tone: _toneForLevel(module.level),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Level Filter Chips
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 410),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('level_filter_all'),
                      label: const Text('All Levels (9)'),
                      selected: _selectedLevel == null,
                      onSelected: (_) => setState(() => _selectedLevel = null),
                    ),
                    ChoiceChip(
                      key: const ValueKey('level_filter_beginner'),
                      label: const Text('Beginner (3)'),
                      selected: _selectedLevel == LearningLevel.beginner,
                      onSelected: (_) => setState(
                        () => _selectedLevel = LearningLevel.beginner,
                      ),
                    ),
                    ChoiceChip(
                      key: const ValueKey('level_filter_intermediate'),
                      label: const Text('Intermediate (3)'),
                      selected: _selectedLevel == LearningLevel.intermediate,
                      onSelected: (_) => setState(
                        () => _selectedLevel = LearningLevel.intermediate,
                      ),
                    ),
                    ChoiceChip(
                      key: const ValueKey('level_filter_advanced'),
                      label: const Text('Advanced (3)'),
                      selected: _selectedLevel == LearningLevel.advanced,
                      onSelected: (_) => setState(
                        () => _selectedLevel = LearningLevel.advanced,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Tier Sections & Lesson Cards
              for (final module in visibleModules) ...[
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusChip(
                            label: module.levelLabel,
                            tone: _toneForLevel(module.level),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              module.title,
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(module.subtitle, style: textTheme.bodyMedium),
                      const SizedBox(height: 12),
                      ResponsiveGrid(
                        mobileColumns: 1,
                        tabletColumns: 2,
                        desktopColumns: 3,
                        children: [
                          for (final lesson in module.lessons)
                            _LessonCard(
                              lesson: lesson,
                              levelLabel: module.levelLabel,
                              levelTone: _toneForLevel(module.level),
                              completed: appState.isLessonCompleted(lesson.id),
                              onToggleComplete: () =>
                                  appState.toggleLessonCompletion(lesson.id),
                              onOpenLesson: () => _openLessonReader(lesson),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.levelLabel,
    required this.levelTone,
    required this.completed,
    required this.onToggleComplete,
    required this.onOpenLesson,
  });

  final LearningLesson lesson;
  final String levelLabel;
  final StatusTone levelTone;
  final bool completed;
  final VoidCallback onToggleComplete;
  final VoidCallback onOpenLesson;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SectionCard(
      onTap: onOpenLesson,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(label: levelLabel, tone: levelTone),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${lesson.durationMinutes} min',
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                key: ValueKey('toggle_lesson_${lesson.id}'),
                tooltip:
                    completed ? 'Mark as incomplete' : 'Mark lesson complete',
                icon: Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: completed
                      ? LicensiaTheme.success
                      : colors.onSurfaceVariant,
                ),
                onPressed: onToggleComplete,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ConceptIllustration(type: lesson.illustrationType),
          const SizedBox(height: 12),
          Text(
            lesson.title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            lesson.summary,
            style: textTheme.bodySmall?.copyWith(color: colors.onSurface),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${lesson.practicalExampleTitle}: ${lesson.practicalExample}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(color: colors.onSurface),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: ValueKey('open_lesson_${lesson.id}'),
              onPressed: onOpenLesson,
              icon: const Icon(Icons.menu_book_rounded, size: 17),
              label: Text(completed ? 'Review Lesson' : 'Start Lesson'),
            ),
          ),
        ],
      ),
    );
  }
}
