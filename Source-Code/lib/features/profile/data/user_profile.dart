import '../../assessment/data/assessment_data.dart';

/// Available preferred languages for LICENSIA users.
const List<String> kSupportedLanguages = <String>[
  'English',
  'Hindi',
  'Tamil',
  'Telugu',
  'Kannada',
  'Marathi',
  'Bengali',
];

/// Built-in avatar preset identifiers so profile pictures work reliably offline.
const List<String> kAvatarPresets = <String>[
  'navy_shield',
  'royal_badge',
  'sky_compass',
  'teal_scale',
  'indigo_cap',
  'slate_star',
];

/// Tracks module completion, saved lesson IDs, and study streak for learning.
class LearningProgress {
  const LearningProgress({
    required this.completedModules,
    required this.totalModules,
    required this.streakDays,
    required this.hoursLearned,
    this.completedLessonIds = const <String>[],
  });

  final int completedModules;
  final int totalModules;
  final int streakDays;
  final double hoursLearned;
  final List<String> completedLessonIds;

  double get completionRate =>
      totalModules <= 0 ? 0.0 : (completedModules / totalModules).clamp(0.0, 1.0);

  int get completionPercent => (completionRate * 100).round();

  LearningProgress copyWith({
    int? completedModules,
    int? totalModules,
    int? streakDays,
    double? hoursLearned,
    List<String>? completedLessonIds,
  }) {
    return LearningProgress(
      completedModules: completedModules ?? this.completedModules,
      totalModules: totalModules ?? this.totalModules,
      streakDays: streakDays ?? this.streakDays,
      hoursLearned: hoursLearned ?? this.hoursLearned,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'completedModules': completedModules,
        'totalModules': totalModules,
        'streakDays': streakDays,
        'hoursLearned': hoursLearned,
        'completedLessonIds': completedLessonIds,
      };

  factory LearningProgress.fromJson(Map<String, dynamic> json) {
    final rawIds = json['completedLessonIds'];
    final lessonIds = rawIds is List
        ? rawIds.whereType<String>().toList()
        : const <String>[];
    return LearningProgress(
      completedModules: (json['completedModules'] as num?)?.toInt() ?? 0,
      totalModules: (json['totalModules'] as num?)?.toInt() ?? 9,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      hoursLearned: (json['hoursLearned'] as num?)?.toDouble() ?? 0.0,
      completedLessonIds: lessonIds,
    );
  }
}

/// Recorded result of a completed legal awareness or licensing quiz.
class QuizHistoryEntry {
  const QuizHistoryEntry({
    required this.id,
    required this.topicTitle,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  });

  final String id;
  final String topicTitle;
  final int score;
  final int totalQuestions;
  final String completedAt;

  int get percentage => totalQuestions <= 0
      ? 0
      : ((score / totalQuestions) * 100).round().clamp(0, 100);

  bool get passed => percentage >= 60;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'topicTitle': topicTitle,
        'score': score,
        'totalQuestions': totalQuestions,
        'completedAt': completedAt,
      };

  factory QuizHistoryEntry.fromJson(Map<String, dynamic> json) {
    return QuizHistoryEntry(
      id: (json['id'] as String?) ?? '',
      topicTitle: (json['topicTitle'] as String?) ?? 'Quiz',
      score: (json['score'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 5,
      completedAt: (json['completedAt'] as String?) ?? '',
    );
  }
}

/// Saved bookmark pointing to a legal awareness guide or licensing module.
class BookmarkItem {
  const BookmarkItem({
    required this.id,
    required this.title,
    required this.category,
    required this.routePath,
    required this.savedAt,
  });

  final String id;
  final String title;
  final String category;
  final String routePath;
  final String savedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'category': category,
        'routePath': routePath,
        'savedAt': savedAt,
      };

  factory BookmarkItem.fromJson(Map<String, dynamic> json) {
    return BookmarkItem(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'General',
      routePath: (json['routePath'] as String?) ?? '/licenses',
      savedAt: (json['savedAt'] as String?) ?? '',
    );
  }
}

/// Personal study note authored by the user and synced across devices.
class PersonalNote {
  const PersonalNote({
    required this.id,
    required this.title,
    required this.body,
    required this.linkedTopic,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final String linkedTopic;
  final String updatedAt;

  PersonalNote copyWith({
    String? title,
    String? body,
    String? linkedTopic,
    String? updatedAt,
  }) {
    return PersonalNote(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      linkedTopic: linkedTopic ?? this.linkedTopic,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'body': body,
        'linkedTopic': linkedTopic,
        'updatedAt': updatedAt,
      };

  factory PersonalNote.fromJson(Map<String, dynamic> json) {
    return PersonalNote(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      linkedTopic: (json['linkedTopic'] as String?) ?? 'General',
      updatedAt: (json['updatedAt'] as String?) ?? '',
    );
  }
}

/// Complete LICENSIA user profile model persisted offline-first.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.avatarPresetId,
    this.photoUrl,
    required this.preferredLanguage,
    required this.organization,
    required this.notificationsEnabled,
    required this.learningProgress,
    required this.quizHistory,
    required this.bookmarks,
    this.preAssessment,
    this.postAssessment,
    this.missedQuestionIds = const <String>[],
    this.favoriteLessonIds = const <String>[],
    this.personalNotes = const <PersonalNote>[],
  });

  final String name;
  final String email;
  final String avatarPresetId;
  final String? photoUrl;
  final String preferredLanguage;
  final String organization;
  final bool notificationsEnabled;
  final LearningProgress learningProgress;
  final List<QuizHistoryEntry> quizHistory;
  final List<BookmarkItem> bookmarks;
  final AssessmentAttempt? preAssessment;
  final AssessmentAttempt? postAssessment;
  final List<String> missedQuestionIds;
  final List<String> favoriteLessonIds;
  final List<PersonalNote> personalNotes;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'LU';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? avatarPresetId,
    String? photoUrl,
    bool clearPhotoUrl = false,
    String? preferredLanguage,
    String? organization,
    bool? notificationsEnabled,
    LearningProgress? learningProgress,
    List<QuizHistoryEntry>? quizHistory,
    List<BookmarkItem>? bookmarks,
    AssessmentAttempt? preAssessment,
    AssessmentAttempt? postAssessment,
    bool clearAssessments = false,
    List<String>? missedQuestionIds,
    List<String>? favoriteLessonIds,
    List<PersonalNote>? personalNotes,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      avatarPresetId: avatarPresetId ?? this.avatarPresetId,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      organization: organization ?? this.organization,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      learningProgress: learningProgress ?? this.learningProgress,
      quizHistory: quizHistory ?? this.quizHistory,
      bookmarks: bookmarks ?? this.bookmarks,
      preAssessment:
          clearAssessments ? null : (preAssessment ?? this.preAssessment),
      postAssessment:
          clearAssessments ? null : (postAssessment ?? this.postAssessment),
      missedQuestionIds: missedQuestionIds ?? this.missedQuestionIds,
      favoriteLessonIds: favoriteLessonIds ?? this.favoriteLessonIds,
      personalNotes: personalNotes ?? this.personalNotes,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'email': email,
        'avatarPresetId': avatarPresetId,
        'photoUrl': photoUrl,
        'preferredLanguage': preferredLanguage,
        'organization': organization,
        'notificationsEnabled': notificationsEnabled,
        'learningProgress': learningProgress.toJson(),
        'quizHistory': quizHistory.map((e) => e.toJson()).toList(),
        'bookmarks': bookmarks.map((e) => e.toJson()).toList(),
        'preAssessment': preAssessment?.toJson(),
        'postAssessment': postAssessment?.toJson(),
        'missedQuestionIds': missedQuestionIds,
        'favoriteLessonIds': favoriteLessonIds,
        'personalNotes': personalNotes.map((e) => e.toJson()).toList(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawQuiz = json['quizHistory'];
    final rawBookmarks = json['bookmarks'];
    final rawProgress = json['learningProgress'];
    final rawPre = json['preAssessment'];
    final rawPost = json['postAssessment'];
    final rawMissed = json['missedQuestionIds'];
    final rawFavorites = json['favoriteLessonIds'];
    final rawNotes = json['personalNotes'];

    return UserProfile(
      name: (json['name'] as String?) ?? 'LICENSIA Member',
      email: (json['email'] as String?) ?? 'member@licensia.org',
      avatarPresetId: (json['avatarPresetId'] as String?) ?? 'navy_shield',
      photoUrl: json['photoUrl'] as String?,
      preferredLanguage: (json['preferredLanguage'] as String?) ?? 'English',
      organization: (json['organization'] as String?) ?? 'Default Organization',
      notificationsEnabled: (json['notificationsEnabled'] as bool?) ?? true,
      learningProgress: rawProgress is Map<String, dynamic>
          ? LearningProgress.fromJson(rawProgress)
          : const LearningProgress(
              completedModules: 4,
              totalModules: 9,
              streakDays: 5,
              hoursLearned: 3.5,
            ),
      quizHistory: rawQuiz is List
          ? rawQuiz
              .whereType<Map<String, dynamic>>()
              .map(QuizHistoryEntry.fromJson)
              .toList()
          : const <QuizHistoryEntry>[],
      bookmarks: rawBookmarks is List
          ? rawBookmarks
              .whereType<Map<String, dynamic>>()
              .map(BookmarkItem.fromJson)
              .toList()
          : const <BookmarkItem>[],
      preAssessment: rawPre is Map<String, dynamic>
          ? AssessmentAttempt.fromJson(rawPre)
          : null,
      postAssessment: rawPost is Map<String, dynamic>
          ? AssessmentAttempt.fromJson(rawPost)
          : null,
      missedQuestionIds: rawMissed is List
          ? rawMissed.whereType<String>().toList()
          : const <String>[],
      favoriteLessonIds: rawFavorites is List
          ? rawFavorites.whereType<String>().toList()
          : const <String>[],
      personalNotes: rawNotes is List
          ? rawNotes
              .whereType<Map<String, dynamic>>()
              .map(PersonalNote.fromJson)
              .toList()
          : const <PersonalNote>[],
    );
  }

  factory UserProfile.starter({
    String name = 'LICENSIA Member',
    String email = 'member@licensia.org',
  }) {
    return UserProfile(
      name: name,
      email: email,
      avatarPresetId: 'navy_shield',
      preferredLanguage: 'English',
      organization: 'Default Organization',
      notificationsEnabled: true,
      learningProgress: const LearningProgress(
        completedModules: 4,
        totalModules: 9,
        streakDays: 5,
        hoursLearned: 3.5,
        completedLessonIds: <String>[
          'les_beg_1',
          'les_beg_2',
          'les_beg_3',
          'les_int_1',
        ],
      ),
      quizHistory: const <QuizHistoryEntry>[
        QuizHistoryEntry(
          id: 'q1',
          topicTitle: 'Business Licensing Fundamentals',
          score: 5,
          totalQuestions: 5,
          completedAt: '2026-12-28',
        ),
        QuizHistoryEntry(
          id: 'q2',
          topicTitle: 'Renewal Deadlines & Statutory Rights',
          score: 4,
          totalQuestions: 5,
          completedAt: '2026-12-27',
        ),
        QuizHistoryEntry(
          id: 'q3',
          topicTitle: 'Workplace Safety & Compliance Audits',
          score: 3,
          totalQuestions: 5,
          completedAt: '2026-12-25',
        ),
      ],
      bookmarks: const <BookmarkItem>[
        BookmarkItem(
          id: 'bm1',
          title: 'Trade License Renewal Checklist',
          category: 'Licenses',
          routePath: '/licenses',
          savedAt: '2026-12-28',
        ),
        BookmarkItem(
          id: 'bm2',
          title: 'Statutory Processing Timelines & Appeals',
          category: 'Compliance',
          routePath: '/compliance',
          savedAt: '2026-12-27',
        ),
        BookmarkItem(
          id: 'bm3',
          title: 'New Application Document Standards',
          category: 'Applications',
          routePath: '/applications',
          savedAt: '2026-12-26',
        ),
      ],
      favoriteLessonIds: const <String>['les_beg_2'],
      personalNotes: const <PersonalNote>[
        PersonalNote(
          id: 'note_starter_1',
          title: 'TASL Attribution Reminder',
          body:
              'Always include Title, Author, Source URL, License link, and note any edits when reusing CC 4.0 assets.',
          linkedTopic: 'CC BY 4.0',
          updatedAt: '2026-12-30',
        ),
      ],
    );
  }
}
