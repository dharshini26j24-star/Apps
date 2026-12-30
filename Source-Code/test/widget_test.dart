import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:licensia/app.dart';
import 'package:licensia/core/localization/app_localizations.dart';
import 'package:licensia/core/localization/localized_content.dart';
import 'package:licensia/core/router/app_router.dart';
import 'package:licensia/core/router/app_routes.dart';
import 'package:licensia/core/services/cloud_functions_service.dart';
import 'package:licensia/core/services/firebase_database_service.dart';
import 'package:licensia/core/services/firebase_storage_service.dart';
import 'package:licensia/core/services/tts_service.dart';
import 'package:licensia/core/services/voice_command_router.dart';
import 'package:licensia/core/state/app_state.dart';
import 'package:licensia/core/theme/app_theme.dart';
import 'package:licensia/features/admin/data/admin_models.dart';
import 'package:licensia/features/applications/data/practical_examples_data.dart';
import 'package:licensia/features/assessment/data/assessment_data.dart';
import 'package:licensia/features/auth/data/auth_user.dart';
import 'package:licensia/features/auth/data/auth_validators.dart';
import 'package:licensia/features/creative_commons/data/cc_license_guides.dart';
import 'package:licensia/features/knowledge/data/knowledge_base_data.dart';
import 'package:licensia/features/learning/data/learning_modules_data.dart';
import 'package:licensia/features/notifications/data/notification_settings.dart';
import 'package:licensia/features/profile/data/user_profile.dart';
import 'package:licensia/features/quizzes/data/quiz_bank.dart';
import 'package:licensia/features/recommendations/data/recommendation_engine.dart';
import 'package:licensia/features/reports/data/progress_report_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test(
      'ProgressReportEngine computes learner progress reports, improvement charts, topic metrics, and admin analytics',
      () async {
    final profile = UserProfile.starter(
      name: 'Divya Krishnan',
      email: 'divya@licensia.org',
    );
    final report = ProgressReportEngine.buildLearnerReport(profile);
    expect(report.completedLessons, 4);
    expect(report.totalLessons, 9);
    expect(report.learningHours, 3.5);
    expect(report.averageQuizScorePercent, 80);
    expect(report.bestQuizScorePercent, 100);
    expect(report.topicMetrics.length, 5);
    expect(report.trendPoints.length, greaterThanOrEqualTo(2));

    final exportedJson = ProgressReportEngine.exportLearnerReportJson(report);
    expect(exportedJson, contains('"averageQuizScorePercent": 80'));

    final state = AppState();
    await state.initialize();
    final adminAnalytics = ProgressReportEngine.buildAdminAnalytics(
      workspace: state.adminWorkspace,
      currentLearner: profile,
    );
    expect(adminAnalytics.totalUsers, 3);
    expect(adminAnalytics.activeRatePercent, 100);
    expect(adminAnalytics.cohortTopicMetrics.length, 5);
    expect(adminAnalytics.engagementTrend.length, 5);
    expect(adminAnalytics.roleBreakdown['Administrator'], 1);

    expect(
      VoiceCommandRouter.resolveCommand('show progress reports')?.routePath,
      AppRoutes.reports,
    );
    state.dispose();
  });

  testWidgets(
      'ProgressReportsScreen renders charts, topic performance & export, and AdminDashboardScreen renders Admin Analytics tab',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.reports);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Learning Progress Report'), findsOneWidget);
    expect(find.text('Improvement Chart'), findsOneWidget);
    expect(find.text('Topic-Wise Performance'), findsOneWidget);
    expect(find.text('Copyright & Ownership'), findsOneWidget);
    expect(find.text('3.5 hrs'), findsOneWidget);
    expect(find.text('80%'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('reports_export_btn')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Progress report exported'), findsOneWidget);

    // Open Admin Analytics via Administrator Dashboard
    router.go(AppRoutes.admin);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('admin_email_field')),
      'admin@licensia.org',
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin_passcode_field')),
      'Admin@Licensia2026',
    );
    await tester.tap(find.byKey(const ValueKey('admin_unlock_btn')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('admin_tab_analytics')));
    await tester.pumpAndSettle();
    expect(find.text('Cohort Mastery & Engagement Trend'), findsOneWidget);
    expect(find.text('Platform Topic-Wise Performance'), findsOneWidget);
    expect(find.text('Active Users Rate'), findsOneWidget);
  });

  test(
      'RBAC blocks unauthorized admin mutations and lets authorized admins manage users, lessons, licences, materials, and quizzes',
      () async {
    final state = AppState();
    await state.initialize();

    // Unauthorized learner cannot access or mutate admin workspace
    expect(state.isAdminAuthorized, isFalse);
    expect(
      () => state.deleteAdminUser('lrn_003'),
      throwsA(isA<StateError>()),
    );
    expect(
      state.authorizeAdminSession(
        email: 'learner@licensia.org',
        passcode: 'wrong',
      ),
      isFalse,
    );

    // Authorized administrator credentials unlock RBAC portal
    expect(
      state.authorizeAdminSession(
        email: 'admin@licensia.org',
        passcode: 'Admin@Licensia2026',
      ),
      isTrue,
    );
    expect(state.isAdminAuthorized, isTrue);

    // Manage Users
    await state.upsertAdminUser(
      const AdminUserRecord(
        uid: 'usr_new_1',
        name: 'Suresh Menon',
        email: 'suresh@licensia.org',
        role: UserRole.moderator,
        isActive: true,
        completedLessons: 2,
        lastActiveAt: '2026-12-30',
      ),
    );
    expect(
      state.adminWorkspace.users.any((u) => u.uid == 'usr_new_1'),
      isTrue,
    );

    // Manage Lessons
    await state.upsertManagedLesson(
      const ManagedLessonRecord(
        id: 'les_adm_1',
        title: 'AI Training Data & Open Licences',
        level: 'Advanced',
        durationMinutes: 7,
        summary: 'How CC 4.0 and copyright apply to datasets.',
      ),
    );
    expect(
      state.adminWorkspace.lessons.any((l) => l.id == 'les_adm_1'),
      isTrue,
    );

    // Manage Licences
    await state.upsertManagedLicence(
      const ManagedLicenceRecord(
        slug: 'cc0-1-0',
        code: 'CC0 1.0',
        fullName: 'Public Domain Dedication',
        allowsCommercial: true,
        allowsAdaptations: true,
        shortSummary: 'Waives copyright worldwide to the fullest extent.',
      ),
    );
    expect(
      state.adminWorkspace.licences.any((l) => l.slug == 'cc0-1-0'),
      isTrue,
    );

    // Manage Learning Materials
    await state.upsertLearningMaterial(
      const LearningMaterialRecord(
        id: 'mat_new_1',
        title: 'Educator OER Checklist',
        format: 'PDF Guide',
        topic: 'Education',
        language: 'English & Tamil',
        storagePath: 'lesson_assets/oer_checklist.pdf',
      ),
    );
    expect(
      state.adminWorkspace.materials.any((m) => m.id == 'mat_new_1'),
      isTrue,
    );

    // Manage Quiz Questions
    await state.upsertManagedQuizQuestion(
      const ManagedQuizQuestionRecord(
        id: 'qq_new_1',
        packTitle: 'Admin Curated Bank',
        questionType: 'True / False',
        prompt: 'CC0 requires attribution by law.',
        correctAnswer: 'False',
        explanation: 'CC0 waives attribution requirements worldwide.',
      ),
    );
    expect(
      state.adminWorkspace.quizQuestions.any((q) => q.id == 'qq_new_1'),
      isTrue,
    );
    expect(state.adminWorkspace.auditLog.length, greaterThanOrEqualTo(6));

    // Lock portal restores RBAC gate
    state.lockAdminSession();
    expect(state.isAdminAuthorized, isFalse);

    expect(
      VoiceCommandRouter.resolveCommand('open admin portal')?.routePath,
      AppRoutes.admin,
    );
    state.dispose();
  });

  testWidgets(
      'AdminDashboardScreen enforces RBAC gate and lets authorized admin add lessons, licences, materials, and quiz questions',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.admin);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    // 1. Blocked by RBAC gate initially; invalid credentials rejected
    expect(find.text('Restricted Administrator Portal'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('admin_email_field')),
      'learner@licensia.org',
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin_passcode_field')),
      'badpass',
    );
    await tester.tap(find.byKey(const ValueKey('admin_unlock_btn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('admin_gate_error')), findsOneWidget);

    // 2. Authorized admin unlocks the dashboard
    await tester.enterText(
      find.byKey(const ValueKey('admin_email_field')),
      'admin@licensia.org',
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin_passcode_field')),
      'Admin@Licensia2026',
    );
    await tester.tap(find.byKey(const ValueKey('admin_unlock_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Secure Administrator Dashboard'), findsOneWidget);
    expect(find.text('User & Role Management'), findsOneWidget);

    // 3. Switch to Lessons tab and add a new lesson
    await tester.tap(find.byKey(const ValueKey('admin_tab_lessons')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin_add_lesson_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('admin_dialog_field_1')),
      'Open Educational Resources Law',
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin_dialog_field_2')),
      'Advanced',
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin_dialog_field_3')),
      'Best practices for publishing OER under CC BY.',
    );
    await tester.tap(find.byKey(const ValueKey('admin_dialog_save_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Open Educational Resources Law'), findsOneWidget);

    // 4. Switch to Licences, Materials, Quizzes, and Audit Log tabs
    await tester.tap(find.byKey(const ValueKey('admin_tab_licences')));
    await tester.pumpAndSettle();
    expect(find.text('Licence Information Catalog'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('admin_tab_materials')));
    await tester.pumpAndSettle();
    expect(find.text('Learning Materials & Storage Assets'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('admin_tab_quizzes')));
    await tester.pumpAndSettle();
    expect(find.text('Quiz Questions Bank Management'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('admin_tab_audit')));
    await tester.pumpAndSettle();
    expect(find.text('Administrator Audit Trail'), findsOneWidget);

    // 5. Lock portal returns to RBAC gate
    await tester.tap(find.byKey(const ValueKey('admin_lock_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Restricted Administrator Portal'), findsOneWidget);
  });

  test(
      'LicensiaDatabaseService CRUD across all 7 collections, FirebaseStorageService, and CloudFunctionsService work end-to-end',
      () async {
    expect(
      FirestoreCollections.all,
      <String>[
        'users',
        'lessons',
        'licences',
        'quizzes',
        'results',
        'bookmarks',
        'learning_progress',
      ],
    );

    final db = LicensiaDatabaseService(useFirebaseOverride: false);
    const uid = 'uid_test_1';
    final profile = UserProfile.starter(
      name: 'Karthik Sundaram',
      email: 'karthik@licensia.org',
    );

    // 1. users CRUD
    await db.upsertUser(uid, profile);
    final loadedUser = await db.getUser(uid);
    expect(loadedUser?.name, 'Karthik Sundaram');

    // 2-4. lessons, licences, quizzes catalog seed & queries
    final seeded = await db.seedCatalogCollections();
    expect(seeded[FirestoreCollections.lessons], 9);
    expect(seeded[FirestoreCollections.licences], 6);
    expect(seeded[FirestoreCollections.quizzes], 3);
    expect((await db.getLessons(level: 'beginner')).length, 3);
    expect((await db.getLicences()).length, 6);
    expect((await db.getQuizzes()).length, 3);

    // 5. results CRUD
    await db.saveResult(
      userId: uid,
      entry: const QuizHistoryEntry(
        id: 'res_1',
        topicTitle: 'CC Mastery',
        score: 5,
        totalQuestions: 5,
        completedAt: '2026-12-30',
      ),
    );
    expect((await db.getResultsForUser(uid)).length, 1);

    // 6. bookmarks CRUD
    await db.saveBookmark(
      userId: uid,
      bookmark: const BookmarkItem(
        id: 'bm_cc_by',
        title: 'CC BY 4.0',
        category: 'Creative Commons',
        routePath: '/cc/cc-by',
        savedAt: '2026-12-30',
      ),
    );
    expect((await db.getBookmarksForUser(uid)).length, 1);

    // 7. learning_progress CRUD
    await db.saveLearningProgress(
      userId: uid,
      progress: profile.learningProgress,
      favoriteLessonIds: profile.favoriteLessonIds,
      personalNotes: profile.personalNotes,
    );
    final loadedProgress = await db.getLearningProgress(uid);
    expect(loadedProgress?.completedModules, 4);

    // Verify all 7 collection counts
    final counts = await db.getCollectionCounts(userId: uid);
    expect(counts.length, 7);
    expect(counts[FirestoreCollections.users], 1);
    expect(counts[FirestoreCollections.learningProgress], 1);

    // Delete operations across collections
    await db.deleteResult('res_1');
    expect(await db.getResultsForUser(uid), isEmpty);
    await db.deleteBookmark(userId: uid, bookmarkId: 'bm_cc_by');
    expect(await db.getBookmarksForUser(uid), isEmpty);
    await db.deleteLearningProgress(uid);
    expect(await db.getLearningProgress(uid), isNull);
    await db.deleteUser(uid);
    expect(await db.getUser(uid), isNull);

    // Firebase Storage upload, URL fetch, list, and delete
    final storageSvc = FirebaseStorageService(useFirebaseOverride: false);
    final avatar = await storageSvc.uploadProfileAvatar(
      userId: uid,
      fileName: 'avatar.png',
      bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
    );
    expect(avatar.storagePath, 'avatars/$uid/avatar.png');
    expect(await storageSvc.getDownloadUrl(avatar.storagePath), isNotNull);
    final exportRec = await storageSvc.uploadUserExport(
      userId: uid,
      fileName: 'notes.json',
      jsonContent: '{"notes":[]}',
    );
    expect((await storageSvc.listUserAssets(uid)).length, 2);
    await storageSvc.deleteAsset(exportRec.storagePath);
    expect((await storageSvc.listUserAssets(uid)).length, 1);

    // Cloud Functions callable wrappers
    final fnSvc = CloudFunctionsService(useFirebaseOverride: false);
    final syncResp = await fnSvc.syncUserProgress(
      userId: uid,
      progress: profile.learningProgress,
    );
    expect(syncResp['status'], 'synced');

    final report = await fnSvc.computeAssessmentReport(
      prePercent: 50,
      postPercent: 85,
      topicScores: const <String, double>{'CC': 90, 'Copyright': 60},
    );
    expect(report['improvementPercent'], 35);
    expect(report['weakAreas'], contains('Copyright'));

    final reminder = await fnSvc.dispatchStudyReminder(
      userId: uid,
      completedModules: 4,
      totalModules: 9,
    );
    expect(reminder['remainingLessons'], 5);
  });

  testWidgets(
      'SettingsScreen displays all 7 Firestore collections, seeds DB, and backs up to Firebase Storage',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.settings);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    final listScrollable = find.byType(Scrollable).first;

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings_seed_db_btn')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_seed_db_btn')),
    );
    await tester.pumpAndSettle();

    for (final col in FirestoreCollections.all) {
      expect(find.text(col), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('settings_seed_db_btn')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Synced all 7 Firestore collections'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('settings_storage_backup_btn')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Saved backup to Firebase Storage'),
      findsOneWidget,
    );
  });

  test(
      'NotificationPreferences & NotificationEngine generate all 4 reminder types and respect user settings',
      () async {
    const customPrefs = NotificationPreferences(
      masterEnabled: true,
      dailyTipsEnabled: true,
      lessonRemindersEnabled: true,
      unfinishedLearningEnabled: true,
      quizNotificationsEnabled: false,
      reminderTime: '06:00 PM',
      reminderFrequency: 'Weekdays',
      quietHoursEnabled: true,
    );
    final roundTrip = NotificationPreferences.fromJson(customPrefs.toJson());
    expect(roundTrip.enabledCategoryCount, 3);
    expect(roundTrip.reminderTime, '06:00 PM');
    expect(roundTrip.reminderFrequency, 'Weekdays');
    expect(roundTrip.quietHoursEnabled, isTrue);

    final state = AppState();
    await state.initialize();

    // Default feed includes all 4 notification categories
    expect(state.activeNotifications.length, 4);
    expect(state.unreadNotificationCount, 4);
    expect(
      state.activeNotifications.map((e) => e.category).toSet(),
      NotificationCategory.values.toSet(),
    );

    // Updating preferences immediately filters active notifications
    await state.updateNotificationPreferences(customPrefs);
    expect(state.activeNotifications.length, 3);
    expect(
      state.activeNotifications
          .any((e) => e.category == NotificationCategory.quizNotification),
      isFalse,
    );

    // Mark all read zeroes unread count
    await state.markAllNotificationsRead();
    expect(state.unreadNotificationCount, 0);

    // Master mute disables all notifications
    await state.updateNotificationPreferences(
      customPrefs.copyWith(masterEnabled: false),
    );
    expect(state.activeNotifications, isEmpty);

    // Voice routing resolves reminders / notifications
    expect(
      VoiceCommandRouter.resolveCommand('open reminders')?.routePath,
      AppRoutes.notifications,
    );
    state.dispose();
  });

  testWidgets(
      'NotificationsScreen controls daily tips, lesson reminders, unfinished learning, quiz alerts, and schedule',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.notifications);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Notifications & Learning Reminders'), findsOneWidget);
    expect(find.text('4/4'), findsOneWidget);

    final listScrollable = find.byType(Scrollable).first;

    // Toggle off Quiz Notifications -> drops to 3/4
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('notif_toggle_quiz_notifications')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('notif_toggle_quiz_notifications')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('notif_toggle_quiz_notifications')),
    );
    await tester.pumpAndSettle();
    expect(find.text('3/4 On'), findsOneWidget);

    // Change schedule time to 06:00 PM & enable Quiet Hours
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('notif_time_06:00 PM')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('notif_time_06:00 PM')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notif_time_06:00 PM')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('notif_quiet_hours_switch')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('notif_quiet_hours_switch')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notif_quiet_hours_switch')));
    await tester.pumpAndSettle();

    // Pause all notifications via master switch
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('notif_master_switch')),
      -300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('notif_master_switch')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notif_master_switch')));
    await tester.pumpAndSettle();
    expect(find.text('All Muted'), findsOneWidget);

    // Re-enable and send Test Notification preview
    await tester.tap(find.byKey(const ValueKey('notif_master_switch')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('notif_test_preview_btn')),
      -300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('notif_test_preview_btn')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('notif_test_preview_btn')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Preview: Daily Learning Tip'), findsOneWidget);
  });

  test(
      'UserProfile & AppState manage license bookmarks, favourite lessons, personal notes, and cross-device sync',
      () async {
    final starter = UserProfile.starter(
      name: 'Meera Krishnan',
      email: 'meera@licensia.org',
    );
    final roundTrip = UserProfile.fromJson(starter.toJson());
    expect(roundTrip.favoriteLessonIds, contains('les_beg_2'));
    expect(roundTrip.personalNotes, isNotEmpty);
    expect(roundTrip.personalNotes.first.id, 'note_starter_1');

    final state = AppState();
    await state.initialize();

    // Toggle favourite lesson
    expect(state.isFavoriteLesson('les_beg_1'), isFalse);
    await state.toggleFavoriteLesson('les_beg_1');
    expect(state.isFavoriteLesson('les_beg_1'), isTrue);

    // Create, edit, and delete a personal note
    await state.savePersonalNote(
      title: 'CC BY-SA Translation Rule',
      body: 'Translated works must keep CC BY-SA 4.0 license.',
      linkedTopic: 'CC BY-SA',
    );
    final created = state.personalNotes.first;
    expect(created.title, 'CC BY-SA Translation Rule');

    await state.savePersonalNote(
      id: created.id,
      title: 'CC BY-SA ShareAlike Rule',
      body: 'Updated ShareAlike reminder.',
      linkedTopic: 'CC BY-SA 4.0',
    );
    expect(state.personalNotes.first.title, 'CC BY-SA ShareAlike Rule');

    await state.deletePersonalNote(created.id);
    expect(
      state.personalNotes.any((n) => n.id == created.id),
      isFalse,
    );

    // Quick-bookmark a license and verify sync ran
    await state.toggleBookmark(
      const BookmarkItem(
        id: 'cc_cc-by',
        title: 'CC BY — Attribution',
        category: 'Creative Commons',
        routePath: '/cc/cc-by',
        savedAt: '2026-12-30',
      ),
    );
    expect(state.isBookmarked('cc_cc-by'), isTrue);
    expect(state.syncStatus.lastSyncedAt, isNotNull);

    // Voice routing resolves saved content & notes
    expect(
      VoiceCommandRouter.resolveCommand('saved notes')?.routePath,
      AppRoutes.saved,
    );
    state.dispose();
  });

  testWidgets(
      'SavedLibraryScreen bookmarks licenses, manages favourite lessons & personal notes, and syncs across devices',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.saved);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Saved Content & Personal Notes'), findsOneWidget);
    expect(find.text('Personal Study Notes'), findsOneWidget);
    expect(find.text('Favourite Lessons'), findsWidgets);

    // Create a new personal note
    await tester.tap(find.byKey(const ValueKey('add_note_btn')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('note_title_field')),
      'TASL Checklist Reminder',
    );
    await tester.enterText(
      find.byKey(const ValueKey('note_topic_field')),
      'CC BY 4.0',
    );
    await tester.enterText(
      find.byKey(const ValueKey('note_body_field')),
      'Always credit Title, Author, Source, and License link.',
    );
    await tester.tap(find.byKey(const ValueKey('save_note_btn')));
    await tester.pumpAndSettle();

    expect(find.text('TASL Checklist Reminder'), findsOneWidget);

    // Delete starter note
    await tester.tap(find.byKey(const ValueKey('delete_note_note_starter_1')));
    await tester.pumpAndSettle();

    // Quick-bookmark CC BY license
    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('quick_bm_cc-by')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('quick_bm_cc-by')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick_bm_cc-by')));
    await tester.pumpAndSettle();
    expect(find.text('CC BY — Attribution'), findsOneWidget);

    // Sync across devices
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('saved_sync_btn')),
      -300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('saved_sync_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('saved_sync_btn')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Bookmarks, favourite lessons, and notes synced across devices.',
      ),
      findsOneWidget,
    );
  });

  test(
      'AppState downloads lessons offline, queues progress & quiz results offline, and auto-syncs on reconnect',
      () async {
    final state = AppState();
    await state.initialize();

    // Download one lesson then all lessons
    await state.downloadLessonForOffline(LearningModulesData.allLessons.first);
    expect(state.downloadedLessonCount, 1);
    expect(state.isLessonDownloaded('les_beg_1'), isTrue);

    await state.downloadAllLessonsForOffline();
    expect(state.downloadedLessonCount, 9);

    // Go offline -> record lesson progress & quiz result -> queued locally
    await state.setManualOfflineMode(true);
    expect(state.syncStatus.isOnline, isFalse);

    await state.toggleLessonCompletion('les_adv_2');
    await state.recordQuizResult(
      const QuizHistoryEntry(
        id: 'offline_q1',
        topicTitle: 'Offline Quiz',
        score: 4,
        totalQuestions: 5,
        completedAt: '2026-12-30',
      ),
    );
    expect(state.syncStatus.pendingChanges, greaterThanOrEqualTo(2));

    // Reconnect -> automatically synchronizes pending changes
    await state.setManualOfflineMode(false);
    expect(state.syncStatus.isOnline, isTrue);
    expect(state.syncStatus.pendingChanges, 0);
    expect(state.syncStatus.lastSyncedAt, isNotNull);
    state.dispose();
  });

  testWidgets(
      'LearningModulesScreen downloads lessons for offline reading, filters Offline Only, and syncs',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.compliance);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('0/9 Offline Ready'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('download_all_lessons_btn')));
    await tester.pumpAndSettle();
    expect(find.text('9/9 Offline Ready'), findsOneWidget);

    // Filter to Offline Only -> lessons stay visible
    await tester.tap(find.byKey(const ValueKey('filter_offline_only_chip')));
    await tester.pumpAndSettle();
    expect(
      find.text('How Copyright Protects Your Work Automatically'),
      findsOneWidget,
    );

    // Trigger manual sync
    await tester.tap(find.byKey(const ValueKey('sync_now_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Synced'), findsOneWidget);
  });

  test(
      'VoiceCommandRouter resolves English & Tamil voice commands and high-contrast themes enforce WCAG colors',
      () {
    expect(
      VoiceCommandRouter.resolveCommand('open quizzes')?.routePath,
      AppRoutes.quizzes,
    );
    expect(
      VoiceCommandRouter.resolveCommand('compare licenses')?.routePath,
      AppRoutes.ccCompare,
    );
    expect(
      VoiceCommandRouter.resolveCommand('அறிவு மையம்')?.routePath,
      AppRoutes.knowledge,
    );
    expect(
      VoiceCommandRouter.resolveCommand('பாடங்கள்')?.routePath,
      AppRoutes.compliance,
    );

    final hcLight = LicensiaTheme.highContrastLight;
    expect(hcLight.colorScheme.onSurface, const Color(0xFF000000));
    expect(hcLight.colorScheme.surface, const Color(0xFFFFFFFF));
    expect(hcLight.colorScheme.primary, const Color(0xFF003399));

    final hcDark = LicensiaTheme.highContrastDark;
    expect(hcDark.colorScheme.surface, const Color(0xFF000000));
    expect(hcDark.colorScheme.onSurface, const Color(0xFFFFFFFF));
  });

  testWidgets(
      'Accessibility controls adjust font scale, high-contrast theme, TTS, and voice navigation',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.settings);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    final listScrollable = find.byType(Scrollable).first;

    // 1. Adjust font scale to Large (120%)
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('font_scale_large')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('font_scale_large')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('font_scale_large')));
    await tester.pumpAndSettle();
    expect(find.text('120% Font'), findsOneWidget);

    // 2. Toggle High-Contrast Mode
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('high_contrast_switch')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('high_contrast_switch')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('high_contrast_switch')));
    await tester.pumpAndSettle();

    // 3. Trigger Text-to-Speech test button
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings_tts_test_btn')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings_tts_test_btn')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_tts_test_btn')));
    await tester.pumpAndSettle();
    expect(TtsService.instance.lastSpokenText, contains('LICENSIA'));

    // 4. Open Voice Navigation and navigate to Quiz Center by voice command
    await tester.tap(find.byKey(const ValueKey('settings_voice_nav_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('voice_command_field')),
      'open quizzes',
    );
    await tester.tap(find.byKey(const ValueKey('voice_command_go_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Interactive Quizzes & Assessment'), findsOneWidget);
  });

  test(
      'AppStrings and LocalizedContent provide English and Tamil translations for nav, buttons, lessons, quizzes, and notifications',
      () {
    const en = AppStrings(AppLanguage.english);
    const ta = AppStrings(AppLanguage.tamil);

    expect(en.navDashboard, 'Dashboard');
    expect(ta.navDashboard, 'முகப்பு');
    expect(ta.btnGetStarted, 'தொடங்குங்கள்');
    expect(ta.sampleNotifications.length, 3);
    expect(ta.sampleNotifications.first.title, isNot(en.sampleNotifications.first.title));

    for (final lesson in LearningModulesData.allLessons) {
      expect(
        LocalizedContent.lessonTitle(lesson, AppLanguage.tamil),
        isNot(lesson.title),
      );
    }
    for (final q in QuizBank.packs.expand((p) => p.questions)) {
      expect(
        LocalizedContent.questionPrompt(q, AppLanguage.tamil),
        isNot(q.prompt),
      );
      expect(
        LocalizedContent.questionExplanation(q, AppLanguage.tamil),
        isNot(q.explanation),
      );
    }
  });

  testWidgets(
      'LanguageSwitcher toggles English/Tamil live across navigation, lessons, quizzes, buttons, and notifications',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.dashboard);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    // Switch to Tamil via LanguageSwitcher
    await tester.tap(find.byKey(const ValueKey('lang_switch_ta')));
    await tester.pumpAndSettle();

    // Navigation, buttons, and snackbar notification switched to Tamil
    expect(find.text('முகப்பு'), findsOneWidget);
    expect(find.text('உரிமங்கள்'), findsWidgets);
    expect(find.text('பாடங்கள்'), findsWidgets);
    expect(find.text('அமைப்புகள்'), findsWidgets);

    // Open localized Notifications dialog
    await tester.tap(find.byKey(const ValueKey('dashboard_notifications_btn')));
    await tester.pumpAndSettle();
    expect(find.text('தினசரி சட்ட குறிப்பு தயாராக உள்ளது'), findsOneWidget);
    await tester.tap(find.text('மூடுக'));
    await tester.pumpAndSettle();

    // Lessons screen displays Tamil modules & lessons
    router.go(AppRoutes.compliance);
    await tester.pumpAndSettle();
    expect(find.text('கற்றல் தொகுதிகள் & சட்ட இணக்கம்'), findsOneWidget);
    expect(find.text('ஆரம்ப நிலை (3)'), findsOneWidget);

    // Quiz Runner displays Tamil question, options & explanation
    router.go('/quizzes/quiz_cc_mastery');
    await tester.pumpAndSettle();
    expect(find.text('பல தேர்வு'), findsOneWidget);
    expect(
      find.text('TASL ஆதாரக் குறிப்பு தரநிலையில் உள்ள நான்கு கூறுகள் யாவை?'),
      findsOneWidget,
    );
  });

  test(
      'KnowledgeBase covers legal terms, license info, and Q&As with verified sources and legal guidance',
      () {
    expect(
      KnowledgeBase.articles.any((a) => a.category == KnowledgeCategory.legalTerm),
      isTrue,
    );
    expect(
      KnowledgeBase.articles
          .any((a) => a.category == KnowledgeCategory.licenseInfo),
      isTrue,
    );
    expect(
      KnowledgeBase.articles
          .any((a) => a.category == KnowledgeCategory.educationalQuestion),
      isTrue,
    );
    for (final a in KnowledgeBase.articles) {
      expect(a.verifiedSource, isNotEmpty);
      expect(a.legalCounselGuidance, isNotEmpty);
    }
    final takedownMatches = KnowledgeBase.search(query: 'takedown');
    expect(takedownMatches, isNotEmpty);
    expect(takedownMatches.first.requiresLegalCounsel, isTrue);
  });

  testWidgets(
      'KnowledgeCentreScreen searches verified content, shows legal advice banner, and handles unmatched queries',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.knowledge);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Searchable Legal Knowledge Centre'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('legal_advice_disclaimer_banner')),
      findsOneWidget,
    );

    // Search for DMCA takedown -> shows verified Q&A with legal counsel flag
    await tester.enterText(
      find.byKey(const ValueKey('knowledge_search_field')),
      'takedown',
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'What should I do if I receive a copyright infringement or DMCA takedown notice?',
      ),
      findsOneWidget,
    );
    expect(find.text('Consult Attorney When Applying'), findsOneWidget);

    // Unmatched query displays safe non-hallucinated escalation message
    await tester.enterText(
      find.byKey(const ValueKey('knowledge_search_field')),
      'xyzunknownterm123',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('No verified entry matched "xyzunknownterm123"'),
      findsOneWidget,
    );
  });

  test(
      'RecommendationEngine adapts lessons and practice questions to missed answers, quiz performance, and completed topics',
      () {
    final profile = UserProfile.starter().copyWith(
      missedQuestionIds: const <String>['q_cr_3'],
    );
    final plan = RecommendationEngine.generate(profile);

    expect(plan.missedCount, 1);
    expect(plan.lessons, isNotEmpty);
    // q_cr_3 maps directly to les_int_2 (Commercial vs NonCommercial Boundaries)
    expect(plan.lessons.first.lesson.id, 'les_int_2');
    expect(plan.lessons.first.priority, RecommendationPriority.high);

    expect(plan.practiceQuestions, isNotEmpty);
    expect(plan.practiceQuestions.first.question.id, 'q_cr_3');
    expect(
      plan.practiceQuestions.first.reason,
      'Previously answered incorrectly',
    );
  });

  testWidgets(
      'Incorrect quiz answer feeds RecommendationsScreen and launches Personalized Practice Quiz',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: '/quizzes/quiz_cc_mastery');
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    // Answer Q1 (q_cc_1) INCORRECTLY (pick 1 instead of 0), Q2 & Q3 correctly
    await tester.tap(find.byKey(const ValueKey('runner_option_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('runner_next_btn')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('runner_option_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('runner_next_btn')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('runner_option_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('runner_next_btn')));
    await tester.pumpAndSettle();

    // Navigate to RecommendationsScreen
    router.go(AppRoutes.recommendations);
    await tester.pumpAndSettle();

    expect(find.text('Personalized Recommendations'), findsOneWidget);
    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Previously answered incorrectly'),
      300,
      scrollable: listScrollable,
    );
    expect(find.text('Previously answered incorrectly'), findsOneWidget);

    // Launch Personalized Practice Quiz
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('launch_recommended_quiz_btn')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('launch_recommended_quiz_btn')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('launch_recommended_quiz_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Personalized Practice Quiz'), findsOneWidget);
  });

  test(
      'AssessmentComparison calculates improvement percentage and areas requiring improvement',
      () {
    const pre = AssessmentAttempt(
      phase: AssessmentPhase.pre,
      totalScore: 2,
      totalQuestions: 8,
      domainScores: <String, int>{
        'domain_copyright': 1,
        'domain_cc': 1,
        'domain_attribution': 0,
        'domain_compliance': 0,
      },
      domainTotals: <String, int>{
        'domain_copyright': 2,
        'domain_cc': 2,
        'domain_attribution': 2,
        'domain_compliance': 2,
      },
      completedAt: '2026-12-30',
    );
    const post = AssessmentAttempt(
      phase: AssessmentPhase.post,
      totalScore: 6,
      totalQuestions: 8,
      domainScores: <String, int>{
        'domain_copyright': 2,
        'domain_cc': 2,
        'domain_attribution': 2,
        'domain_compliance': 0,
      },
      domainTotals: <String, int>{
        'domain_copyright': 2,
        'domain_cc': 2,
        'domain_attribution': 2,
        'domain_compliance': 2,
      },
      completedAt: '2026-12-30',
    );

    final comp = AssessmentComparison.compute(pre: pre, post: post);
    expect(comp.improvementPoints, 50);
    expect(comp.formattedImprovement, '+50%');
    expect(comp.areasRequiringImprovement.length, 1);
    expect(
      comp.areasRequiringImprovement.first.domain.id,
      'domain_compliance',
    );
  });

  testWidgets(
      'AssessmentScreen runs Pre and Post assessments, shows improvement % and weak areas',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.assessment);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    // 1. Run Pre-Learning Assessment (get 2/8 = 25% correct: Q1 & Q2 right, Q3-Q8 wrong)
    await tester.tap(find.byKey(const ValueKey('start_pre_assessment_btn')));
    await tester.pumpAndSettle();
    for (var i = 0; i < AssessmentBank.preQuestions.length; i++) {
      final q = AssessmentBank.preQuestions[i];
      final pick = i < 2 ? q.correctIndex : (q.correctIndex + 1) % q.options.length;
      await tester.tap(find.byKey(ValueKey('assess_opt_$pick')));
      await tester.pumpAndSettle();
    }
    expect(find.text('25%'), findsWidgets);

    // 2. Run Post-Learning Assessment (get 6/8 = 75% correct: Q1-Q6 right, Q7-Q8 wrong)
    await tester.tap(find.byKey(const ValueKey('start_post_assessment_btn')));
    await tester.pumpAndSettle();
    for (var i = 0; i < AssessmentBank.postQuestions.length; i++) {
      final q = AssessmentBank.postQuestions[i];
      final pick = i < 6 ? q.correctIndex : (q.correctIndex + 1) % q.options.length;
      await tester.tap(find.byKey(ValueKey('assess_opt_$pick')));
      await tester.pumpAndSettle();
    }

    expect(find.text('25%'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('+50%'), findsOneWidget);

    // Areas Requiring Improvement flags Commercial & Compliance
    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('study_weak_domain_compliance')),
      300,
      scrollable: listScrollable,
    );
    expect(
      find.byKey(const ValueKey('study_weak_domain_compliance')),
      findsOneWidget,
    );
  });

  test('QuizBank includes Multiple-Choice, True/False, and Scenario-Based questions with explanations',
      () {
    final allQuestions = QuizBank.packs.expand((p) => p.questions).toList();
    expect(
      allQuestions.any((q) => q.type == QuizQuestionType.multipleChoice),
      isTrue,
    );
    expect(
      allQuestions.any((q) => q.type == QuizQuestionType.trueFalse),
      isTrue,
    );
    expect(
      allQuestions.any((q) => q.type == QuizQuestionType.scenarioBased),
      isTrue,
    );
    for (final q in allQuestions) {
      expect(q.explanation, isNotEmpty);
      expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
    }
  });

  testWidgets(
      'QuizRunner runs MCQ, True/False & Scenario questions with scoring, explanations, answer review, and history',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.quizzes);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Interactive Quizzes & Assessment'), findsOneWidget);
    final initialScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('3 Recorded'),
      300,
      scrollable: initialScrollable,
    );
    expect(find.text('3 Recorded'), findsOneWidget);

    // Launch Creative Commons & Attribution Mastery pack (1 MCQ, 1 T/F, 1 Scenario)
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('launch_pack_quiz_cc_mastery')),
      -300,
      scrollable: initialScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('launch_pack_quiz_cc_mastery')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('launch_pack_quiz_cc_mastery')));
    await tester.pumpAndSettle();

    // Q1: Multiple Choice (correctIndex = 0)
    expect(find.text('Multiple Choice'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('runner_option_0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('runner_explanation_box')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('runner_next_btn')));
    await tester.pumpAndSettle();

    // Q2: True / False (correctIndex = 1)
    expect(find.text('True / False'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('runner_option_1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('runner_explanation_box')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('runner_next_btn')));
    await tester.pumpAndSettle();

    // Q3: Scenario-Based (correctIndex = 1)
    expect(find.text('Scenario-Based'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('runner_option_1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('runner_explanation_box')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('runner_next_btn')));
    await tester.pumpAndSettle();

    // Final score + Answer Review rendered
    expect(find.text('Final Score: 3 / 3 (100%)'), findsOneWidget);
    expect(find.text('Answer Review'), findsOneWidget);

    // Navigate back to Quiz Center and confirm history increased to 4 Recorded
    await tester.tap(find.byKey(const ValueKey('runner_back_center_btn')));
    await tester.pumpAndSettle();
    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('4 Recorded'),
      300,
      scrollable: listScrollable,
    );
    expect(find.text('4 Recorded'), findsOneWidget);
  });

  test(
      'LearningModulesData provides Beginner, Intermediate, and Advanced tiers with 9 lessons',
      () {
    expect(LearningModulesData.modules.length, 3);
    expect(LearningModulesData.totalLessonCount, 9);
    for (final lesson in LearningModulesData.allLessons) {
      expect(lesson.keyPoints, isNotEmpty);
      expect(lesson.practicalExample, isNotEmpty);
    }
  });

  testWidgets(
      'LearningModulesScreen filters tiers, opens lesson reader, and saves completion progress',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.compliance);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Learning Modules & Compliance'), findsOneWidget);
    expect(find.text('4/9 Completed'), findsOneWidget);

    // Filter to Advanced tier
    await tester.tap(find.byKey(const ValueKey('level_filter_advanced')));
    await tester.pumpAndSettle();
    expect(
      find.text('Open-Source Software vs Creative Commons Compatibility'),
      findsOneWidget,
    );

    // Toggle completion on Advanced lesson 1 -> button switches to Review Lesson and count increments to 5/9
    final listScrollable = find.byType(Scrollable).first;
    await tester.ensureVisible(
      find.byKey(const ValueKey('toggle_lesson_les_adv_1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('toggle_lesson_les_adv_1')));
    await tester.pumpAndSettle();
    expect(find.text('Review Lesson'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('5/9 Completed'),
      -300,
      scrollable: listScrollable,
    );
    expect(find.text('5/9 Completed'), findsOneWidget);
    expect(find.text('Advanced: 1/3'), findsOneWidget);

    // Open lesson reader dialog
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('open_lesson_les_adv_1')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('open_lesson_les_adv_1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open_lesson_les_adv_1')));
    await tester.pumpAndSettle();
    expect(find.text('Key Takeaways'), findsOneWidget);
    expect(
      find.text('Example: Shipping a Flutter APK + Web Portal'),
      findsOneWidget,
    );
  });

  test(
      'PracticalExamplesData covers all 7 media types with requirements and attributions',
      () {
    expect(PracticalExamplesData.examples.length, 7);
    final types =
        PracticalExamplesData.examples.map((e) => e.mediaType).toList();
    expect(
      types,
      containsAll(<String>[
        'Photographs',
        'Videos',
        'Music',
        'Educational Resources',
        'Research Papers',
        'Social Media',
        'Digital Artwork',
      ]),
    );
    for (final ex in PracticalExamplesData.examples) {
      expect(ex.licenseRequirements, isNotEmpty);
      expect(ex.correctAttribution, isNotEmpty);
      expect(ex.incorrectAttribution, isNotEmpty);
    }
  });

  testWidgets(
      'ApplicationsScreen filters practical examples and updates TASL Attribution Builder',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.applications);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Practical Examples & Attribution'), findsOneWidget);
    expect(find.text('Photographs'), findsWidgets);
    expect(find.text('Digital Artwork'), findsWidgets);

    // Filter to Music example
    await tester.tap(find.byKey(const ValueKey('media_filter_ex_music')));
    await tester.pumpAndSettle();
    expect(
      find.text('Adding Background Music to a Non-Profit Podcast'),
      findsOneWidget,
    );
    expect(find.text('License Requirements'), findsOneWidget);
    expect(find.text('Correct Attribution'), findsOneWidget);

    // Update Interactive TASL Attribution Builder
    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('builder_title_field')),
      300,
      scrollable: listScrollable,
    );
    await tester.enterText(
      find.byKey(const ValueKey('builder_title_field')),
      'Solar Grid Photo',
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('"Solar Grid Photo" by LICENSIA Team'),
      findsOneWidget,
    );
  });

  testWidgets(
      'CcComparisonScreen displays all 6 licenses and filters interactively',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.ccCompare);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Creative Commons Comparison Table'), findsOneWidget);
    expect(find.text('6 of 6 shown'), findsOneWidget);
    expect(find.text('Commercial Use'), findsOneWidget);
    expect(find.text('Adaptations'), findsOneWidget);
    expect(find.text('Redistribution'), findsOneWidget);
    expect(find.text('Sharing Conditions'), findsOneWidget);

    // Filter to Commercial + Adaptations + No ShareAlike -> only CC BY matches
    await tester.tap(find.byKey(const ValueKey('filter_commercial')));
    await tester.pumpAndSettle();
    expect(find.text('3 of 6 shown'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('filter_adaptations')));
    await tester.pumpAndSettle();
    expect(find.text('2 of 6 shown'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('filter_no_sharealike')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 6 shown'), findsOneWidget);
    expect(find.text('Top Match: CC BY'), findsOneWidget);

    // Reset filters restores all 6 licenses
    await tester.tap(find.byKey(const ValueKey('cc_compare_reset_btn')));
    await tester.pumpAndSettle();
    expect(find.text('6 of 6 shown'), findsOneWidget);
  });

  test('CcLicenseGuides provides all 6 Creative Commons 4.0 learning pages', () {
    expect(CcLicenseGuides.all.length, 6);
    final codes = CcLicenseGuides.all.map((g) => g.code).toList();
    expect(
      codes,
      containsAll(<String>[
        'CC BY',
        'CC BY-SA',
        'CC BY-ND',
        'CC BY-NC',
        'CC BY-NC-SA',
        'CC BY-NC-ND',
      ]),
    );
    for (final guide in CcLicenseGuides.all) {
      expect(guide.permissions, isNotEmpty);
      expect(guide.restrictions, isNotEmpty);
      expect(guide.attributionRequirements, isNotEmpty);
      expect(guide.sampleAttribution, isNotEmpty);
    }
  });

  testWidgets(
      'CcLicenseDetailScreen renders permissions, restrictions, attribution and switches licenses',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: '/cc/cc-by');
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('CC BY — Attribution'), findsOneWidget);
    expect(find.text('Permissions (What You Can Do)'), findsOneWidget);
    expect(find.text('Restrictions & Conditions'), findsOneWidget);
    expect(find.text('Attribution Requirements (TASL)'), findsOneWidget);

    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('cc_switcher_cc-by-nc-nd')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('cc_switcher_cc-by-nc-nd')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('cc_switcher_cc-by-nc-nd')));
    await tester.pumpAndSettle();

    expect(
      find.text('CC BY-NC-ND — Attribution-NonCommercial-NoDerivatives'),
      findsOneWidget,
    );
  });

  testWidgets(
      'LicensesScreen explains all 7 legal concepts with illustrations, search, and practical examples',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.licenses);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    // All 7 concept filter chips are visible
    for (final label in const [
      'Copyright',
      'Creative Commons',
      'Ownership',
      'Permission',
      'Restrictions',
      'Licensing',
      'Public Domain',
    ]) {
      expect(find.text(label), findsWidgets);
    }

    // Search filters directly to Public Domain
    await tester.enterText(
      find.byKey(const ValueKey('licenses_search_field')),
      'NASA',
    );
    await tester.pumpAndSettle();
    expect(find.text('Example: Classic Literature & NASA Imagery'), findsOneWidget);

    // Open Do & Avoid guide dialog
    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('detail_concept_public_domain')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('detail_concept_public_domain')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('detail_concept_public_domain')));
    await tester.pumpAndSettle();
    expect(find.text('Best Practices (Do)'), findsOneWidget);
    expect(find.text('Common Pitfalls (Avoid)'), findsOneWidget);
  });

  testWidgets(
      'Dynamic Dashboard filters categories, cycles daily tips, shows CC licenses and runs quizzes',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.dashboard);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    final listScrollable = find.byType(Scrollable).first;

    // Daily Legal Tip rotates cleanly
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('next_tip_btn')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('next_tip_btn')));
    await tester.pumpAndSettle();
    expect(
      find.text('Remember TASL for Creative Commons Attribution'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('next_tip_btn')));
    await tester.pumpAndSettle();
    expect(
      find.text('NonCommercial (NC) Applies to Use, Not the User'),
      findsOneWidget,
    );

    // Learning Categories filter Popular Topics
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('category_chip_open_source')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('category_chip_open_source')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('category_chip_open_source')));
    await tester.pumpAndSettle();
    expect(
      find.text('MIT vs Apache 2.0 vs GPL: Choosing Software Licenses'),
      findsOneWidget,
    );
    expect(
      find.text('Trade License Renewal Timelines & Grace Periods'),
      findsNothing,
    );

    // Creative Commons Information section renders
    await tester.scrollUntilVisible(
      find.text('Creative Commons Information'),
      300,
      scrollable: listScrollable,
    );
    expect(find.text('CC BY'), findsOneWidget);
    expect(find.text('CC BY-SA'), findsOneWidget);

    // Interactive Quiz runs and saves score
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('start_quiz_quiz_compliance')),
      300,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('start_quiz_quiz_compliance')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('start_quiz_quiz_compliance')));
    await tester.pumpAndSettle();

    // Answer Q1 & Q2
    await tester.tap(find.byKey(const ValueKey('quiz_option_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quiz_dialog_next_btn')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quiz_option_0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quiz_dialog_next_btn')));
    await tester.pumpAndSettle();

    expect(find.text('You scored 2 / 2 (100%)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quiz_dialog_finish_btn')));
    await tester.pumpAndSettle();
  });

  test('UserProfile serializes and deserializes with progress, quizzes, and bookmarks',
      () {
    final starter = UserProfile.starter(
      name: 'Priya Nair',
      email: 'priya@licensia.org',
    );
    final roundTrip = UserProfile.fromJson(starter.toJson());
    expect(roundTrip.name, 'Priya Nair');
    expect(roundTrip.email, 'priya@licensia.org');
    expect(roundTrip.initials, 'PN');
    expect(roundTrip.preferredLanguage, 'English');
    expect(roundTrip.learningProgress.completedModules, 4);
    expect(roundTrip.quizHistory.length, 3);
    expect(roundTrip.bookmarks.length, 3);
  });

  testWidgets('ProfileScreen displays progress, quizzes, bookmarks and saves edits',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.profile);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Learning Progress'), findsOneWidget);
    expect(find.text('Quiz History'), findsOneWidget);
    expect(find.text('Saved Bookmarks'), findsOneWidget);
    expect(find.text('Trade License Renewal Checklist'), findsOneWidget);

    // Remove a bookmark
    await tester.tap(find.byKey(const ValueKey('remove_bookmark_bm1')));
    await tester.pumpAndSettle();
    expect(find.text('Trade License Renewal Checklist'), findsNothing);

    // Edit profile name and save
    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile_name_field')),
      300,
      scrollable: listScrollable,
    );
    await tester.enterText(
      find.byKey(const ValueKey('profile_name_field')),
      'Ananya Rao',
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('profile_save_btn')),
      300,
      scrollable: listScrollable,
    );
    await tester.tap(find.byKey(const ValueKey('profile_save_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Profile & account settings saved.'), findsOneWidget);
    expect(find.text('Ananya Rao'), findsWidgets);
  });

  test('AuthValidators enforces strong password and email rules', () {
    expect(AuthValidators.validateEmail('invalid'), isNotNull);
    expect(AuthValidators.validateEmail('officer@licensia.org'), isNull);

    expect(AuthValidators.validatePassword('short'), isNotNull);
    expect(AuthValidators.validatePassword('alllowercase1!'), isNotNull);
    expect(AuthValidators.validatePassword('NoSpecialChar1'), isNotNull);
    expect(AuthValidators.validatePassword('StrongPass1@'), isNull);

    expect(
      AuthValidators.validateConfirmPassword('Mismatch1@', 'StrongPass1@'),
      isNotNull,
    );
    expect(
      AuthValidators.validateConfirmPassword('StrongPass1@', 'StrongPass1@'),
      isNull,
    );
  });

  testWidgets('Registration -> Email Verification -> Dashboard flow works',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.register);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('register_name_field')),
      'Aarav Sharma',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_email_field')),
      'aarav@licensia.org',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_password_field')),
      'Licensia@2026',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_confirm_field')),
      'Licensia@2026',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('register_submit_btn')),
    );
    await tester.tap(find.byKey(const ValueKey('register_submit_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Verify your email address'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('verify_refresh_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Active Licenses'), findsOneWidget);
  });

  testWidgets('Forgot password sends reset confirmation', (tester) async {
    tester.view.physicalSize = const Size(800, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.forgotPassword);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('forgot_email_field')),
      'officer@licensia.org',
    );
    await tester.tap(find.byKey(const ValueKey('forgot_submit_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Reset Link Sent'), findsOneWidget);
  });

  testWidgets('Guest access and Logout flow work end-to-end', (tester) async {
    tester.view.physicalSize = const Size(800, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.login);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('login_guest_btn')));
    await tester.tap(find.byKey(const ValueKey('login_guest_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Active Licenses'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Guest Access'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings_logout_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Why LICENSIA Exists'), findsOneWidget);
  });

  testWidgets(
      'Welcome screen introduces LICENSIA and Get Started navigates to Dashboard',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    expect(find.text('Why LICENSIA Exists'), findsOneWidget);
    expect(find.text('Key Benefits'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Legal Awareness Objectives'),
      300,
    );
    expect(find.text('Legal Awareness Objectives'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('welcome_get_started_btn')),
      -300,
    );
    await tester.tap(find.byKey(const ValueKey('welcome_get_started_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Active Licenses'), findsOneWidget);
  });

  testWidgets('Welcome screen Login button opens LoginScreen and signs in',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('welcome_login_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to LICENSIA'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('login_email_field')),
      'officer@licensia.org',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login_password_field')),
      'secret123',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('login_submit_btn')));
    await tester.tap(find.byKey(const ValueKey('login_submit_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Active Licenses'), findsOneWidget);
  });

  testWidgets('Welcome screen Explore button opens Licenses module',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('welcome_explore_btn')));
    await tester.pumpAndSettle();

    expect(find.text('License Inventory'), findsOneWidget);
  });

  testWidgets('LICENSIA renders mobile bottom navigation and routes cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.dashboard);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('LICENSIA'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Active Licenses'), findsOneWidget);

    await tester.tap(find.text('Licenses'));
    await tester.pumpAndSettle();
    expect(find.text('License Inventory'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('LICENSIA renders compact NavigationRail on Tablet width',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.dashboard);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isFalse);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('LICENSIA renders extended NavigationRail on Desktop width',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = createAppRouter(initialLocation: AppRoutes.dashboard);
    addTearDown(router.dispose);

    await tester.pumpWidget(LicensiaApp(router: router));
    await tester.pumpAndSettle();

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
    expect(find.byType(NavigationBar), findsNothing);
  });

  test('LICENSIA light theme uses Material 3 white and blue palette', () {
    final theme = LicensiaTheme.light;
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, LicensiaTheme.primaryBlue);
    expect(theme.colorScheme.surface, LicensiaTheme.pureWhite);
  });

  testWidgets('Preserved RainWaterApp shell still renders navigation',
      (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
