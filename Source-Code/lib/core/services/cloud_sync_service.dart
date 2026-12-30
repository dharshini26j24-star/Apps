import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../features/auth/data/firebase_initializer.dart';
import '../../features/profile/data/user_profile.dart';
import 'firebase_database_service.dart';
import 'local_storage_service.dart';

/// Live synchronization status between offline local storage and Firebase.
class SyncStatus {
  const SyncStatus({
    required this.isOnline,
    required this.isSyncing,
    required this.pendingChanges,
    required this.usingFirebase,
    this.lastSyncedAt,
    this.lastError,
  });

  final bool isOnline;
  final bool isSyncing;
  final int pendingChanges;
  final bool usingFirebase;
  final String? lastSyncedAt;
  final String? lastError;

  String get backendLabel =>
      usingFirebase ? 'Firebase Cloud Firestore' : 'Firebase Ready (Local Sync)';

  SyncStatus copyWith({
    bool? isOnline,
    bool? isSyncing,
    int? pendingChanges,
    bool? usingFirebase,
    String? lastSyncedAt,
    String? lastError,
    bool clearError = false,
  }) {
    return SyncStatus(
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      pendingChanges: pendingChanges ?? this.pendingChanges,
      usingFirebase: usingFirebase ?? this.usingFirebase,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

/// Synchronizes learning progress and quiz results to Firebase Cloud Firestore
/// automatically whenever internet connectivity returns.
class CloudSyncService {
  CloudSyncService({
    LocalStorageService? storage,
    LicensiaDatabaseService? database,
    this.useFirebaseOverride,
  })  : _storage = storage ?? LocalStorageService(),
        _database = database ??
            LicensiaDatabaseService(
              storage: storage,
              useFirebaseOverride: useFirebaseOverride,
            );

  static const String _syncMetaKey = 'licensia_sync_meta';

  final LocalStorageService _storage;
  final LicensiaDatabaseService _database;
  final bool? useFirebaseOverride;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  bool get isUsingFirebase =>
      useFirebaseOverride ?? FirebaseInitializer.isReady;

  Future<bool> checkOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      // Assume online in headless test environments unless offline mode is toggled.
      return true;
    }
  }

  void listenForReconnect(void Function(bool online) onChanged) {
    _connectivitySub?.cancel();
    try {
      _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
        final online = results.any((r) => r != ConnectivityResult.none);
        onChanged(online);
      });
    } catch (_) {
      // Safe no-op when connectivity plugin channel is absent in unit tests.
    }
  }

  Future<Map<String, dynamic>> loadSyncMeta() async {
    return _storage.readJson(_syncMetaKey);
  }

  Future<void> saveSyncMeta({
    required int pendingChanges,
    String? lastSyncedAt,
  }) async {
    await _storage.writeJson(_syncMetaKey, <String, dynamic>{
      'pendingChanges': pendingChanges,
      'lastSyncedAt': lastSyncedAt,
    });
  }

  /// Pushes user profile, learning progress, quiz results, and bookmarks
  /// across the normalized Firestore collections (`users`, `learning_progress`,
  /// `results`, `bookmarks`) when online.
  Future<String> pushToFirebase({
    required String userId,
    required UserProfile profile,
    required List<String> downloadedLessonIds,
  }) async {
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    await _database.upsertUser(userId, profile);
    await _database.saveLearningProgress(
      userId: userId,
      progress: profile.learningProgress,
      favoriteLessonIds: profile.favoriteLessonIds,
      personalNotes: profile.personalNotes,
    );
    for (final entry in profile.quizHistory) {
      await _database.saveResult(userId: userId, entry: entry);
    }
    for (final bookmark in profile.bookmarks) {
      await _database.saveBookmark(userId: userId, bookmark: bookmark);
    }

    if (isUsingFirebase) {
      final doc = FirebaseFirestore.instance
          .collection(FirestoreCollections.users)
          .doc(userId);
      await doc.set(
        <String, dynamic>{
          'downloadedLessonIds': downloadedLessonIds,
          'updatedAt': stamp,
        },
        SetOptions(merge: true),
      );
    }

    await saveSyncMeta(pendingChanges: 0, lastSyncedAt: stamp);
    return stamp;
  }

  /// Pulls remote bookmarks, favourite lessons, and personal notes from
  /// Firestore when signing in across devices.
  Future<Map<String, dynamic>?> pullFromFirebase(String userId) async {
    if (!isUsingFirebase) return null;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      return snapshot.data();
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _connectivitySub?.cancel();
  }
}
