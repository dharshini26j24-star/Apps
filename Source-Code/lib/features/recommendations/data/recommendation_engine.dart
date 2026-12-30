import '../../assessment/data/assessment_data.dart';
import '../../learning/data/learning_modules_data.dart';
import '../../profile/data/user_profile.dart';
import '../../quizzes/data/quiz_bank.dart';

/// Urgency level for a recommended lesson or practice question.
enum RecommendationPriority { high, medium, nextStep }

/// Recommended lesson paired with a clear explanation of why it was suggested.
class LessonRecommendation {
  const LessonRecommendation({
    required this.lesson,
    required this.reason,
    required this.priority,
    required this.routePath,
  });

  final LearningLesson lesson;
  final String reason;
  final RecommendationPriority priority;
  final String routePath;
}

/// Recommended practice question paired with the diagnostic reason.
class PracticeQuestionRecommendation {
  const PracticeQuestionRecommendation({
    required this.question,
    required this.reason,
    required this.priority,
  });

  final QuizQuestionItem question;
  final String reason;
  final RecommendationPriority priority;
}

/// Complete personalized study plan produced by [RecommendationEngine].
class PersonalizedRecommendations {
  const PersonalizedRecommendations({
    required this.lessons,
    required this.practiceQuestions,
    required this.averageQuizPercent,
    required this.missedCount,
    required this.completedLessonsCount,
    required this.totalLessonsCount,
    required this.summaryHeadline,
  });

  final List<LessonRecommendation> lessons;
  final List<PracticeQuestionRecommendation> practiceQuestions;
  final int averageQuizPercent;
  final int missedCount;
  final int completedLessonsCount;
  final int totalLessonsCount;
  final String summaryHeadline;
}

/// Offline-first adaptive recommendation engine combining:
/// 1. Quiz & assessment performance
/// 2. Completed topics / lessons
/// 3. Incorrectly answered questions
abstract final class RecommendationEngine {
  /// Maps specific quiz or assessment question IDs to the exact lesson that
  /// teaches that concept.
  static const Map<String, String> _questionToLessonId = <String, String>{
    'q_cc_1': 'les_int_1',
    'q_cc_2': 'les_beg_3',
    'q_cc_3': 'les_int_1',
    'q_cr_1': 'les_int_3',
    'q_cr_2': 'les_int_3',
    'q_cr_3': 'les_int_2',
    'q_cr_4': 'les_int_3',
    'q_ec_1': 'les_adv_2',
    'q_ec_2': 'les_adv_1',
    'q_ec_3': 'les_adv_1',
    'pre_1': 'les_beg_1',
    'pre_2': 'les_beg_3',
    'pre_3': 'les_beg_2',
    'pre_4': 'les_int_3',
    'pre_5': 'les_int_1',
    'pre_6': 'les_int_1',
    'pre_7': 'les_int_2',
    'pre_8': 'les_adv_1',
    'post_1': 'les_adv_2',
    'post_2': 'les_beg_3',
    'post_3': 'les_int_3',
    'post_4': 'les_beg_2',
    'post_5': 'les_int_1',
    'post_6': 'les_int_1',
    'post_7': 'les_int_3',
    'post_8': 'les_adv_3',
  };

  /// Maps assessment domain IDs to their primary remediation lessons.
  static const Map<String, String> _domainToLessonId = <String, String>{
    'domain_copyright': 'les_beg_1',
    'domain_cc': 'les_beg_2',
    'domain_attribution': 'les_int_1',
    'domain_compliance': 'les_adv_3',
  };

  static PersonalizedRecommendations generate(UserProfile profile) {
    final completedIds = profile.learningProgress.completedLessonIds.toSet();
    final missedIds = profile.missedQuestionIds;
    final allLessons = LearningModulesData.allLessons;
    final lessonById = <String, LearningLesson>{
      for (final lesson in allLessons) lesson.id: lesson,
    };

    final quizHistory = profile.quizHistory;
    final avgQuiz = quizHistory.isEmpty
        ? 0
        : (quizHistory.map((e) => e.percentage).reduce((a, b) => a + b) /
                quizHistory.length)
            .round();

    final recommendedLessons = <LessonRecommendation>[];
    final addedLessonIds = <String>{};

    void addLesson(
      String lessonId,
      String reason,
      RecommendationPriority priority,
    ) {
      if (addedLessonIds.contains(lessonId)) return;
      final lesson = lessonById[lessonId];
      if (lesson == null) return;
      addedLessonIds.add(lessonId);
      recommendedLessons.add(
        LessonRecommendation(
          lesson: lesson,
          reason: reason,
          priority: priority,
          routePath: '/compliance',
        ),
      );
    }

    // 1. Lessons triggered directly by incorrect answers (highest priority)
    for (final qId in missedIds) {
      final mappedLessonId = _questionToLessonId[qId];
      if (mappedLessonId != null) {
        addLesson(
          mappedLessonId,
          'Addresses an incorrect answer from your recent quiz/assessment',
          RecommendationPriority.high,
        );
      }
    }

    // 2. Lessons triggered by weak Pre/Post assessment domains (< 75%)
    final assessmentComp = AssessmentComparison.compute(
      pre: profile.preAssessment,
      post: profile.postAssessment,
    );
    for (final weak in assessmentComp.areasRequiringImprovement) {
      final mappedLessonId = _domainToLessonId[weak.domain.id];
      if (mappedLessonId != null) {
        addLesson(
          mappedLessonId,
          'Boosts ${weak.domain.label} (${weak.latestPercent}% in assessment)',
          RecommendationPriority.high,
        );
      }
    }

    // 3. Lessons triggered by lower quiz history scores (< 75%)
    for (final entry in quizHistory) {
      if (entry.percentage < 75) {
        final lower = entry.topicTitle.toLowerCase();
        if (lower.contains('compliance') || lower.contains('audit')) {
          addLesson(
            'les_adv_3',
            'Reinforces "${entry.topicTitle}" (${entry.percentage}%)',
            RecommendationPriority.medium,
          );
        } else if (lower.contains('commercial') || lower.contains('remix')) {
          addLesson(
            'les_int_2',
            'Reinforces "${entry.topicTitle}" (${entry.percentage}%)',
            RecommendationPriority.medium,
          );
        } else {
          addLesson(
            'les_int_1',
            'Reinforces "${entry.topicTitle}" (${entry.percentage}%)',
            RecommendationPriority.medium,
          );
        }
      }
    }

    // 4. Next uncompleted lessons in curriculum order (Beginner -> Intermediate -> Advanced)
    for (final lesson in allLessons) {
      if (!completedIds.contains(lesson.id)) {
        addLesson(
          lesson.id,
          'Next uncompleted lesson in your curriculum',
          RecommendationPriority.nextStep,
        );
      }
      if (recommendedLessons.length >= 4) break;
    }

    // Fallback if every single lesson is completed
    if (recommendedLessons.isEmpty && allLessons.isNotEmpty) {
      addLesson(
        allLessons.last.id,
        'All 9 lessons completed — recommended periodic compliance review',
        RecommendationPriority.nextStep,
      );
    }

    // Build personalized practice questions
    final allBankQuestions =
        QuizBank.packs.expand((p) => p.questions).toList();
    final questionById = <String, QuizQuestionItem>{
      for (final q in allBankQuestions) q.id: q,
    };

    final recommendedQuestions = <PracticeQuestionRecommendation>[];
    final addedQuestionIds = <String>{};

    void addQuestion(
      QuizQuestionItem q,
      String reason,
      RecommendationPriority priority,
    ) {
      if (addedQuestionIds.contains(q.id)) return;
      addedQuestionIds.add(q.id);
      recommendedQuestions.add(
        PracticeQuestionRecommendation(
          question: q,
          reason: reason,
          priority: priority,
        ),
      );
    }

    // 1. Exact previously missed questions from QuizBank
    for (final qId in missedIds) {
      final q = questionById[qId];
      if (q != null) {
        addQuestion(
          q,
          'Previously answered incorrectly',
          RecommendationPriority.high,
        );
      }
    }

    // 2. Questions targeting recommended lessons / uncompleted tiers
    final recommendedLessonIds =
        recommendedLessons.map((r) => r.lesson.id).toSet();
    for (final entry in _questionToLessonId.entries) {
      if (recommendedLessonIds.contains(entry.value)) {
        final q = questionById[entry.key];
        if (q != null) {
          addQuestion(
            q,
            'Practice aligned with your recommended lessons',
            RecommendationPriority.medium,
          );
        }
      }
      if (recommendedQuestions.length >= 5) break;
    }

    // 3. Fill with scenario-based / next-tier questions if needed
    for (final q in allBankQuestions) {
      if (recommendedQuestions.length >= 4) break;
      addQuestion(
        q,
        avgQuiz < 75
            ? 'Recommended to raise your $avgQuiz% quiz average'
            : 'Recommended mastery challenge',
        RecommendationPriority.nextStep,
      );
    }

    final summary = missedIds.isNotEmpty
        ? 'Review ${missedIds.length} missed question${missedIds.length == 1 ? '' : 's'} and ${recommendedLessons.length} targeted lessons to boost mastery.'
        : 'Based on ${completedIds.length}/${allLessons.length} completed lessons and your $avgQuiz% quiz average, here is your optimal next study path.';

    return PersonalizedRecommendations(
      lessons: recommendedLessons.take(4).toList(),
      practiceQuestions: recommendedQuestions.take(5).toList(),
      averageQuizPercent: avgQuiz,
      missedCount: missedIds.length,
      completedLessonsCount: completedIds.length,
      totalLessonsCount: allLessons.length,
      summaryHeadline: summary,
    );
  }
}
