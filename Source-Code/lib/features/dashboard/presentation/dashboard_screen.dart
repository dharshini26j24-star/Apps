import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/language_switcher.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/notifications_dialog.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_metric_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/voice_navigation_sheet.dart';
import '../../creative_commons/data/cc_license_guides.dart';
import '../../profile/data/user_profile.dart';
import '../../profile/presentation/profile_avatar.dart';
import '../data/dashboard_content.dart';
import 'quick_quiz_dialog.dart';

/// Dynamic, interactive LICENSIA dashboard containing:
/// - Progress tracking & live metrics
/// - Daily legal tips carousel
/// - Interactive learning categories
/// - Popular topics with live bookmarking
/// - Creative Commons license reference hub
/// - Interactive quizzes synced with Quiz History
/// - Quick navigation shortcuts
class LicensiaDashboardScreen extends StatefulWidget {
  const LicensiaDashboardScreen({super.key});

  @override
  State<LicensiaDashboardScreen> createState() =>
      _LicensiaDashboardScreenState();
}

class _LicensiaDashboardScreenState extends State<LicensiaDashboardScreen> {
  String _selectedCategoryId = 'all';
  int _tipIndex = 0;

  void _nextTip() {
    setState(() {
      _tipIndex = (_tipIndex + 1) % DashboardContent.dailyTips.length;
    });
  }

  void _previousTip() {
    setState(() {
      _tipIndex = (_tipIndex - 1 + DashboardContent.dailyTips.length) %
          DashboardContent.dailyTips.length;
    });
  }

  Future<void> _launchQuiz(DashboardQuiz quiz) async {
    final appState = AppStateScope.of(context);
    final score = await showDialog<int>(
      context: context,
      builder: (_) => QuickQuizDialog(quiz: quiz),
    );
    if (score == null || !mounted) return;

    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    await appState.recordQuizResult(
      QuizHistoryEntry(
        id: 'quiz_${now.millisecondsSinceEpoch}',
        topicTitle: quiz.title,
        score: score,
        totalQuestions: quiz.questions.length,
        completedAt: dateStr,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final appState = AppStateScope.of(context);
    final s = AppStrings.of(context);
    final profile = appState.userProfile;
    final progress = profile.learningProgress;
    final currentTip = DashboardContent.dailyTips[_tipIndex];

    final filteredTopics = _selectedCategoryId == 'all'
        ? DashboardContent.popularTopics
        : DashboardContent.popularTopics
            .where((t) => t.categoryId == _selectedCategoryId)
            .toList();

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: ListView(
            padding: ResponsiveLayout.pagePadding(context),
            children: [
              // 1. Header
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 280),
                child: PageHeader(
                  title: AppConfig.appName,
                  subtitle:
                      '${appState.workspaceName} • ${AppConfig.appTagline}',
                  showLayoutBadge: true,
                  trailing: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      const LanguageSwitcher(compact: true),
                      Semantics(
                        button: true,
                        label: 'Voice Navigation',
                        child: IconButton(
                          key: const ValueKey('dashboard_voice_nav_btn'),
                          tooltip: 'Voice Navigation',
                          icon: const Icon(Icons.mic_outlined),
                          onPressed: () => showVoiceNavigationDialog(context),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('dashboard_notifications_btn'),
                        tooltip: s.btnNotifications,
                        icon: const Icon(Icons.notifications_outlined),
                        onPressed: () =>
                            showLocalizedNotificationsDialog(context),
                      ),
                      InkWell(
                        key: const ValueKey('dashboard_profile_btn'),
                        onTap: () => context.push(AppRoutes.profile),
                        borderRadius: BorderRadius.circular(999),
                        child: ProfileAvatar(profile: profile, radius: 20),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 2. Hero Banner + Quick Navigation CTA
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 360),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LicensiaTheme.heroGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color:
                            LicensiaTheme.primaryBlue.withValues(alpha: 0.24),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.welcomeBack(profile.name),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.dashboardHeroTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => context.go(AppRoutes.licenses),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: LicensiaTheme.deepBlue,
                            ),
                            icon: const Icon(Icons.verified_user_rounded),
                            label: Text(s.btnExploreLicenses),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.go(AppRoutes.applications),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                            ),
                            icon: const Icon(Icons.assignment_outlined),
                            label: Text(s.navApplications),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.push(AppRoutes.profile),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                            ),
                            icon: const Icon(Icons.person_outline_rounded),
                            label: Text(s.btnMyProfile),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 3. Progress Tracking & Live Metrics
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 420),
                child: ResponsiveGrid(
                  mobileColumns: 1,
                  tabletColumns: 2,
                  desktopColumns: 4,
                  children: [
                    StatMetricCard(
                      label: 'Active Licenses',
                      value: '18',
                      subtitle: 'All credentials verified',
                      icon: Icons.verified_user_rounded,
                      badgeLabel: 'Healthy',
                      badgeTone: StatusTone.success,
                      onTap: () => context.go(AppRoutes.licenses),
                    ),
                    StatMetricCard(
                      label: 'Learning Progress',
                      value: '${progress.completionPercent}%',
                      subtitle:
                          '${progress.completedModules}/${progress.totalModules} modules • ${progress.streakDays}d streak',
                      icon: Icons.school_rounded,
                      badgeLabel: 'On Track',
                      badgeTone: StatusTone.info,
                      onTap: () => context.push(AppRoutes.profile),
                    ),
                    StatMetricCard(
                      label: 'Quizzes Completed',
                      value: '${profile.quizHistory.length}',
                      subtitle: 'Saved to quiz history',
                      icon: Icons.quiz_rounded,
                      badgeLabel: 'Active',
                      badgeTone: StatusTone.success,
                      onTap: () => context.push(AppRoutes.quizzes),
                    ),
                    StatMetricCard(
                      label: 'Saved Bookmarks',
                      value: '${profile.bookmarks.length}',
                      subtitle:
                          '${profile.favoriteLessonIds.length} favs • ${profile.personalNotes.length} notes',
                      icon: Icons.bookmarks_rounded,
                      badgeLabel: 'Synced',
                      badgeTone: StatusTone.info,
                      onTap: () => context.push(AppRoutes.saved),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 4. Progress Tracking Bar + Daily Legal Tips
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 480),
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
                              Icon(Icons.lightbulb_rounded,
                                  color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  s.sectionDailyTip,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          StatusChip(
                            label: currentTip.tag,
                            tone: StatusTone.info,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            currentTip.title,
                            key: const ValueKey('daily_tip_title'),
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(currentTip.body, style: textTheme.bodyMedium),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tip ${_tipIndex + 1} of ${DashboardContent.dailyTips.length}',
                                style: textTheme.labelMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    key: const ValueKey('prev_tip_btn'),
                                    tooltip: 'Previous tip',
                                    icon: const Icon(Icons.chevron_left_rounded),
                                    onPressed: _previousTip,
                                  ),
                                  IconButton(
                                    key: const ValueKey('next_tip_btn'),
                                    tooltip: 'Next tip',
                                    icon:
                                        const Icon(Icons.chevron_right_rounded),
                                    onPressed: _nextTip,
                                  ),
                                ],
                              ),
                            ],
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
                              Icon(Icons.track_changes_rounded,
                                  color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  s.sectionProgressTracking,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              StatusChip(
                                label: '${progress.completionPercent}%',
                                tone: StatusTone.success,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress.completionRate,
                              minHeight: 10,
                              backgroundColor: colors.primaryContainer,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${progress.completedModules} of ${progress.totalModules} core licensing modules completed • ${progress.hoursLearned.toStringAsFixed(1)} hrs logged.',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              LicensiaButton(
                                label: 'View Profile',
                                icon: Icons.person_rounded,
                                variant: LicensiaButtonVariant.secondary,
                                onPressed: () =>
                                    context.push(AppRoutes.profile),
                              ),
                              LicensiaButton(
                                label: 'Compliance',
                                icon: Icons.gavel_rounded,
                                variant: LicensiaButtonVariant.outline,
                                onPressed: () =>
                                    context.go(AppRoutes.compliance),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 5. Learning Categories + Filtered Popular Topics
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.sectionLearningCategories,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Filter popular legal awareness topics by category.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final cat in DashboardContent.categories)
                          ChoiceChip(
                            key: ValueKey('category_chip_${cat.id}'),
                            avatar: Icon(cat.icon, size: 17),
                            label: Text('${cat.name} (${cat.lessonCount})'),
                            selected: _selectedCategoryId == cat.id,
                            onSelected: (_) =>
                                setState(() => _selectedCategoryId = cat.id),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      s.sectionPopularTopics,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ResponsiveGrid(
                      mobileColumns: 1,
                      tabletColumns: 2,
                      desktopColumns: 2,
                      children: [
                        for (final topic in filteredTopics)
                          _PopularTopicCard(
                            topic: topic,
                            isBookmarked: appState.isBookmarked(topic.id),
                            onToggleBookmark: () {
                              appState.toggleBookmark(
                                BookmarkItem(
                                  id: topic.id,
                                  title: topic.title,
                                  category: topic.categoryLabel,
                                  routePath: topic.routePath,
                                  savedAt: '2026-12-29',
                                ),
                              );
                            },
                            onOpen: () => context.go(topic.routePath),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 6. Creative Commons Information Hub
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 580),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Text(
                          s.sectionCcInfo,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        LicensiaButton(
                          key: const ValueKey('dashboard_cc_compare_btn'),
                          label: s.btnCompareAll6,
                          icon: Icons.compare_arrows_rounded,
                          variant: LicensiaButtonVariant.secondary,
                          onPressed: () => context.push(AppRoutes.ccCompare),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap any Creative Commons license to review attribution, commercial, and derivative permissions.',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    ResponsiveGrid(
                      mobileColumns: 1,
                      tabletColumns: 2,
                      desktopColumns: 3,
                      children: [
                        for (final cc
                            in DashboardContent.creativeCommonsLicenses)
                          SectionCard(
                            onTap: () => context.push(
                              '/cc/${CcLicenseGuides.slugForCode(cc.code)}',
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.primaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        cc.code,
                                        style: textTheme.labelLarge?.copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        cc.title,
                                        style: textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  cc.summary,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    StatusChip(
                                      label: cc.allowsCommercial
                                          ? 'Commercial'
                                          : 'Non-Commercial',
                                      tone: cc.allowsCommercial
                                          ? StatusTone.success
                                          : StatusTone.warning,
                                    ),
                                    StatusChip(
                                      label: cc.allowsDerivatives
                                          ? 'Remixable'
                                          : 'No Derivatives',
                                      tone: cc.allowsDerivatives
                                          ? StatusTone.info
                                          : StatusTone.danger,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 7. Interactive Quizzes & Quick Navigation
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 620),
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
                              Icon(Icons.quiz_rounded, color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  s.sectionInteractiveQuizzes,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                key: const ValueKey('dashboard_quiz_center_btn'),
                                onPressed: () =>
                                    context.push(AppRoutes.quizzes),
                                icon: const Icon(Icons.open_in_new_rounded,
                                    size: 16),
                                label: Text(s.btnQuizCenter),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          for (var i = 0;
                              i < DashboardContent.quizzes.length;
                              i++) ...[
                            _QuizTile(
                              quiz: DashboardContent.quizzes[i],
                              onStart: () =>
                                  _launchQuiz(DashboardContent.quizzes[i]),
                            ),
                            if (i < DashboardContent.quizzes.length - 1)
                              const Divider(height: 18),
                          ],
                        ],
                      ),
                    ),
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.bolt_rounded, color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  s.sectionQuickNavigation,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              LicensiaButton(
                                label: s.navLicenses,
                                icon: Icons.verified_user_outlined,
                                onPressed: () =>
                                    context.go(AppRoutes.licenses),
                              ),
                              LicensiaButton(
                                label: s.navApplications,
                                icon: Icons.assignment_outlined,
                                variant: LicensiaButtonVariant.secondary,
                                onPressed: () =>
                                    context.go(AppRoutes.applications),
                              ),
                              LicensiaButton(
                                label: s.navCompliance,
                                icon: Icons.gavel_outlined,
                                variant: LicensiaButtonVariant.outline,
                                onPressed: () =>
                                    context.go(AppRoutes.compliance),
                              ),
                              LicensiaButton(
                                label: s.btnQuizCenter,
                                icon: Icons.quiz_outlined,
                                variant: LicensiaButtonVariant.outline,
                                onPressed: () =>
                                    context.push(AppRoutes.quizzes),
                              ),
                              LicensiaButton(
                                key: const ValueKey('dashboard_assessment_btn'),
                                label: s.btnAssessment,
                                icon: Icons.trending_up_rounded,
                                variant: LicensiaButtonVariant.outline,
                                onPressed: () =>
                                    context.push(AppRoutes.assessment),
                              ),
                              LicensiaButton(
                                key: const ValueKey(
                                  'dashboard_recommendations_btn',
                                ),
                                label: s.btnRecommendations,
                                icon: Icons.auto_awesome_rounded,
                                variant: LicensiaButtonVariant.secondary,
                                onPressed: () =>
                                    context.push(AppRoutes.recommendations),
                              ),
                              LicensiaButton(
                                key: const ValueKey(
                                  'dashboard_knowledge_btn',
                                ),
                                label: s.btnKnowledgeCentre,
                                icon: Icons.search_rounded,
                                variant: LicensiaButtonVariant.secondary,
                                onPressed: () =>
                                    context.push(AppRoutes.knowledge),
                              ),
                              LicensiaButton(
                                key: const ValueKey('dashboard_saved_btn'),
                                label: 'Saved & Notes',
                                icon: Icons.bookmarks_outlined,
                                variant: LicensiaButtonVariant.secondary,
                                onPressed: () => context.push(AppRoutes.saved),
                              ),
                              LicensiaButton(
                                key: const ValueKey('dashboard_reminders_btn'),
                                label: 'Reminders & Alerts',
                                icon: Icons.notifications_active_outlined,
                                variant: LicensiaButtonVariant.secondary,
                                onPressed: () =>
                                    context.push(AppRoutes.notifications),
                              ),
                              LicensiaButton(
                                key: const ValueKey('dashboard_reports_btn'),
                                label: 'Progress Reports',
                                icon: Icons.insights_rounded,
                                variant: LicensiaButtonVariant.secondary,
                                onPressed: () =>
                                    context.push(AppRoutes.reports),
                              ),
                              LicensiaButton(
                                label: s.btnMyProfile,
                                icon: Icons.person_outline_rounded,
                                variant: LicensiaButtonVariant.outline,
                                onPressed: () =>
                                    context.push(AppRoutes.profile),
                              ),
                              LicensiaButton(
                                label: s.navSettings,
                                icon: Icons.tune_rounded,
                                variant: LicensiaButtonVariant.outline,
                                onPressed: () =>
                                    context.go(AppRoutes.settings),
                              ),
                            ],
                          ),
                        ],
                      ),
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

class _PopularTopicCard extends StatelessWidget {
  const _PopularTopicCard({
    required this.topic,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onOpen,
  });

  final PopularTopic topic;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return SectionCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(label: topic.categoryLabel, tone: StatusTone.info),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${topic.readMinutes} min read',
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                key: ValueKey('bookmark_topic_${topic.id}'),
                tooltip: isBookmarked ? 'Remove bookmark' : 'Save bookmark',
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isBookmarked ? colors.primary : colors.onSurfaceVariant,
                ),
                onPressed: onToggleBookmark,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            topic.title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(topic.summary, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _QuizTile extends StatelessWidget {
  const _QuizTile({required this.quiz, required this.onStart});

  final DashboardQuiz quiz;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                quiz.title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${quiz.questions.length} questions • ${quiz.difficulty}',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        LicensiaButton(
          key: ValueKey('start_quiz_${quiz.id}'),
          label: 'Take Quiz',
          icon: Icons.play_arrow_rounded,
          variant: LicensiaButtonVariant.secondary,
          onPressed: onStart,
        ),
      ],
    );
  }
}
