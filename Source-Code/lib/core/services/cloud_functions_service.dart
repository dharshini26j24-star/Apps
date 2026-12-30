import 'package:cloud_functions/cloud_functions.dart';

import '../../features/auth/data/firebase_initializer.dart';
import '../../features/profile/data/user_profile.dart';

/// Client wrapper for LICENSIA Firebase Cloud Functions (`syncUserProgress`,
/// `computeAssessmentReport`, and `dispatchStudyReminder`), with deterministic
/// offline fallback so Android APK, Web Portal, and tests stay responsive.
class CloudFunctionsService {
  CloudFunctionsService({this.useFirebaseOverride});

  final bool? useFirebaseOverride;

  bool get isUsingFirebase =>
      useFirebaseOverride ?? FirebaseInitializer.isReady;

  FirebaseFunctions get _functions => FirebaseFunctions.instance;

  Future<Map<String, dynamic>> syncUserProgress({
    required String userId,
    required LearningProgress progress,
    List<String> favoriteLessonIds = const <String>[],
  }) async {
    final payload = <String, dynamic>{
      'completedLessonIds': progress.completedLessonIds,
      'totalModules': progress.totalModules,
      'streakDays': progress.streakDays,
      'hoursLearned': progress.hoursLearned,
      'favoriteLessonIds': favoriteLessonIds,
    };

    if (isUsingFirebase) {
      final callable = _functions.httpsCallable('syncUserProgress');
      final response = await callable.call<Map<String, dynamic>>(payload);
      return Map<String, dynamic>.from(response.data);
    }

    return <String, dynamic>{
      'status': 'synced',
      'mode': 'local-fallback',
      'uid': userId,
      'completedModules': progress.completedLessonIds.length,
      'totalModules': progress.totalModules,
      'syncedAt': DateTime.now().toIso8601String(),
    };
  }

  Future<Map<String, dynamic>> computeAssessmentReport({
    required double prePercent,
    required double postPercent,
    required Map<String, double> topicScores,
  }) async {
    if (isUsingFirebase) {
      final callable = _functions.httpsCallable('computeAssessmentReport');
      final response = await callable.call<Map<String, dynamic>>(
        <String, dynamic>{
          'prePercent': prePercent,
          'postPercent': postPercent,
          'topicScores': topicScores,
        },
      );
      return Map<String, dynamic>.from(response.data);
    }

    final improvement = (postPercent - prePercent).round();
    final weakAreas = topicScores.entries
        .where((entry) => entry.value < 75.0)
        .map((entry) => entry.key)
        .toList();

    return <String, dynamic>{
      'prePercent': prePercent,
      'postPercent': postPercent,
      'improvementPercent': improvement,
      'weakAreas': weakAreas,
      'mode': 'local-fallback',
      'completedAt': DateTime.now().toIso8601String(),
    };
  }

  Future<Map<String, dynamic>> dispatchStudyReminder({
    required String userId,
    required int completedModules,
    required int totalModules,
  }) async {
    if (isUsingFirebase) {
      final callable = _functions.httpsCallable('dispatchStudyReminder');
      final response = await callable.call<Map<String, dynamic>>(
        <String, dynamic>{'userId': userId},
      );
      return Map<String, dynamic>.from(response.data);
    }

    final remaining = (totalModules - completedModules).clamp(0, totalModules);
    return <String, dynamic>{
      'uid': userId,
      'remainingLessons': remaining,
      'title': remaining > 0
          ? 'Continue LICENSIA Learning ($remaining lessons left)'
          : 'All LICENSIA Lessons Completed!',
      'message': remaining > 0
          ? 'You have finished $completedModules/$totalModules lessons. Complete one short lesson today.'
          : 'Great work! Take a quiz or review your saved personal notes.',
      'mode': 'local-fallback',
      'generatedAt': DateTime.now().toIso8601String(),
    };
  }
}
