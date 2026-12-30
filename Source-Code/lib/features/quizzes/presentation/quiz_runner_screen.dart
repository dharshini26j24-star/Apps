import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_content.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/speak_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../profile/data/user_profile.dart';
import '../../recommendations/data/recommendation_engine.dart';
import '../data/quiz_bank.dart';

/// Full-page interactive Quiz Runner supporting Multiple-Choice, True/False,
/// and Scenario-Based questions with automatic scoring, instant explanations,
/// complete answer review, and persistent Quiz History saving.
class QuizRunnerScreen extends StatefulWidget {
  const QuizRunnerScreen({
    super.key,
    required this.quizId,
  });

  final String quizId;

  @override
  State<QuizRunnerScreen> createState() => _QuizRunnerScreenState();
}

class _QuizRunnerScreenState extends State<QuizRunnerScreen> {
  late QuizPack _pack;
  bool _packLoaded = false;
  int _currentIndex = 0;
  final Map<int, int> _selectedAnswers = <int, int>{};
  bool _completed = false;
  bool _savedToHistory = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_packLoaded) {
      if (widget.quizId == 'recommended_practice') {
        final appState = AppStateScope.of(context);
        final plan = RecommendationEngine.generate(appState.userProfile);
        _pack = QuizPack(
          id: 'recommended_practice',
          title: 'Personalized Practice Quiz',
          description:
              'Targeted questions selected from your missed answers and study plan.',
          difficulty: 'Adaptive',
          category: 'Recommended',
          questions: plan.practiceQuestions.map((e) => e.question).toList(),
        );
      } else {
        _pack = QuizBank.byId(widget.quizId);
      }
      _packLoaded = true;
    }
  }

  int get _score {
    var count = 0;
    for (var i = 0; i < _pack.questions.length; i++) {
      if (_selectedAnswers[i] == _pack.questions[i].correctIndex) {
        count++;
      }
    }
    return count;
  }

  void _selectAnswer(int optionIndex) {
    if (_selectedAnswers.containsKey(_currentIndex)) return;
    setState(() {
      _selectedAnswers[_currentIndex] = optionIndex;
    });
  }

  Future<void> _goNext() async {
    if (_currentIndex + 1 < _pack.questions.length) {
      setState(() => _currentIndex++);
      return;
    }

    setState(() => _completed = true);
    if (!_savedToHistory) {
      _savedToHistory = true;
      final appState = AppStateScope.of(context);
      final now = DateTime.now();
      final dateStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      await appState.recordQuizResult(
        QuizHistoryEntry(
          id: 'quiz_${now.millisecondsSinceEpoch}',
          topicTitle: _pack.title,
          score: _score,
          totalQuestions: _pack.questions.length,
          completedAt: dateStr,
        ),
      );
      final missedIds = <String>[];
      final masteredIds = <String>[];
      for (var i = 0; i < _pack.questions.length; i++) {
        final q = _pack.questions[i];
        if (_selectedAnswers[i] == q.correctIndex) {
          masteredIds.add(q.id);
        } else {
          missedIds.add(q.id);
        }
      }
      await appState.recordQuestionOutcomes(
        missedIds: missedIds,
        masteredIds: masteredIds,
      );
      if (mounted) {
        final s = AppStrings.of(context);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(s.notifQuizSaved),
              duration: const Duration(seconds: 2),
            ),
          );
      }
    }
  }

  void _retakeQuiz() {
    setState(() {
      _currentIndex = 0;
      _selectedAnswers.clear();
      _completed = false;
      _savedToHistory = false;
    });
  }

  StatusTone _toneForType(QuizQuestionType type) {
    switch (type) {
      case QuizQuestionType.multipleChoice:
        return StatusTone.info;
      case QuizQuestionType.trueFalse:
        return StatusTone.success;
      case QuizQuestionType.scenarioBased:
        return StatusTone.warning;
    }
  }

  String _localizedTypeLabel(QuizQuestionType type, AppStrings s) {
    switch (type) {
      case QuizQuestionType.multipleChoice:
        return s.quizTypeMcq;
      case QuizQuestionType.trueFalse:
        return s.quizTypeTf;
      case QuizQuestionType.scenarioBased:
        return s.quizTypeScenario;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final lang = AppStateScope.of(context).language;
    final s = AppStrings.forLanguage(lang);
    final total = _pack.questions.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: s.btnBackToQuizCenter,
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.quizzes);
            }
          },
        ),
        title: Text(LocalizedContent.quizPackTitle(_pack, lang)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: _completed
                ? _buildResultsAndReview(
                    context, textTheme, colors, total, lang, s)
                : _buildQuestionView(
                    context, textTheme, colors, total, lang, s),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionView(
    BuildContext context,
    TextTheme textTheme,
    ColorScheme colors,
    int total,
    AppLanguage lang,
    AppStrings s,
  ) {
    final question = _pack.questions[_currentIndex];
    final selected = _selectedAnswers[_currentIndex];
    final hasAnswered = selected != null;
    final isCorrect = selected == question.correctIndex;
    final scenario = LocalizedContent.questionScenario(question, lang);
    final options = LocalizedContent.questionOptions(question, lang);

    return ListView(
      padding: ResponsiveLayout.pagePadding(context),
      children: [
        // Progress header
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              s.quizQuestionProgress(_currentIndex + 1, total),
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                StatusChip(
                  label: _localizedTypeLabel(question.type, s),
                  tone: _toneForType(question.type),
                ),
                StatusChip(
                  label: 'Score: $_score',
                  tone: StatusTone.info,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (_currentIndex + 1) / total,
            minHeight: 8,
            backgroundColor: colors.primaryContainer,
          ),
        ),
        const SizedBox(height: 18),

        // Question card
        AnimatedFadeSlide(
          key: ValueKey<String>(question.id),
          duration: const Duration(milliseconds: 260),
          child: SectionCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (scenario != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.cases_outlined,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            scenario,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        LocalizedContent.questionPrompt(question, lang),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SpeakButton(
                      key: const ValueKey('runner_speak_btn'),
                      compact: true,
                      text:
                          '${scenario ?? ''} ${LocalizedContent.questionPrompt(question, lang)}',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                for (var i = 0; i < options.length; i++) ...[
                  _OptionTile(
                    key: ValueKey('runner_option_$i'),
                    label: options[i],
                    index: i,
                    selected: selected == i,
                    hasAnswered: hasAnswered,
                    isCorrectOption: i == question.correctIndex,
                    onTap: () => _selectAnswer(i),
                  ),
                  if (i < options.length - 1) const SizedBox(height: 10),
                ],
                if (hasAnswered) ...[
                  const SizedBox(height: 18),
                  Container(
                    key: const ValueKey('runner_explanation_box'),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: (isCorrect
                              ? LicensiaTheme.success
                              : LicensiaTheme.danger)
                          .withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (isCorrect
                                ? LicensiaTheme.success
                                : LicensiaTheme.danger)
                            .withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isCorrect
                                  ? Icons.check_circle_rounded
                                  : Icons.info_rounded,
                              size: 18,
                              color: isCorrect
                                  ? LicensiaTheme.success
                                  : LicensiaTheme.danger,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isCorrect
                                  ? s.quizCorrectExplanation
                                  : s.quizExplanation,
                              style: textTheme.labelLarge?.copyWith(
                                color: isCorrect
                                    ? LicensiaTheme.success
                                    : LicensiaTheme.danger,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          LocalizedContent.questionExplanation(question, lang),
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerRight,
                    child: LicensiaButton(
                      key: const ValueKey('runner_next_btn'),
                      label: _currentIndex + 1 < total
                          ? s.btnNextQuestion
                          : s.btnViewScoreReview,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: _goNext,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsAndReview(
    BuildContext context,
    TextTheme textTheme,
    ColorScheme colors,
    int total,
    AppLanguage lang,
    AppStrings s,
  ) {
    final percent = total <= 0 ? 0 : ((_score / total) * 100).round();
    final passed = percent >= 60;

    return ListView(
      padding: ResponsiveLayout.pagePadding(context),
      children: [
        // Score Summary Banner
        AnimatedFadeSlide(
          child: Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              gradient: LicensiaTheme.heroGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusChip(
                  label: passed
                      ? 'Passed • Saved to History'
                      : 'Review Recommended',
                  tone: passed ? StatusTone.success : StatusTone.warning,
                  icon: passed
                      ? Icons.emoji_events_rounded
                      : Icons.menu_book_rounded,
                ),
                const SizedBox(height: 14),
                Text(
                  s.quizFinalScore(_score, total, percent),
                  key: const ValueKey('runner_final_score'),
                  style: textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.notifQuizSaved,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      key: const ValueKey('runner_retake_btn'),
                      onPressed: _retakeQuiz,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: LicensiaTheme.deepBlue,
                      ),
                      icon: const Icon(Icons.replay_rounded),
                      label: Text(s.btnRetakeQuiz),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('runner_back_center_btn'),
                      onPressed: () => context.go(AppRoutes.quizzes),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                      ),
                      icon: const Icon(Icons.history_rounded),
                      label: Text(s.btnBackToQuizCenter),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Answer Review Section
        Text(
          s.quizAnswerReview,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < _pack.questions.length; i++) ...[
          _AnswerReviewCard(
            index: i,
            question: _pack.questions[i],
            selectedIndex: _selectedAnswers[i],
            language: lang,
            strings: s,
          ),
          if (i < _pack.questions.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.label,
    required this.index,
    required this.selected,
    required this.hasAnswered,
    required this.isCorrectOption,
    required this.onTap,
  });

  final String label;
  final int index;
  final bool selected;
  final bool hasAnswered;
  final bool isCorrectOption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Color borderColor = colors.outlineVariant;
    Color bgColor = colors.surface;
    IconData leadingIcon = Icons.radio_button_unchecked_rounded;
    Color iconColor = colors.onSurfaceVariant;

    if (hasAnswered) {
      if (isCorrectOption) {
        borderColor = LicensiaTheme.success;
        bgColor = LicensiaTheme.success.withValues(alpha: 0.10);
        leadingIcon = Icons.check_circle_rounded;
        iconColor = LicensiaTheme.success;
      } else if (selected) {
        borderColor = LicensiaTheme.danger;
        bgColor = LicensiaTheme.danger.withValues(alpha: 0.10);
        leadingIcon = Icons.cancel_rounded;
        iconColor = LicensiaTheme.danger;
      }
    } else if (selected) {
      borderColor = colors.primary;
      bgColor = colors.primaryContainer;
      leadingIcon = Icons.radio_button_checked_rounded;
      iconColor = colors.primary;
    }

    return InkWell(
      onTap: hasAnswered ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: (selected || (hasAnswered && isCorrectOption)) ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(leadingIcon, size: 20, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnswerReviewCard extends StatelessWidget {
  const _AnswerReviewCard({
    required this.index,
    required this.question,
    required this.selectedIndex,
    required this.language,
    required this.strings,
  });

  final int index;
  final QuizQuestionItem question;
  final int? selectedIndex;
  final AppLanguage language;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final isCorrect = selectedIndex == question.correctIndex;
    final options = LocalizedContent.questionOptions(question, language);
    final yourAnswer =
        selectedIndex != null ? options[selectedIndex!] : 'Not answered';
    final correctAnswer = options[question.correctIndex];

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(
                label: 'Q${index + 1} • ${question.type.label}',
                tone: StatusTone.info,
              ),
              const SizedBox(width: 8),
              StatusChip(
                label: isCorrect ? 'Correct' : 'Incorrect',
                tone: isCorrect ? StatusTone.success : StatusTone.danger,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            LocalizedContent.questionPrompt(question, language),
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Your answer: $yourAnswer',
            style: textTheme.bodySmall?.copyWith(
              color: isCorrect ? LicensiaTheme.success : LicensiaTheme.danger,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!isCorrect) ...[
            const SizedBox(height: 2),
            Text(
              'Correct answer: $correctAnswer',
              style: textTheme.bodySmall?.copyWith(
                color: LicensiaTheme.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            '${strings.quizExplanation}: ${LocalizedContent.questionExplanation(question, language)}',
            style: textTheme.bodySmall?.copyWith(color: colors.onSurface),
          ),
        ],
      ),
    );
  }
}
