import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_content.dart';
import '../../../core/services/local_storage_service.dart';
import 'learning_modules_data.dart';

/// Locally cached bilingual lesson bundle for offline reading.
class OfflineLessonSnapshot {
  const OfflineLessonSnapshot({
    required this.lessonId,
    required this.titleEn,
    required this.titleTa,
    required this.summaryEn,
    required this.summaryTa,
    required this.exampleEn,
    required this.exampleTa,
    required this.downloadedAt,
    required this.sizeKb,
  });

  final String lessonId;
  final String titleEn;
  final String titleTa;
  final String summaryEn;
  final String summaryTa;
  final String exampleEn;
  final String exampleTa;
  final String downloadedAt;
  final int sizeKb;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'lessonId': lessonId,
        'titleEn': titleEn,
        'titleTa': titleTa,
        'summaryEn': summaryEn,
        'summaryTa': summaryTa,
        'exampleEn': exampleEn,
        'exampleTa': exampleTa,
        'downloadedAt': downloadedAt,
        'sizeKb': sizeKb,
      };

  factory OfflineLessonSnapshot.fromJson(Map<String, dynamic> json) {
    return OfflineLessonSnapshot(
      lessonId: (json['lessonId'] as String?) ?? '',
      titleEn: (json['titleEn'] as String?) ?? '',
      titleTa: (json['titleTa'] as String?) ?? '',
      summaryEn: (json['summaryEn'] as String?) ?? '',
      summaryTa: (json['summaryTa'] as String?) ?? '',
      exampleEn: (json['exampleEn'] as String?) ?? '',
      exampleTa: (json['exampleTa'] as String?) ?? '',
      downloadedAt: (json['downloadedAt'] as String?) ?? '',
      sizeKb: (json['sizeKb'] as num?)?.toInt() ?? 4,
    );
  }

  factory OfflineLessonSnapshot.fromLesson(LearningLesson lesson) {
    final titleTa = LocalizedContent.lessonTitle(lesson, AppLanguage.tamil);
    final summaryTa = LocalizedContent.lessonSummary(lesson, AppLanguage.tamil);
    final exampleTa = LocalizedContent.lessonExample(lesson, AppLanguage.tamil);
    final approxBytes = lesson.title.length +
        lesson.summary.length +
        lesson.practicalExample.length +
        titleTa.length +
        summaryTa.length +
        exampleTa.length;
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    return OfflineLessonSnapshot(
      lessonId: lesson.id,
      titleEn: lesson.title,
      titleTa: titleTa,
      summaryEn: lesson.summary,
      summaryTa: summaryTa,
      exampleEn: lesson.practicalExample,
      exampleTa: exampleTa,
      downloadedAt: stamp,
      sizeKb: (approxBytes / 1024).ceil().clamp(2, 50),
    );
  }
}

/// Persists downloaded lessons locally via [LocalStorageService] for offline reading.
class OfflineLessonStorage {
  OfflineLessonStorage({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  static const String _offlineLessonsKey = 'licensia_offline_lessons';
  final LocalStorageService _storage;

  Future<Map<String, OfflineLessonSnapshot>> loadAll() async {
    final raw = await _storage.readJson(_offlineLessonsKey);
    final map = <String, OfflineLessonSnapshot>{};
    for (final entry in raw.entries) {
      if (entry.value is Map<String, dynamic>) {
        final snap = OfflineLessonSnapshot.fromJson(
          entry.value as Map<String, dynamic>,
        );
        if (snap.lessonId.isNotEmpty) {
          map[snap.lessonId] = snap;
        }
      }
    }
    return map;
  }

  Future<Map<String, OfflineLessonSnapshot>> saveLesson(
    LearningLesson lesson,
  ) async {
    final current = await loadAll();
    current[lesson.id] = OfflineLessonSnapshot.fromLesson(lesson);
    await _persist(current);
    return current;
  }

  Future<Map<String, OfflineLessonSnapshot>> saveAllLessons(
    List<LearningLesson> lessons,
  ) async {
    final current = await loadAll();
    for (final lesson in lessons) {
      current[lesson.id] = OfflineLessonSnapshot.fromLesson(lesson);
    }
    await _persist(current);
    return current;
  }

  Future<Map<String, OfflineLessonSnapshot>> removeLesson(
    String lessonId,
  ) async {
    final current = await loadAll();
    current.remove(lessonId);
    await _persist(current);
    return current;
  }

  Future<Map<String, OfflineLessonSnapshot>> clearAll() async {
    await _storage.writeJson(_offlineLessonsKey, <String, dynamic>{});
    return <String, OfflineLessonSnapshot>{};
  }

  Future<void> _persist(Map<String, OfflineLessonSnapshot> items) async {
    final jsonMap = <String, dynamic>{
      for (final e in items.entries) e.key: e.value.toJson(),
    };
    await _storage.writeJson(_offlineLessonsKey, jsonMap);
  }
}
