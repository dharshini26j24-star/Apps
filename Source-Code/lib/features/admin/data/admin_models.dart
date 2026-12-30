import '../../auth/data/auth_user.dart';

/// User record managed inside the Administrator Dashboard.
class AdminUserRecord {
  const AdminUserRecord({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    required this.completedLessons,
    required this.lastActiveAt,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final bool isActive;
  final int completedLessons;
  final String lastActiveAt;

  AdminUserRecord copyWith({
    String? name,
    String? email,
    UserRole? role,
    bool? isActive,
    int? completedLessons,
    String? lastActiveAt,
  }) {
    return AdminUserRecord(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      completedLessons: completedLessons ?? this.completedLessons,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'uid': uid,
        'name': name,
        'email': email,
        'role': role.name,
        'isActive': isActive,
        'completedLessons': completedLessons,
        'lastActiveAt': lastActiveAt,
      };

  factory AdminUserRecord.fromJson(Map<String, dynamic> json) {
    return AdminUserRecord(
      uid: (json['uid'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: UserRoleX.fromName(json['role'] as String?),
      isActive: (json['isActive'] as bool?) ?? true,
      completedLessons: (json['completedLessons'] as num?)?.toInt() ?? 0,
      lastActiveAt: (json['lastActiveAt'] as String?) ?? '',
    );
  }
}

/// Lesson record managed by administrators.
class ManagedLessonRecord {
  const ManagedLessonRecord({
    required this.id,
    required this.title,
    required this.level,
    required this.durationMinutes,
    required this.summary,
    this.published = true,
  });

  final String id;
  final String title;
  final String level;
  final int durationMinutes;
  final String summary;
  final bool published;

  ManagedLessonRecord copyWith({
    String? title,
    String? level,
    int? durationMinutes,
    String? summary,
    bool? published,
  }) {
    return ManagedLessonRecord(
      id: id,
      title: title ?? this.title,
      level: level ?? this.level,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      summary: summary ?? this.summary,
      published: published ?? this.published,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'level': level,
        'durationMinutes': durationMinutes,
        'summary': summary,
        'published': published,
      };

  factory ManagedLessonRecord.fromJson(Map<String, dynamic> json) {
    return ManagedLessonRecord(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      level: (json['level'] as String?) ?? 'Beginner',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 5,
      summary: (json['summary'] as String?) ?? '',
      published: (json['published'] as bool?) ?? true,
    );
  }
}

/// Licence guide metadata managed by administrators.
class ManagedLicenceRecord {
  const ManagedLicenceRecord({
    required this.slug,
    required this.code,
    required this.fullName,
    required this.allowsCommercial,
    required this.allowsAdaptations,
    required this.shortSummary,
  });

  final String slug;
  final String code;
  final String fullName;
  final bool allowsCommercial;
  final bool allowsAdaptations;
  final String shortSummary;

  ManagedLicenceRecord copyWith({
    String? code,
    String? fullName,
    bool? allowsCommercial,
    bool? allowsAdaptations,
    String? shortSummary,
  }) {
    return ManagedLicenceRecord(
      slug: slug,
      code: code ?? this.code,
      fullName: fullName ?? this.fullName,
      allowsCommercial: allowsCommercial ?? this.allowsCommercial,
      allowsAdaptations: allowsAdaptations ?? this.allowsAdaptations,
      shortSummary: shortSummary ?? this.shortSummary,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'slug': slug,
        'code': code,
        'fullName': fullName,
        'allowsCommercial': allowsCommercial,
        'allowsAdaptations': allowsAdaptations,
        'shortSummary': shortSummary,
      };

  factory ManagedLicenceRecord.fromJson(Map<String, dynamic> json) {
    return ManagedLicenceRecord(
      slug: (json['slug'] as String?) ?? '',
      code: (json['code'] as String?) ?? '',
      fullName: (json['fullName'] as String?) ?? '',
      allowsCommercial: (json['allowsCommercial'] as bool?) ?? true,
      allowsAdaptations: (json['allowsAdaptations'] as bool?) ?? true,
      shortSummary: (json['shortSummary'] as String?) ?? '',
    );
  }
}

/// Downloadable or readable learning material managed by administrators.
class LearningMaterialRecord {
  const LearningMaterialRecord({
    required this.id,
    required this.title,
    required this.format,
    required this.topic,
    required this.language,
    required this.storagePath,
    this.published = true,
  });

  final String id;
  final String title;
  final String format;
  final String topic;
  final String language;
  final String storagePath;
  final bool published;

  LearningMaterialRecord copyWith({
    String? title,
    String? format,
    String? topic,
    String? language,
    String? storagePath,
    bool? published,
  }) {
    return LearningMaterialRecord(
      id: id,
      title: title ?? this.title,
      format: format ?? this.format,
      topic: topic ?? this.topic,
      language: language ?? this.language,
      storagePath: storagePath ?? this.storagePath,
      published: published ?? this.published,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'format': format,
        'topic': topic,
        'language': language,
        'storagePath': storagePath,
        'published': published,
      };

  factory LearningMaterialRecord.fromJson(Map<String, dynamic> json) {
    return LearningMaterialRecord(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      format: (json['format'] as String?) ?? 'PDF Guide',
      topic: (json['topic'] as String?) ?? 'Creative Commons',
      language: (json['language'] as String?) ?? 'English & Tamil',
      storagePath: (json['storagePath'] as String?) ?? '',
      published: (json['published'] as bool?) ?? true,
    );
  }
}

/// Quiz question managed by administrators.
class ManagedQuizQuestionRecord {
  const ManagedQuizQuestionRecord({
    required this.id,
    required this.packTitle,
    required this.questionType,
    required this.prompt,
    required this.correctAnswer,
    required this.explanation,
  });

  final String id;
  final String packTitle;
  final String questionType;
  final String prompt;
  final String correctAnswer;
  final String explanation;

  ManagedQuizQuestionRecord copyWith({
    String? packTitle,
    String? questionType,
    String? prompt,
    String? correctAnswer,
    String? explanation,
  }) {
    return ManagedQuizQuestionRecord(
      id: id,
      packTitle: packTitle ?? this.packTitle,
      questionType: questionType ?? this.questionType,
      prompt: prompt ?? this.prompt,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'packTitle': packTitle,
        'questionType': questionType,
        'prompt': prompt,
        'correctAnswer': correctAnswer,
        'explanation': explanation,
      };

  factory ManagedQuizQuestionRecord.fromJson(Map<String, dynamic> json) {
    return ManagedQuizQuestionRecord(
      id: (json['id'] as String?) ?? '',
      packTitle: (json['packTitle'] as String?) ?? 'General',
      questionType: (json['questionType'] as String?) ?? 'Multiple Choice',
      prompt: (json['prompt'] as String?) ?? '',
      correctAnswer: (json['correctAnswer'] as String?) ?? '',
      explanation: (json['explanation'] as String?) ?? '',
    );
  }
}

/// Immutable audit trail entry for every authorized administrator action.
class AdminAuditEntry {
  const AdminAuditEntry({
    required this.id,
    required this.actorEmail,
    required this.action,
    required this.target,
    required this.timestamp,
  });

  final String id;
  final String actorEmail;
  final String action;
  final String target;
  final String timestamp;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'actorEmail': actorEmail,
        'action': action,
        'target': target,
        'timestamp': timestamp,
      };

  factory AdminAuditEntry.fromJson(Map<String, dynamic> json) {
    return AdminAuditEntry(
      id: (json['id'] as String?) ?? '',
      actorEmail: (json['actorEmail'] as String?) ?? 'admin@licensia.org',
      action: (json['action'] as String?) ?? '',
      target: (json['target'] as String?) ?? '',
      timestamp: (json['timestamp'] as String?) ?? '',
    );
  }
}

/// Full administrator workspace snapshot persisted offline-first.
class AdminWorkspaceState {
  const AdminWorkspaceState({
    required this.users,
    required this.lessons,
    required this.licences,
    required this.materials,
    required this.quizQuestions,
    required this.auditLog,
  });

  final List<AdminUserRecord> users;
  final List<ManagedLessonRecord> lessons;
  final List<ManagedLicenceRecord> licences;
  final List<LearningMaterialRecord> materials;
  final List<ManagedQuizQuestionRecord> quizQuestions;
  final List<AdminAuditEntry> auditLog;

  AdminWorkspaceState copyWith({
    List<AdminUserRecord>? users,
    List<ManagedLessonRecord>? lessons,
    List<ManagedLicenceRecord>? licences,
    List<LearningMaterialRecord>? materials,
    List<ManagedQuizQuestionRecord>? quizQuestions,
    List<AdminAuditEntry>? auditLog,
  }) {
    return AdminWorkspaceState(
      users: users ?? this.users,
      lessons: lessons ?? this.lessons,
      licences: licences ?? this.licences,
      materials: materials ?? this.materials,
      quizQuestions: quizQuestions ?? this.quizQuestions,
      auditLog: auditLog ?? this.auditLog,
    );
  }
}
