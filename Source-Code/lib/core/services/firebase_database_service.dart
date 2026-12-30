import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/auth/data/firebase_initializer.dart';
import '../../features/creative_commons/data/cc_license_guides.dart';
import '../../features/learning/data/learning_modules_data.dart';
import '../../features/profile/data/user_profile.dart';
import '../../features/quizzes/data/quiz_bank.dart';
import 'local_storage_service.dart';

/// Canonical Cloud Firestore collection names for LICENSIA.
abstract final class FirestoreCollections {
  static const String users = 'users';
  static const String lessons = 'lessons';
  static const String licences = 'licences';
  static const String quizzes = 'quizzes';
  static const String results = 'results';
  static const String bookmarks = 'bookmarks';
  static const String learningProgress = 'learning_progress';

  static const List<String> all = <String>[
    users,
    lessons,
    licences,
    quizzes,
    results,
    bookmarks,
    learningProgress,
  ];
}

/// Complete CRUD database service covering all 7 Cloud Firestore collections:
/// `users`, `lessons`, `licences`, `quizzes`, `results`, `bookmarks`, and
/// `learning_progress`. Uses live Cloud Firestore when Firebase is configured,
/// and seamlessly mirrors every operation into structured offline collections
/// via [LocalStorageService] when offline or in tests.
class LicensiaDatabaseService {
  LicensiaDatabaseService({
    LocalStorageService? storage,
    this.useFirebaseOverride,
  }) : _storage = storage ?? LocalStorageService();

  static const String _localPrefix = 'licensia_db_col_';

  final LocalStorageService _storage;
  final bool? useFirebaseOverride;

  bool get isUsingFirebase =>
      useFirebaseOverride ?? FirebaseInitializer.isReady;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<Map<String, dynamic>> _readLocalCollection(String name) async {
    return _storage.readJson('$_localPrefix$name');
  }

  Future<void> _writeLocalCollection(
    String name,
    Map<String, dynamic> docs,
  ) async {
    await _storage.writeJson('$_localPrefix$name', docs);
  }

  Future<void> _putDoc(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    final payload = <String, dynamic>{
      ...data,
      'id': docId,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    if (isUsingFirebase) {
      await _db
          .collection(collection)
          .doc(docId)
          .set(payload, SetOptions(merge: true));
    }
    final local = await _readLocalCollection(collection);
    local[docId] = payload;
    await _writeLocalCollection(collection, local);
  }

  Future<Map<String, dynamic>?> _getDoc(
    String collection,
    String docId,
  ) async {
    if (isUsingFirebase) {
      final snap = await _db.collection(collection).doc(docId).get();
      if (snap.exists && snap.data() != null) {
        return snap.data();
      }
    }
    final local = await _readLocalCollection(collection);
    final record = local[docId];
    return record is Map<String, dynamic> ? record : null;
  }

  Future<List<Map<String, dynamic>>> _listDocs(
    String collection, {
    String? whereField,
    Object? isEqualTo,
  }) async {
    if (isUsingFirebase) {
      Query<Map<String, dynamic>> query = _db.collection(collection);
      if (whereField != null && isEqualTo != null) {
        query = query.where(whereField, isEqualTo: isEqualTo);
      }
      final snap = await query.get();
      return snap.docs.map((d) => <String, dynamic>{'id': d.id, ...d.data()}).toList();
    }
    final local = await _readLocalCollection(collection);
    final items = local.values.whereType<Map<String, dynamic>>().toList();
    if (whereField == null || isEqualTo == null) return items;
    return items.where((doc) => doc[whereField] == isEqualTo).toList();
  }

  Future<void> _deleteDoc(String collection, String docId) async {
    if (isUsingFirebase) {
      await _db.collection(collection).doc(docId).delete();
    }
    final local = await _readLocalCollection(collection);
    local.remove(docId);
    await _writeLocalCollection(collection, local);
  }

  // ---------------------------------------------------------------------------
  // 1. users collection
  // ---------------------------------------------------------------------------
  Future<void> upsertUser(String userId, UserProfile profile) async {
    await _putDoc(FirestoreCollections.users, userId, <String, dynamic>{
      'uid': userId,
      ...profile.toJson(),
    });
  }

  Future<UserProfile?> getUser(String userId) async {
    final data = await _getDoc(FirestoreCollections.users, userId);
    if (data == null) return null;
    return UserProfile.fromJson(data);
  }

  Future<void> deleteUser(String userId) async {
    await _deleteDoc(FirestoreCollections.users, userId);
  }

  // ---------------------------------------------------------------------------
  // 2. lessons collection
  // ---------------------------------------------------------------------------
  Future<void> upsertLesson(LearningLesson lesson) async {
    await _putDoc(FirestoreCollections.lessons, lesson.id, <String, dynamic>{
      'id': lesson.id,
      'moduleId': lesson.moduleId,
      'level': lesson.level.name,
      'title': lesson.title,
      'durationMinutes': lesson.durationMinutes,
      'summary': lesson.summary,
      'keyPoints': lesson.keyPoints,
      'practicalExampleTitle': lesson.practicalExampleTitle,
      'practicalExample': lesson.practicalExample,
    });
  }

  Future<List<Map<String, dynamic>>> getLessons({String? level}) async {
    return _listDocs(
      FirestoreCollections.lessons,
      whereField: level != null ? 'level' : null,
      isEqualTo: level,
    );
  }

  Future<void> deleteLesson(String lessonId) async {
    await _deleteDoc(FirestoreCollections.lessons, lessonId);
  }

  // ---------------------------------------------------------------------------
  // 3. licences collection
  // ---------------------------------------------------------------------------
  Future<void> upsertLicence(CcLicenseGuide guide) async {
    await _putDoc(FirestoreCollections.licences, guide.slug, <String, dynamic>{
      'slug': guide.slug,
      'code': guide.code,
      'fullName': guide.fullName,
      'freedomLevel': guide.freedomLevel,
      'shortSummary': guide.shortSummary,
      'allowsCommercial': guide.allowsCommercial,
      'allowsAdaptations': guide.allowsAdaptations,
      'requiresShareAlike': guide.requiresShareAlike,
      'permissions': guide.permissions,
      'restrictions': guide.restrictions,
    });
  }

  Future<List<Map<String, dynamic>>> getLicences() async {
    return _listDocs(FirestoreCollections.licences);
  }

  Future<void> deleteLicence(String slug) async {
    await _deleteDoc(FirestoreCollections.licences, slug);
  }

  // ---------------------------------------------------------------------------
  // 4. quizzes collection
  // ---------------------------------------------------------------------------
  Future<void> upsertQuiz(QuizPack pack) async {
    await _putDoc(FirestoreCollections.quizzes, pack.id, <String, dynamic>{
      'id': pack.id,
      'title': pack.title,
      'description': pack.description,
      'category': pack.category,
      'difficulty': pack.difficulty,
      'questionCount': pack.questions.length,
    });
  }

  Future<List<Map<String, dynamic>>> getQuizzes() async {
    return _listDocs(FirestoreCollections.quizzes);
  }

  Future<void> deleteQuiz(String quizId) async {
    await _deleteDoc(FirestoreCollections.quizzes, quizId);
  }

  // ---------------------------------------------------------------------------
  // 5. results collection
  // ---------------------------------------------------------------------------
  Future<void> saveResult({
    required String userId,
    required QuizHistoryEntry entry,
  }) async {
    await _putDoc(FirestoreCollections.results, entry.id, <String, dynamic>{
      'userId': userId,
      ...entry.toJson(),
      'percentage': entry.percentage,
      'passed': entry.passed,
    });
  }

  Future<List<QuizHistoryEntry>> getResultsForUser(String userId) async {
    final docs = await _listDocs(
      FirestoreCollections.results,
      whereField: 'userId',
      isEqualTo: userId,
    );
    return docs.map(QuizHistoryEntry.fromJson).toList();
  }

  Future<void> deleteResult(String resultId) async {
    await _deleteDoc(FirestoreCollections.results, resultId);
  }

  // ---------------------------------------------------------------------------
  // 6. bookmarks collection
  // ---------------------------------------------------------------------------
  Future<void> saveBookmark({
    required String userId,
    required BookmarkItem bookmark,
  }) async {
    await _putDoc(
      FirestoreCollections.bookmarks,
      '${userId}_${bookmark.id}',
      <String, dynamic>{
        'userId': userId,
        'bookmarkId': bookmark.id,
        ...bookmark.toJson(),
      },
    );
  }

  Future<List<BookmarkItem>> getBookmarksForUser(String userId) async {
    final docs = await _listDocs(
      FirestoreCollections.bookmarks,
      whereField: 'userId',
      isEqualTo: userId,
    );
    return docs
        .map(
          (doc) => BookmarkItem(
            id: (doc['bookmarkId'] as String?) ?? (doc['id'] as String? ?? ''),
            title: (doc['title'] as String?) ?? '',
            category: (doc['category'] as String?) ?? 'General',
            routePath: (doc['routePath'] as String?) ?? '/licenses',
            savedAt: (doc['savedAt'] as String?) ?? '',
          ),
        )
        .toList();
  }

  Future<void> deleteBookmark({
    required String userId,
    required String bookmarkId,
  }) async {
    await _deleteDoc(FirestoreCollections.bookmarks, '${userId}_$bookmarkId');
  }

  // ---------------------------------------------------------------------------
  // 7. learning_progress collection
  // ---------------------------------------------------------------------------
  Future<void> saveLearningProgress({
    required String userId,
    required LearningProgress progress,
    List<String> favoriteLessonIds = const <String>[],
    List<PersonalNote> personalNotes = const <PersonalNote>[],
  }) async {
    await _putDoc(
      FirestoreCollections.learningProgress,
      userId,
      <String, dynamic>{
        'userId': userId,
        ...progress.toJson(),
        'favoriteLessonIds': favoriteLessonIds,
        'personalNotes': personalNotes.map((n) => n.toJson()).toList(),
      },
    );
  }

  Future<LearningProgress?> getLearningProgress(String userId) async {
    final data = await _getDoc(FirestoreCollections.learningProgress, userId);
    if (data == null) return null;
    return LearningProgress.fromJson(data);
  }

  Future<void> deleteLearningProgress(String userId) async {
    await _deleteDoc(FirestoreCollections.learningProgress, userId);
  }

  // ---------------------------------------------------------------------------
  // Seed curated catalog collections & inspect counts across all 7 collections
  // ---------------------------------------------------------------------------
  Future<Map<String, int>> seedCatalogCollections() async {
    for (final lesson in LearningModulesData.allLessons) {
      await upsertLesson(lesson);
    }
    for (final licence in CcLicenseGuides.all) {
      await upsertLicence(licence);
    }
    for (final quiz in QuizBank.packs) {
      await upsertQuiz(quiz);
    }
    return <String, int>{
      FirestoreCollections.lessons: LearningModulesData.allLessons.length,
      FirestoreCollections.licences: CcLicenseGuides.all.length,
      FirestoreCollections.quizzes: QuizBank.packs.length,
    };
  }

  Future<Map<String, int>> getCollectionCounts({String? userId}) async {
    final counts = <String, int>{};
    for (final col in FirestoreCollections.all) {
      if (userId != null &&
          (col == FirestoreCollections.results ||
              col == FirestoreCollections.bookmarks)) {
        final docs = await _listDocs(col, whereField: 'userId', isEqualTo: userId);
        counts[col] = docs.length;
      } else {
        final docs = await _listDocs(col);
        counts[col] = docs.length;
      }
    }
    return counts;
  }
}
