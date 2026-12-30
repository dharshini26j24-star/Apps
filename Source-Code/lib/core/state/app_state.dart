import 'package:material_ui/material_ui.dart';

import '../../features/admin/data/admin_models.dart';
import '../../features/admin/data/admin_repository.dart';
import '../../features/assessment/data/assessment_data.dart';
import '../../features/auth/data/auth_service.dart';
import '../../features/auth/data/auth_user.dart';
import '../../features/learning/data/learning_modules_data.dart';
import '../../features/learning/data/offline_lesson_storage.dart';
import '../../features/notifications/data/notification_settings.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/data/user_profile.dart';
import '../localization/app_localizations.dart';
import '../services/cloud_functions_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/firebase_database_service.dart';
import '../services/firebase_storage_service.dart';
import '../services/local_storage_service.dart';
import '../services/tts_service.dart';

/// Root application state for LICENSIA.
/// Manages theme preference, workspace context, auth session, and user profile.
class AppState extends ChangeNotifier {
  AppState({
    LocalStorageService? storage,
    AuthService? authService,
    ProfileRepository? profileRepository,
    OfflineLessonStorage? offlineLessonStorage,
    CloudSyncService? cloudSyncService,
    LicensiaDatabaseService? databaseService,
    FirebaseStorageService? storageService,
    CloudFunctionsService? functionsService,
    AdminRepository? adminRepository,
  })  : _storage = storage ?? LocalStorageService(),
        _authService = authService ?? AuthService(storage: storage),
        _profileRepository =
            profileRepository ?? ProfileRepository(storage: storage),
        _offlineLessonStorage =
            offlineLessonStorage ?? OfflineLessonStorage(storage: storage),
        _databaseService =
            databaseService ?? LicensiaDatabaseService(storage: storage),
        _storageService =
            storageService ?? FirebaseStorageService(storage: storage),
        _functionsService = functionsService ?? CloudFunctionsService(),
        _adminRepository = adminRepository ?? AdminRepository(storage: storage),
        _cloudSyncService =
            cloudSyncService ?? CloudSyncService(storage: storage);

  final LocalStorageService _storage;
  final AuthService _authService;
  final ProfileRepository _profileRepository;
  final OfflineLessonStorage _offlineLessonStorage;
  final LicensiaDatabaseService _databaseService;
  final FirebaseStorageService _storageService;
  final CloudFunctionsService _functionsService;
  final AdminRepository _adminRepository;
  final CloudSyncService _cloudSyncService;

  ThemeMode _themeMode = ThemeMode.system;
  String _workspaceName = 'Default Organization';
  AuthUser? _currentUser;
  UserProfile _userProfile = UserProfile.starter();
  Map<String, OfflineLessonSnapshot> _offlineLessons =
      <String, OfflineLessonSnapshot>{};
  SyncStatus _syncStatus = const SyncStatus(
    isOnline: true,
    isSyncing: false,
    pendingChanges: 0,
    usingFirebase: false,
  );
  bool _manualOfflineMode = false;
  double _fontScale = 1.0;
  bool _highContrast = false;
  double _speechRate = 0.5;
  NotificationPreferences _notificationPrefs = const NotificationPreferences();
  Set<String> _readNotificationIds = <String>{};
  AdminWorkspaceState _adminWorkspace = AdminRepository.buildSeededWorkspace();
  String? _authorizedAdminEmail;
  bool _initialized = false;

  ThemeMode get themeMode => _themeMode;
  AppLanguage get language => _userProfile.preferredLanguage == 'Tamil'
      ? AppLanguage.tamil
      : AppLanguage.english;
  bool get isTamil => language == AppLanguage.tamil;
  double get fontScale => _fontScale;
  bool get highContrast => _highContrast;
  double get speechRate => _speechRate;
  NotificationPreferences get notificationPrefs => _notificationPrefs;
  List<SmartNotificationItem> get activeNotifications =>
      NotificationEngine.buildFeed(
        prefs: _notificationPrefs,
        profile: _userProfile,
        language: language,
        readIds: _readNotificationIds,
      );
  int get unreadNotificationCount =>
      activeNotifications.where((item) => !item.isRead).length;
  String get workspaceName => _workspaceName;
  AuthUser? get currentUser => _currentUser;
  UserProfile get userProfile => _userProfile;
  Map<String, OfflineLessonSnapshot> get offlineLessons => _offlineLessons;
  int get downloadedLessonCount => _offlineLessons.length;
  SyncStatus get syncStatus => _syncStatus;
  bool get isOfflineMode => _manualOfflineMode || !_syncStatus.isOnline;
  bool isLessonDownloaded(String lessonId) =>
      _offlineLessons.containsKey(lessonId);
  AssessmentAttempt? get preAssessment => _userProfile.preAssessment;
  AssessmentAttempt? get postAssessment => _userProfile.postAssessment;
  List<String> get missedQuestionIds => _userProfile.missedQuestionIds;
  List<String> get favoriteLessonIds => _userProfile.favoriteLessonIds;
  List<PersonalNote> get personalNotes => _userProfile.personalNotes;
  bool isFavoriteLesson(String lessonId) =>
      _userProfile.favoriteLessonIds.contains(lessonId);
  AssessmentComparison get assessmentComparison => AssessmentComparison.compute(
        pre: _userProfile.preAssessment,
        post: _userProfile.postAssessment,
      );
  String? get userEmail => _currentUser?.email;
  bool get isSignedIn => _currentUser != null && !_currentUser!.isGuest;
  bool get isGuest => _currentUser?.isGuest ?? false;
  bool get isEmailVerified => _currentUser?.emailVerified ?? false;
  bool get isUsingFirebase => _authService.isUsingFirebase;
  LicensiaDatabaseService get databaseService => _databaseService;
  FirebaseStorageService get storageService => _storageService;
  CloudFunctionsService get functionsService => _functionsService;
  AdminWorkspaceState get adminWorkspace => _adminWorkspace;
  bool get isAdminAuthorized =>
      _authorizedAdminEmail != null ||
      AdminRepository.hasAdminRole(_currentUser);
  String get adminActorEmail =>
      _authorizedAdminEmail ??
      (_currentUser != null && AdminRepository.hasAdminRole(_currentUser)
          ? _currentUser!.email
          : '');
  String get currentRoleLabel => isAdminAuthorized
      ? UserRole.admin.label
      : (_currentUser?.isGuest == true
          ? 'Guest'
          : (_currentUser?.role.label ?? UserRole.learner.label));
  String get authProviderLabel =>
      isUsingFirebase ? 'Firebase Auth' : 'Firebase Ready (Offline Mode)';
  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;
    final savedTheme = await _storage.getThemeModeName();
    _themeMode = _parseThemeMode(savedTheme);
    _workspaceName = await _storage.getWorkspaceName();
    _currentUser = await _authService.loadCurrentUser();
    _userProfile = await _profileRepository.loadProfile(
      fallbackName: _currentUser?.displayName,
      fallbackEmail: _currentUser?.email,
    );
    _workspaceName = _userProfile.organization;
    final a11y = await _storage.getAccessibilityPrefs();
    _fontScale = ((a11y['fontScale'] as num?)?.toDouble() ?? 1.0).clamp(0.85, 1.45);
    _highContrast = (a11y['highContrast'] as bool?) ?? false;
    _speechRate = ((a11y['speechRate'] as num?)?.toDouble() ?? 0.5).clamp(0.3, 1.0);
    await TtsService.instance.setSpeechRate(_speechRate);
    final notifRaw = await _storage.getNotificationPrefs();
    _notificationPrefs = notifRaw.isEmpty
        ? NotificationPreferences(
            masterEnabled: _userProfile.notificationsEnabled,
          )
        : NotificationPreferences.fromJson(notifRaw);
    _readNotificationIds = (await _storage.getReadNotificationIds()).toSet();
    _adminWorkspace = await _adminRepository.loadWorkspace();
    _offlineLessons = await _offlineLessonStorage.loadAll();
    final syncMeta = await _cloudSyncService.loadSyncMeta();
    final detectedOnline = await _cloudSyncService.checkOnline();
    _syncStatus = SyncStatus(
      isOnline: _manualOfflineMode ? false : detectedOnline,
      isSyncing: false,
      pendingChanges: (syncMeta['pendingChanges'] as num?)?.toInt() ?? 0,
      usingFirebase: _cloudSyncService.isUsingFirebase,
      lastSyncedAt: syncMeta['lastSyncedAt'] as String?,
    );
    _cloudSyncService.listenForReconnect((online) {
      if (_manualOfflineMode) return;
      setConnectivityForSync(online);
    });
    _initialized = true;
    notifyListeners();
    if (_syncStatus.isOnline && _syncStatus.pendingChanges > 0) {
      await syncNow();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeModeName(mode.name);
  }

  Future<void> setLanguage(AppLanguage lang) async {
    final target = lang.profileValue;
    if (_userProfile.preferredLanguage == target) return;
    _userProfile = _userProfile.copyWith(preferredLanguage: target);
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
  }

  Future<void> setFontScale(double scale) async {
    final clamped = scale.clamp(0.85, 1.45);
    if ((_fontScale - clamped).abs() < 0.005) return;
    _fontScale = clamped;
    notifyListeners();
    await _persistAccessibility();
  }

  Future<void> setHighContrast(bool enabled) async {
    if (_highContrast == enabled) return;
    _highContrast = enabled;
    notifyListeners();
    await _persistAccessibility();
  }

  Future<void> setSpeechRate(double rate) async {
    final clamped = rate.clamp(0.3, 1.0);
    if ((_speechRate - clamped).abs() < 0.005) return;
    _speechRate = clamped;
    notifyListeners();
    await TtsService.instance.setSpeechRate(_speechRate);
    await _persistAccessibility();
  }

  Future<void> _persistAccessibility() async {
    await _storage.saveAccessibilityPrefs(
      fontScale: _fontScale,
      highContrast: _highContrast,
      speechRate: _speechRate,
    );
  }

  Future<void> updateNotificationPreferences(
    NotificationPreferences prefs,
  ) async {
    _notificationPrefs = prefs;
    if (_userProfile.notificationsEnabled != prefs.masterEnabled) {
      _userProfile = _userProfile.copyWith(
        notificationsEnabled: prefs.masterEnabled,
      );
      await _profileRepository.saveProfile(_userProfile);
    }
    notifyListeners();
    await _storage.saveNotificationPrefs(prefs.toJson());
    await _queueOrSyncChange();
  }

  Future<void> markNotificationRead(String id) async {
    if (_readNotificationIds.contains(id)) return;
    _readNotificationIds = Set<String>.from(_readNotificationIds)..add(id);
    notifyListeners();
    await _storage.saveReadNotificationIds(_readNotificationIds.toList());
  }

  Future<void> markAllNotificationsRead() async {
    final ids = activeNotifications.map((item) => item.id).toSet();
    _readNotificationIds = Set<String>.from(_readNotificationIds)..addAll(ids);
    notifyListeners();
    await _storage.saveReadNotificationIds(_readNotificationIds.toList());
  }

  Future<void> resetReadNotifications() async {
    _readNotificationIds = <String>{};
    notifyListeners();
    await _storage.saveReadNotificationIds(const <String>[]);
  }

  Future<void> setWorkspaceName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == _workspaceName) return;
    _workspaceName = trimmed;
    _userProfile = _userProfile.copyWith(organization: trimmed);
    notifyListeners();
    await _storage.saveWorkspaceName(trimmed);
    await _profileRepository.saveProfile(_userProfile);
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? avatarPresetId,
    String? photoUrl,
    bool clearPhotoUrl = false,
    String? preferredLanguage,
    String? organization,
    bool? notificationsEnabled,
  }) async {
    _userProfile = _userProfile.copyWith(
      name: name?.trim().isNotEmpty == true ? name!.trim() : null,
      email: email?.trim().isNotEmpty == true ? email!.trim() : null,
      avatarPresetId: avatarPresetId,
      photoUrl: photoUrl,
      clearPhotoUrl: clearPhotoUrl,
      preferredLanguage: preferredLanguage,
      organization: organization?.trim().isNotEmpty == true
          ? organization!.trim()
          : null,
      notificationsEnabled: notificationsEnabled,
    );
    _workspaceName = _userProfile.organization;
    notifyListeners();
    await _storage.saveWorkspaceName(_workspaceName);
    await _profileRepository.saveProfile(_userProfile);
  }

  bool isBookmarked(String id) {
    return _userProfile.bookmarks.any((item) => item.id == id);
  }

  Future<void> toggleBookmark(BookmarkItem item) async {
    final exists = isBookmarked(item.id);
    final updated = exists
        ? _userProfile.bookmarks.where((b) => b.id != item.id).toList()
        : <BookmarkItem>[item, ..._userProfile.bookmarks];
    _userProfile = _userProfile.copyWith(bookmarks: updated);
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
    await _queueOrSyncChange();
  }

  Future<void> removeBookmark(String id) async {
    final updated =
        _userProfile.bookmarks.where((b) => b.id != id).toList();
    _userProfile = _userProfile.copyWith(bookmarks: updated);
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
    await _queueOrSyncChange();
  }

  Future<void> toggleFavoriteLesson(String lessonId) async {
    final ids = List<String>.from(_userProfile.favoriteLessonIds);
    if (ids.contains(lessonId)) {
      ids.remove(lessonId);
    } else {
      ids.insert(0, lessonId);
    }
    _userProfile = _userProfile.copyWith(favoriteLessonIds: ids);
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
    await _queueOrSyncChange();
  }

  Future<void> savePersonalNote({
    String? id,
    required String title,
    required String body,
    required String linkedTopic,
  }) async {
    final cleanTitle = title.trim();
    final cleanBody = body.trim();
    if (cleanTitle.isEmpty || cleanBody.isEmpty) return;

    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final notes = List<PersonalNote>.from(_userProfile.personalNotes);

    if (id != null) {
      final index = notes.indexWhere((n) => n.id == id);
      if (index >= 0) {
        notes[index] = notes[index].copyWith(
          title: cleanTitle,
          body: cleanBody,
          linkedTopic: linkedTopic.trim().isEmpty ? 'General' : linkedTopic.trim(),
          updatedAt: stamp,
        );
      }
    } else {
      notes.insert(
        0,
        PersonalNote(
          id: 'note_${now.millisecondsSinceEpoch}',
          title: cleanTitle,
          body: cleanBody,
          linkedTopic: linkedTopic.trim().isEmpty ? 'General' : linkedTopic.trim(),
          updatedAt: stamp,
        ),
      );
    }

    _userProfile = _userProfile.copyWith(personalNotes: notes);
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
    await _queueOrSyncChange();
  }

  Future<void> deletePersonalNote(String id) async {
    final notes =
        _userProfile.personalNotes.where((n) => n.id != id).toList();
    _userProfile = _userProfile.copyWith(personalNotes: notes);
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
    await _queueOrSyncChange();
  }

  Future<void> recordQuizResult(QuizHistoryEntry entry) async {
    final updated = <QuizHistoryEntry>[entry, ..._userProfile.quizHistory];
    _userProfile = _userProfile.copyWith(quizHistory: updated);
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
    await _queueOrSyncChange();
  }

  Future<void> recordQuestionOutcomes({
    List<String> missedIds = const <String>[],
    List<String> masteredIds = const <String>[],
  }) async {
    final next = Set<String>.from(_userProfile.missedQuestionIds)
      ..removeAll(masteredIds)
      ..addAll(missedIds);
    _userProfile = _userProfile.copyWith(missedQuestionIds: next.toList());
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
  }

  Future<void> saveAssessmentAttempt(AssessmentAttempt attempt) async {
    final historyEntry = QuizHistoryEntry(
      id: 'assess_${attempt.phase.name}_${DateTime.now().millisecondsSinceEpoch}',
      topicTitle: attempt.phase == AssessmentPhase.pre
          ? 'Pre-Learning Assessment'
          : 'Post-Learning Assessment',
      score: attempt.totalScore,
      totalQuestions: attempt.totalQuestions,
      completedAt: attempt.completedAt,
    );
    _userProfile = _userProfile.copyWith(
      preAssessment: attempt.phase == AssessmentPhase.pre ? attempt : null,
      postAssessment: attempt.phase == AssessmentPhase.post ? attempt : null,
      quizHistory: <QuizHistoryEntry>[historyEntry, ..._userProfile.quizHistory],
    );
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
  }

  Future<void> resetAssessments() async {
    _userProfile = _userProfile.copyWith(clearAssessments: true);
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
  }

  Future<void> updateLearningProgress(LearningProgress progress) async {
    _userProfile = _userProfile.copyWith(learningProgress: progress);
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
    await _queueOrSyncChange();
  }

  Future<void> downloadLessonForOffline(LearningLesson lesson) async {
    _offlineLessons = await _offlineLessonStorage.saveLesson(lesson);
    notifyListeners();
    await _queueOrSyncChange();
  }

  Future<void> downloadAllLessonsForOffline() async {
    _offlineLessons = await _offlineLessonStorage
        .saveAllLessons(LearningModulesData.allLessons);
    notifyListeners();
    await _queueOrSyncChange();
  }

  Future<void> removeDownloadedLesson(String lessonId) async {
    _offlineLessons = await _offlineLessonStorage.removeLesson(lessonId);
    notifyListeners();
  }

  Future<void> clearDownloadedLessons() async {
    _offlineLessons = await _offlineLessonStorage.clearAll();
    notifyListeners();
  }

  Future<void> setManualOfflineMode(bool offline) async {
    _manualOfflineMode = offline;
    await setConnectivityForSync(!offline);
  }

  /// Updates online status and automatically flushes queued learning progress
  /// and quiz results to Firebase when internet access returns.
  Future<void> setConnectivityForSync(bool online) async {
    final wasOffline = !_syncStatus.isOnline;
    _syncStatus = _syncStatus.copyWith(
      isOnline: online,
      usingFirebase: _cloudSyncService.isUsingFirebase,
      clearError: true,
    );
    notifyListeners();
    if (online && (wasOffline || _syncStatus.pendingChanges > 0)) {
      await syncNow();
    }
  }

  Future<void> _queueOrSyncChange() async {
    final nextPending = _syncStatus.pendingChanges + 1;
    _syncStatus = _syncStatus.copyWith(pendingChanges: nextPending);
    await _cloudSyncService.saveSyncMeta(
      pendingChanges: nextPending,
      lastSyncedAt: _syncStatus.lastSyncedAt,
    );
    notifyListeners();
    if (_syncStatus.isOnline && !_manualOfflineMode) {
      await syncNow();
    }
  }

  Future<bool> syncNow() async {
    if (!_syncStatus.isOnline || _manualOfflineMode) {
      return false;
    }
    _syncStatus = _syncStatus.copyWith(isSyncing: true, clearError: true);
    notifyListeners();
    try {
      final uid = _currentUser?.uid ?? 'local_member';
      final stamp = await _cloudSyncService.pushToFirebase(
        userId: uid,
        profile: _userProfile,
        downloadedLessonIds: _offlineLessons.keys.toList(),
      );
      _syncStatus = _syncStatus.copyWith(
        isSyncing: false,
        pendingChanges: 0,
        lastSyncedAt: stamp,
        usingFirebase: _cloudSyncService.isUsingFirebase,
        clearError: true,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _syncStatus = _syncStatus.copyWith(
        isSyncing: false,
        lastError: 'Sync paused — will retry when connection stabilizes.',
      );
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, int>> seedFirebaseCollections() async {
    final uid = _currentUser?.uid ?? 'local_member';
    await _databaseService.seedCatalogCollections();
    await _databaseService.upsertUser(uid, _userProfile);
    await _databaseService.saveLearningProgress(
      userId: uid,
      progress: _userProfile.learningProgress,
      favoriteLessonIds: _userProfile.favoriteLessonIds,
      personalNotes: _userProfile.personalNotes,
    );
    for (final entry in _userProfile.quizHistory) {
      await _databaseService.saveResult(userId: uid, entry: entry);
    }
    for (final bookmark in _userProfile.bookmarks) {
      await _databaseService.saveBookmark(userId: uid, bookmark: bookmark);
    }
    await _functionsService.syncUserProgress(
      userId: uid,
      progress: _userProfile.learningProgress,
      favoriteLessonIds: _userProfile.favoriteLessonIds,
    );
    return _databaseService.getCollectionCounts(userId: uid);
  }

  Future<StoredAssetRecord> exportProfileBackupToStorage() async {
    final uid = _currentUser?.uid ?? 'local_member';
    final jsonText = _userProfile.toJson().toString();
    return _storageService.uploadUserExport(
      userId: uid,
      fileName: 'licensia_backup_$uid.json',
      jsonContent: jsonText,
    );
  }

  @override
  void dispose() {
    _cloudSyncService.dispose();
    super.dispose();
  }

  bool isLessonCompleted(String lessonId) {
    return _userProfile.learningProgress.completedLessonIds.contains(lessonId);
  }

  Future<void> toggleLessonCompletion(String lessonId) async {
    final current = _userProfile.learningProgress;
    final ids = List<String>.from(current.completedLessonIds);
    final wasCompleted = ids.contains(lessonId);
    if (wasCompleted) {
      ids.remove(lessonId);
    } else {
      ids.add(lessonId);
    }

    final total = LearningModulesData.totalLessonCount;
    final nextHours = (current.hoursLearned + (wasCompleted ? -0.2 : 0.2))
        .clamp(0.0, 999.0);
    final updated = current.copyWith(
      completedLessonIds: ids,
      completedModules: ids.length,
      totalModules: total,
      hoursLearned: double.parse(nextHours.toStringAsFixed(1)),
    );
    await updateLearningProgress(updated);
  }

  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final user = await _authService.register(
      displayName: displayName,
      email: email,
      password: password,
    );
    _currentUser = user;
    _userProfile = _userProfile.copyWith(
      name: user.displayName,
      email: user.email,
    );
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
    return user;
  }

  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = await _authService.signIn(
      email: email,
      password: password,
    );
    _currentUser = user;
    _userProfile = _userProfile.copyWith(
      name: user.displayName,
      email: user.email,
    );
    notifyListeners();
    await _profileRepository.saveProfile(_userProfile);
    return user;
  }

  Future<AuthUser> continueAsGuest() async {
    final guest = await _authService.continueAsGuest();
    _currentUser = guest;
    notifyListeners();
    return guest;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }

  Future<void> sendEmailVerification() async {
    await _authService.sendEmailVerification();
  }

  Future<bool> refreshVerificationStatus() async {
    final updated = await _authService.reloadVerificationStatus();
    _currentUser = updated;
    notifyListeners();
    return updated?.emailVerified ?? false;
  }

  /// Authorizes an administrator session using RBAC credentials.
  bool authorizeAdminSession({
    required String email,
    required String passcode,
  }) {
    if (!AdminRepository.verifyAdminCredentials(
      email: email,
      passcode: passcode,
    )) {
      return false;
    }
    _authorizedAdminEmail = email.trim().toLowerCase();
    _appendAdminAudit('Admin Login', 'Unlocked secure administrator portal');
    notifyListeners();
    _adminRepository.saveWorkspace(_adminWorkspace);
    return true;
  }

  /// Locks the administrator portal session.
  void lockAdminSession() {
    if (_authorizedAdminEmail != null) {
      _appendAdminAudit('Admin Logout', 'Locked secure administrator portal');
    }
    _authorizedAdminEmail = null;
    if (_currentUser?.isAdmin == true) {
      _currentUser = _currentUser!.copyWith(role: UserRole.learner);
    }
    notifyListeners();
    _adminRepository.saveWorkspace(_adminWorkspace);
  }

  void _requireAdmin() {
    if (!isAdminAuthorized) {
      throw StateError('Access Denied: Administrator role required.');
    }
  }

  void _appendAdminAudit(String action, String target) {
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final entry = AdminAuditEntry(
      id: 'aud_${now.millisecondsSinceEpoch}',
      actorEmail: adminActorEmail.isEmpty ? 'admin@licensia.org' : adminActorEmail,
      action: action,
      target: target,
      timestamp: stamp,
    );
    _adminWorkspace = _adminWorkspace.copyWith(
      auditLog: <AdminAuditEntry>[entry, ..._adminWorkspace.auditLog],
    );
  }

  Future<void> upsertAdminUser(AdminUserRecord record) async {
    _requireAdmin();
    final list = List<AdminUserRecord>.from(_adminWorkspace.users);
    final idx = list.indexWhere((u) => u.uid == record.uid);
    if (idx >= 0) {
      list[idx] = record;
    } else {
      list.insert(0, record);
    }
    _adminWorkspace = _adminWorkspace.copyWith(users: list);
    _appendAdminAudit(
      idx >= 0 ? 'Updated User' : 'Added User',
      '${record.email} (${record.role.label}, ${record.isActive ? 'Active' : 'Suspended'})',
    );
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> deleteAdminUser(String uid) async {
    _requireAdmin();
    final updated =
        _adminWorkspace.users.where((u) => u.uid != uid).toList();
    _adminWorkspace = _adminWorkspace.copyWith(users: updated);
    _appendAdminAudit('Deleted User', uid);
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> upsertManagedLesson(ManagedLessonRecord lesson) async {
    _requireAdmin();
    final list = List<ManagedLessonRecord>.from(_adminWorkspace.lessons);
    final idx = list.indexWhere((l) => l.id == lesson.id);
    if (idx >= 0) {
      list[idx] = lesson;
    } else {
      list.insert(0, lesson);
    }
    _adminWorkspace = _adminWorkspace.copyWith(lessons: list);
    _appendAdminAudit(
      idx >= 0 ? 'Updated Lesson' : 'Created Lesson',
      '${lesson.title} (${lesson.level})',
    );
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> deleteManagedLesson(String id) async {
    _requireAdmin();
    final updated =
        _adminWorkspace.lessons.where((l) => l.id != id).toList();
    _adminWorkspace = _adminWorkspace.copyWith(lessons: updated);
    _appendAdminAudit('Deleted Lesson', id);
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> upsertManagedLicence(ManagedLicenceRecord licence) async {
    _requireAdmin();
    final list = List<ManagedLicenceRecord>.from(_adminWorkspace.licences);
    final idx = list.indexWhere((l) => l.slug == licence.slug);
    if (idx >= 0) {
      list[idx] = licence;
    } else {
      list.insert(0, licence);
    }
    _adminWorkspace = _adminWorkspace.copyWith(licences: list);
    _appendAdminAudit(
      idx >= 0 ? 'Updated Licence' : 'Created Licence',
      '${licence.code} — ${licence.fullName}',
    );
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> deleteManagedLicence(String slug) async {
    _requireAdmin();
    final updated =
        _adminWorkspace.licences.where((l) => l.slug != slug).toList();
    _adminWorkspace = _adminWorkspace.copyWith(licences: updated);
    _appendAdminAudit('Deleted Licence', slug);
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> upsertLearningMaterial(LearningMaterialRecord material) async {
    _requireAdmin();
    final list = List<LearningMaterialRecord>.from(_adminWorkspace.materials);
    final idx = list.indexWhere((m) => m.id == material.id);
    if (idx >= 0) {
      list[idx] = material;
    } else {
      list.insert(0, material);
    }
    _adminWorkspace = _adminWorkspace.copyWith(materials: list);
    _appendAdminAudit(
      idx >= 0 ? 'Updated Material' : 'Published Material',
      '${material.title} (${material.format})',
    );
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> deleteLearningMaterial(String id) async {
    _requireAdmin();
    final updated =
        _adminWorkspace.materials.where((m) => m.id != id).toList();
    _adminWorkspace = _adminWorkspace.copyWith(materials: updated);
    _appendAdminAudit('Deleted Material', id);
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> upsertManagedQuizQuestion(
    ManagedQuizQuestionRecord question,
  ) async {
    _requireAdmin();
    final list =
        List<ManagedQuizQuestionRecord>.from(_adminWorkspace.quizQuestions);
    final idx = list.indexWhere((q) => q.id == question.id);
    if (idx >= 0) {
      list[idx] = question;
    } else {
      list.insert(0, question);
    }
    _adminWorkspace = _adminWorkspace.copyWith(quizQuestions: list);
    _appendAdminAudit(
      idx >= 0 ? 'Updated Quiz Question' : 'Added Quiz Question',
      '${question.questionType}: ${question.prompt}',
    );
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> deleteManagedQuizQuestion(String id) async {
    _requireAdmin();
    final updated =
        _adminWorkspace.quizQuestions.where((q) => q.id != id).toList();
    _adminWorkspace = _adminWorkspace.copyWith(quizQuestions: updated);
    _appendAdminAudit('Deleted Quiz Question', id);
    notifyListeners();
    await _adminRepository.saveWorkspace(_adminWorkspace);
  }

  Future<void> signOut() async {
    _authorizedAdminEmail = null;
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  static ThemeMode _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

/// InheritedNotifier scope exposing [AppState] cleanly to the widget tree.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
