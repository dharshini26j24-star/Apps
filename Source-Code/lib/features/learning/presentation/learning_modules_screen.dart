import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_content.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/speak_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../licenses/presentation/concept_illustration.dart';
import '../data/learning_modules_data.dart';

/// Interactive Beginner, Intermediate, and Advanced learning modules with
/// English/Tamil lessons, visual illustrations, examples, and saved progress.
class LearningModulesScreen extends StatefulWidget {
  const LearningModulesScreen({super.key});

  @override
  State<LearningModulesScreen> createState() => _LearningModulesScreenState();
}

class _LearningModulesScreenState extends State<LearningModulesScreen> {
  LearningLevel? _selectedLevel;
  bool _offlineOnly = false;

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

  String _labelForLevel(LearningLevel level, AppStrings s) {
    switch (level) {
      case LearningLevel.beginner:
        return s.levelBeginner;
      case LearningLevel.intermediate:
        return s.levelIntermediate;
      case LearningLevel.advanced:
        return s.levelAdvanced;
    }
  }

  Future<void> _toggleLessonWithNotification(LearningLesson lesson) async {
    final appState = AppStateScope.of(context);
    final wasCompleted = appState.isLessonCompleted(lesson.id);
    await appState.toggleLessonCompletion(lesson.id);
    if (!mounted) return;
    final s = AppStrings.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasCompleted ? s.notifLessonUnchecked : s.notifLessonCompleted,
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _toggleDownload(LearningLesson lesson) async {
    final appState = AppStateScope.of(context);
    final downloaded = appState.isLessonDownloaded(lesson.id);
    if (downloaded) {
      await appState.removeDownloadedLesson(lesson.id);
    } else {
      await appState.downloadLessonForOffline(lesson);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            downloaded
                ? 'Removed "${lesson.title}" from offline storage.'
                : 'Downloaded "${lesson.title}" for offline reading.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _downloadAll() async {
    final appState = AppStateScope.of(context);
    await appState.downloadAllLessonsForOffline();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('All 9 lessons downloaded for offline reading.'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  Future<void> _syncNow() async {
    final appState = AppStateScope.of(context);
    final ok = await appState.syncNow();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Learning progress and quiz results synchronized.'
                : 'Currently offline — changes will auto-sync when internet returns.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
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
            final lang = appState.language;
            final s = AppStrings.forLanguage(lang);
            final completed = appState.isLessonCompleted(lesson.id);
            final keyPoints = LocalizedContent.lessonKeyPoints(lesson, lang);

            return AlertDialog(
              title: Row(
                children: [
                  Expanded(
                    child: Text(LocalizedContent.lessonTitle(lesson, lang)),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(
                    label: _labelForLevel(lesson.level, s),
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
                      Text(
                        LocalizedContent.lessonSummary(lesson, lang),
                        style: textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        s.keyTakeaways,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final point in keyPoints)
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
                              LocalizedContent.lessonExampleTitle(lesson, lang),
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              LocalizedContent.lessonExample(lesson, lang),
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
                SpeakButton(
                  key: ValueKey('reader_speak_${lesson.id}'),
                  text:
                      '${LocalizedContent.lessonTitle(lesson, lang)}. ${LocalizedContent.lessonSummary(lesson, lang)}. ${LocalizedContent.lessonExample(lesson, lang)}',
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(s.btnClose),
                ),
                LicensiaButton(
                  key: ValueKey('reader_complete_${lesson.id}'),
                  label: completed ? s.btnCompleted : s.btnMarkComplete,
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
    final lang = appState.language;
    final s = AppStrings.forLanguage(lang);
    final progress = appState.userProfile.learningProgress;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final sync = appState.syncStatus;
    final downloadedCount = appState.downloadedLessonCount;

    final visibleModules = (_selectedLevel == null
            ? LearningModulesData.modules
            : LearningModulesData.modules
                .where((m) => m.level == _selectedLevel))
        .map((m) {
          if (!_offlineOnly) return m;
          final filteredLessons = m.lessons
              .where((l) => appState.isLessonDownloaded(l.id))
              .toList();
          return LearningModule(
            id: m.id,
            level: m.level,
            title: m.title,
            subtitle: m.subtitle,
            lessons: filteredLessons,
          );
        })
        .where((m) => m.lessons.isNotEmpty)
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
                  title: s.learningModulesTitle,
                  subtitle: s.learningModulesSubtitle,
                  trailing: StatusChip(
                    key: const ValueKey('modules_progress_chip'),
                    label:
                        '${progress.completedLessonIds.length}/${LearningModulesData.totalLessonCount} ${s.btnCompleted}',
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
                              s.curriculumProgressTitle,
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
                                  '${_labelForLevel(module.level, s)}: ${module.lessons.where((l) => appState.isLessonCompleted(l.id)).length}/${module.lessons.length}',
                              tone: _toneForLevel(module.level),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Offline Downloads & Firebase Cloud Sync Bar
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 380),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            sync.isOnline
                                ? Icons.cloud_done_rounded
                                : Icons.cloud_off_rounded,
                            color: sync.isOnline
                                ? LicensiaTheme.success
                                : LicensiaTheme.warning,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Offline Reading & Cloud Sync',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          StatusChip(
                            key: const ValueKey('offline_downloaded_chip'),
                            label:
                                '$downloadedCount/${LearningModulesData.totalLessonCount} Offline Ready',
                            tone: downloadedCount > 0
                                ? StatusTone.success
                                : StatusTone.info,
                            icon: Icons.download_done_rounded,
                          ),
                          StatusChip(
                            key: const ValueKey('sync_status_chip'),
                            label: !sync.isOnline
                                ? 'Offline (${sync.pendingChanges} Queued)'
                                : sync.pendingChanges > 0
                                    ? '${sync.pendingChanges} Pending Sync'
                                    : 'Synced',
                            tone: !sync.isOnline
                                ? StatusTone.warning
                                : StatusTone.success,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${sync.backendLabel}'
                        '${sync.lastSyncedAt != null ? ' • Last synced: ${sync.lastSyncedAt}' : ' • Auto-syncs progress & quizzes on reconnect'}',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          LicensiaButton(
                            key: const ValueKey('download_all_lessons_btn'),
                            label: 'Download All Offline',
                            icon: Icons.download_for_offline_rounded,
                            variant: LicensiaButtonVariant.secondary,
                            onPressed: _downloadAll,
                          ),
                          LicensiaButton(
                            key: const ValueKey('sync_now_btn'),
                            label: sync.isSyncing ? 'Syncing...' : 'Sync Now',
                            icon: Icons.sync_rounded,
                            variant: LicensiaButtonVariant.outline,
                            isLoading: sync.isSyncing,
                            onPressed: _syncNow,
                          ),
                          FilterChip(
                            key: const ValueKey('filter_offline_only_chip'),
                            avatar: const Icon(
                              Icons.offline_pin_outlined,
                              size: 16,
                            ),
                            label: const Text('Offline Only'),
                            selected: _offlineOnly,
                            onSelected: (v) =>
                                setState(() => _offlineOnly = v),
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
                      label: Text(s.levelAll),
                      selected: _selectedLevel == null,
                      onSelected: (_) => setState(() => _selectedLevel = null),
                    ),
                    ChoiceChip(
                      key: const ValueKey('level_filter_beginner'),
                      label: Text('${s.levelBeginner} (3)'),
                      selected: _selectedLevel == LearningLevel.beginner,
                      onSelected: (_) => setState(
                        () => _selectedLevel = LearningLevel.beginner,
                      ),
                    ),
                    ChoiceChip(
                      key: const ValueKey('level_filter_intermediate'),
                      label: Text('${s.levelIntermediate} (3)'),
                      selected: _selectedLevel == LearningLevel.intermediate,
                      onSelected: (_) => setState(
                        () => _selectedLevel = LearningLevel.intermediate,
                      ),
                    ),
                    ChoiceChip(
                      key: const ValueKey('level_filter_advanced'),
                      label: Text('${s.levelAdvanced} (3)'),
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
              if (visibleModules.isEmpty)
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No lessons downloaded for offline reading yet.',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tap "Download All Offline" above or download individual lessons to read without internet.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              for (final module in visibleModules) ...[
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusChip(
                            label: _labelForLevel(module.level, s),
                            tone: _toneForLevel(module.level),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              LocalizedContent.moduleTitle(module, lang),
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        LocalizedContent.moduleSubtitle(module, lang),
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      ResponsiveGrid(
                        mobileColumns: 1,
                        tabletColumns: 2,
                        desktopColumns: 3,
                        children: [
                          for (final lesson in module.lessons)
                            _LessonCard(
                              lesson: lesson,
                              language: lang,
                              strings: s,
                              levelLabel: _labelForLevel(module.level, s),
                              levelTone: _toneForLevel(module.level),
                              completed: appState.isLessonCompleted(lesson.id),
                              downloaded:
                                  appState.isLessonDownloaded(lesson.id),
                              favorite: appState.isFavoriteLesson(lesson.id),
                              onToggleComplete: () =>
                                  _toggleLessonWithNotification(lesson),
                              onToggleDownload: () => _toggleDownload(lesson),
                              onToggleFavorite: () =>
                                  appState.toggleFavoriteLesson(lesson.id),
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
    required this.language,
    required this.strings,
    required this.levelLabel,
    required this.levelTone,
    required this.completed,
    required this.downloaded,
    required this.favorite,
    required this.onToggleComplete,
    required this.onToggleDownload,
    required this.onToggleFavorite,
    required this.onOpenLesson,
  });

  final LearningLesson lesson;
  final AppLanguage language;
  final AppStrings strings;
  final String levelLabel;
  final StatusTone levelTone;
  final bool completed;
  final bool downloaded;
  final bool favorite;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleDownload;
  final VoidCallback onToggleFavorite;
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
              Flexible(
                child: StatusChip(label: levelLabel, tone: levelTone),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${lesson.durationMinutes} min',
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                key: ValueKey('fav_lesson_${lesson.id}'),
                tooltip: favorite
                    ? 'Remove from favourite lessons'
                    : 'Save as favourite lesson',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                icon: Icon(
                  favorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 20,
                  color: favorite
                      ? LicensiaTheme.danger
                      : colors.onSurfaceVariant,
                ),
                onPressed: onToggleFavorite,
              ),
              IconButton(
                key: ValueKey('download_lesson_${lesson.id}'),
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                tooltip: downloaded
                    ? 'Downloaded for offline reading'
                    : 'Download lesson for offline reading',
                icon: Icon(
                  downloaded
                      ? Icons.offline_pin_rounded
                      : Icons.download_outlined,
                  size: 20,
                  color: downloaded
                      ? LicensiaTheme.primaryBlue
                      : colors.onSurfaceVariant,
                ),
                onPressed: onToggleDownload,
              ),
              IconButton(
                key: ValueKey('toggle_lesson_${lesson.id}'),
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                tooltip:
                    completed ? strings.btnCompleted : strings.btnMarkComplete,
                icon: Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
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
            LocalizedContent.lessonTitle(lesson, language),
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            LocalizedContent.lessonSummary(lesson, language),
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
              '${LocalizedContent.lessonExampleTitle(lesson, language)}: ${LocalizedContent.lessonExample(lesson, language)}',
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
              label: Text(
                completed ? strings.btnReviewLesson : strings.btnStartLesson,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
