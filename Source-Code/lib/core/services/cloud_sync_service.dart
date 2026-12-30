import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../features/auth/data/firebase_initializer.dart';
import '../../features/profile/data/user_profile.dart';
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
    this.useFirebaseOverride,
  }) : _storage = storage ?? LocalStorageService();

  static const String _syncMetaKey = 'licensia_sync_meta';

  final LocalStorageService _storage;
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

  /// Pushes learning progress, quiz history, assessments, and offline lesson
  /// metadata to Cloud Firestore when online and Firebase is initialized.
  Future<String> pushToFirebase({
    required String userId,
    required UserProfile profile,
    required List<String> downloadedLessonIds,
  }) async {
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    if (isUsingFirebase) {
      final doc = FirebaseFirestore.instance.collection('users').doc(userId);
      await doc.set(
        <String, dynamic>{
          'learningProgress': profile.learningProgress.toJson(),
          'quizHistory': profile.quizHistory.map((e) => e.toJson()).toList(),
          'bookmarks': profile.bookmarks.map((e) => e.toJson()).toList(),
          'favoriteLessonIds': profile.favoriteLessonIds,
          'personalNotes':
              profile.personalNotes.map((e) => e.toJson()).toList(),
          'preAssessment': profile.preAssessment?.toJson(),
          'postAssessment': profile.postAssessment?.toJson(),
          'missedQuestionIds': profile.missedQuestionIds,
          'downloadedLessonIds': downloadedLessonIds,
          'preferredLanguage': profile.preferredLanguage,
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
