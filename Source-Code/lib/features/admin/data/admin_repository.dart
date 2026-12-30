import '../../../core/services/local_storage_service.dart';
import '../../auth/data/auth_user.dart';
import '../../creative_commons/data/cc_license_guides.dart';
import '../../learning/data/learning_modules_data.dart';
import '../../quizzes/data/quiz_bank.dart';
import 'admin_models.dart';

/// Role-based access controller & CRUD repository for the Administrator Portal.
class AdminRepository {
  AdminRepository({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  static const String _workspaceKey = 'licensia_admin_workspace';

  /// Authorized administrator accounts for RBAC verification.
  static const Map<String, String> authorizedAdminPasscodes = <String, String>{
    'admin@licensia.org': 'Admin@Licensia2026',
    'director@licensia.org': 'Admin@Licensia2026',
  };

  final LocalStorageService _storage;

  /// Verifies whether an [AuthUser] holds an Administrator role.
  static bool hasAdminRole(AuthUser? user) {
    if (user == null || user.isGuest) return false;
    return user.isAdmin ||
        authorizedAdminPasscodes.containsKey(user.email.trim().toLowerCase());
  }

  /// Validates explicit Administrator Portal credentials.
  static bool verifyAdminCredentials({
    required String email,
    required String passcode,
  }) {
    final normalized = email.trim().toLowerCase();
    final expected = authorizedAdminPasscodes[normalized];
    return expected != null && passcode.trim() == expected;
  }

  Future<AdminWorkspaceState> loadWorkspace() async {
    final raw = await _storage.readJson(_workspaceKey);
    if (raw.isEmpty) {
      final seeded = buildSeededWorkspace();
      await saveWorkspace(seeded);
      return seeded;
    }

    List<T> parseList<T>(
      String key,
      T Function(Map<String, dynamic>) fromJson,
    ) {
      final list = raw[key];
      if (list is! List) return <T>[];
      return list.whereType<Map<String, dynamic>>().map(fromJson).toList();
    }

    return AdminWorkspaceState(
      users: parseList('users', AdminUserRecord.fromJson),
      lessons: parseList('lessons', ManagedLessonRecord.fromJson),
      licences: parseList('licences', ManagedLicenceRecord.fromJson),
      materials: parseList('materials', LearningMaterialRecord.fromJson),
      quizQuestions:
          parseList('quizQuestions', ManagedQuizQuestionRecord.fromJson),
      auditLog: parseList('auditLog', AdminAuditEntry.fromJson),
    );
  }

  Future<void> saveWorkspace(AdminWorkspaceState state) async {
    await _storage.writeJson(_workspaceKey, <String, dynamic>{
      'users': state.users.map((e) => e.toJson()).toList(),
      'lessons': state.lessons.map((e) => e.toJson()).toList(),
      'licences': state.licences.map((e) => e.toJson()).toList(),
      'materials': state.materials.map((e) => e.toJson()).toList(),
      'quizQuestions': state.quizQuestions.map((e) => e.toJson()).toList(),
      'auditLog': state.auditLog.map((e) => e.toJson()).toList(),
    });
  }

  static AdminWorkspaceState buildSeededWorkspace() {
    final users = <AdminUserRecord>[
      const AdminUserRecord(
        uid: 'adm_001',
        name: 'Dr. Kavitha Subramanian',
        email: 'admin@licensia.org',
        role: UserRole.admin,
        isActive: true,
        completedLessons: 9,
        lastActiveAt: '2026-12-30',
      ),
      const AdminUserRecord(
        uid: 'mod_002',
        name: 'Rohan Deshmukh',
        email: 'curator@licensia.org',
        role: UserRole.moderator,
        isActive: true,
        completedLessons: 7,
        lastActiveAt: '2026-12-29',
      ),
      const AdminUserRecord(
        uid: 'lrn_003',
        name: 'Ananya Rao',
        email: 'ananya@licensia.org',
        role: UserRole.learner,
        isActive: true,
        completedLessons: 4,
        lastActiveAt: '2026-12-30',
      ),
    ];

    final lessons = LearningModulesData.allLessons
        .map(
          (l) => ManagedLessonRecord(
            id: l.id,
            title: l.title,
            level: l.level.name[0].toUpperCase() + l.level.name.substring(1),
            durationMinutes: l.durationMinutes,
            summary: l.summary,
          ),
        )
        .toList();

    final licences = CcLicenseGuides.all
        .map(
          (g) => ManagedLicenceRecord(
            slug: g.slug,
            code: g.code,
            fullName: g.fullName,
            allowsCommercial: g.allowsCommercial,
            allowsAdaptations: g.allowsAdaptations,
            shortSummary: g.shortSummary,
          ),
        )
        .toList();

    const materials = <LearningMaterialRecord>[
      LearningMaterialRecord(
        id: 'mat_001',
        title: 'TASL Attribution Quick-Reference Card',
        format: 'PDF Guide',
        topic: 'Creative Commons 4.0',
        language: 'English & Tamil',
        storagePath: 'lesson_assets/tasl/tasl_quick_card.pdf',
      ),
      LearningMaterialRecord(
        id: 'mat_002',
        title: 'Six CC Licenses Comparison Poster',
        format: 'Infographic',
        topic: 'License Comparison',
        language: 'English & Tamil',
        storagePath: 'lesson_assets/cc/cc_matrix_poster.png',
      ),
      LearningMaterialRecord(
        id: 'mat_003',
        title: 'Academic Research & Open Access Compliance Pack',
        format: 'Case Study',
        topic: 'Research & Education',
        language: 'English',
        storagePath: 'lesson_assets/research/open_access_pack.pdf',
      ),
    ];

    final quizQuestions = <ManagedQuizQuestionRecord>[];
    for (final pack in QuizBank.packs) {
      for (final q in pack.questions) {
        quizQuestions.add(
          ManagedQuizQuestionRecord(
            id: q.id,
            packTitle: pack.title,
            questionType: q.type.label,
            prompt: q.prompt,
            correctAnswer: q.options[q.correctIndex],
            explanation: q.explanation,
          ),
        );
      }
    }

    const auditLog = <AdminAuditEntry>[
      AdminAuditEntry(
        id: 'aud_001',
        actorEmail: 'admin@licensia.org',
        action: 'RBAC Initialized',
        target: 'Admin portal security policies & 7 Firestore collections active',
        timestamp: '2026-12-30 09:00',
      ),
    ];

    return AdminWorkspaceState(
      users: users,
      lessons: lessons,
      licences: licences,
      materials: materials,
      quizQuestions: quizQuestions,
      auditLog: auditLog,
    );
  }
}
