import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:licensia/core/services/cloud_functions_service.dart';
import 'package:licensia/core/services/cloud_sync_service.dart';
import 'package:licensia/core/services/firebase_database_service.dart';
import 'package:licensia/core/services/firebase_storage_service.dart';
import 'package:licensia/core/utils/licensia_validators.dart';
import 'package:licensia/features/auth/data/auth_service.dart';
import 'package:licensia/features/auth/data/firebase_initializer.dart';
import 'package:licensia/features/profile/data/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Input Validation & Sanitization', () {
    test('LicensiaValidators enforces email, strong password, bounds, and XSS stripping',
        () {
      expect(LicensiaValidators.validateEmail(''), isNotNull);
      expect(LicensiaValidators.validateEmail('not-an-email'), isNotNull);
      expect(LicensiaValidators.validateEmail('user@licensia.org'), isNull);

      expect(LicensiaValidators.validateStrongPassword('weak'), isNotNull);
      expect(
        LicensiaValidators.validateStrongPassword('nouppercase1!'),
        isNotNull,
      );
      expect(
        LicensiaValidators.validateStrongPassword('NoDigitsHere!'),
        isNotNull,
      );
      expect(
        LicensiaValidators.validateStrongPassword('Licensia@2026'),
        isNull,
      );

      expect(
        LicensiaValidators.validateBoundedText(
          '   ',
          fieldName: 'Title',
          minLength: 2,
        ),
        isNotNull,
      );
      expect(
        LicensiaValidators.validateBoundedText(
          'A' * 250,
          fieldName: 'Title',
          maxLength: 100,
        ),
        isNotNull,
      );
      expect(
        LicensiaValidators.validateBoundedText(
          'CC BY 4.0 Attribution Guide',
          fieldName: 'Title',
          maxLength: 100,
        ),
        isNull,
      );

      final sanitized = LicensiaValidators.sanitizeText(
        '  <script>alert(1)</script>Hello LICENSIA  ',
      );
      expect(sanitized, 'alert(1)Hello LICENSIA');
      expect(sanitized.contains('<script>'), isFalse);
    });

    test('FirebaseStorageService blocks path traversal and invalid filenames',
        () async {
      expect(
        LicensiaValidators.validateStorageFileName('../secret.json'),
        isNotNull,
      );
      expect(
        LicensiaValidators.validateStorageFileName('dir/file.png'),
        isNotNull,
      );
      expect(
        LicensiaValidators.validateStorageFileName('valid_backup-1.json'),
        isNull,
      );

      final storage = FirebaseStorageService(useFirebaseOverride: false);
      await expectLater(
        () => storage.uploadUserExport(
          userId: 'u1',
          fileName: '../escape.json',
          jsonContent: '{}',
        ),
        throwsArgumentError,
      );
      await expectLater(
        () => storage.uploadProfileAvatar(
          userId: 'u1',
          fileName: 'bad/path.png',
          bytes: Uint8List.fromList(<int>[1, 2]),
        ),
        throwsArgumentError,
      );
    });
  });

  group('Firebase Security Rules & Configuration Integrity', () {
    test('firestore.rules secures all 7 collections with RBAC, validation, and default deny',
        () {
      final rulesFile = File('firebase/firestore.rules');
      expect(rulesFile.existsSync(), isTrue);
      final rules = rulesFile.readAsStringSync();

      expect(rules, contains("rules_version = '2';"));
      expect(rules, contains('function isSignedIn()'));
      expect(rules, contains('function isOwner(userId)'));
      expect(rules, contains('function isAdmin()'));
      expect(rules, contains('function isValidScore('));

      for (final collection in FirestoreCollections.all) {
        expect(
          rules,
          contains('match /$collection/'),
          reason: 'Missing security rule block for collection $collection',
        );
      }

      expect(rules, contains('match /{document=**}'));
      expect(rules, contains('allow read, write: if false;'));
    });

    test('storage.rules enforces owner checks, MIME filters, size limits, and default deny',
        () {
      final rulesFile = File('firebase/storage.rules');
      expect(rulesFile.existsSync(), isTrue);
      final rules = rulesFile.readAsStringSync();

      expect(rules, contains('match /avatars/{userId}/{fileName}'));
      expect(rules, contains("contentType.matches('image/.*')"));
      expect(rules, contains('5 * 1024 * 1024'));
      expect(rules, contains('match /lesson_assets/{lessonId}/{fileName}'));
      expect(rules, contains('20 * 1024 * 1024'));
      expect(rules, contains('match /user_exports/{userId}/{fileName}'));
      expect(rules, contains('10 * 1024 * 1024'));
      expect(rules, contains('allow read, write: if false;'));
    });

    test('firebase.json, indexes, and Cloud Functions backend exist and export handlers',
        () {
      expect(File('firebase/firebase.json').existsSync(), isTrue);
      expect(File('firebase/firestore.indexes.json').existsSync(), isTrue);

      final fnFile = File('firebase/functions/index.js');
      expect(fnFile.existsSync(), isTrue);
      final fnSource = fnFile.readAsStringSync();
      expect(fnSource, contains('exports.syncUserProgress'));
      expect(fnSource, contains('exports.computeAssessmentReport'));
      expect(fnSource, contains('exports.dispatchStudyReminder'));
      expect(fnSource, contains('exports.onQuizResultCreated'));
    });
  });

  group('Firebase Offline & Error Resilience', () {
    test('Firebase services degrade gracefully without crashing when Firebase is uninitialized',
        () async {
      final initialized = await FirebaseInitializer.initialize();
      expect(initialized, isFalse);

      final auth = AuthService(useFirebaseOverride: false);
      final guest = await auth.continueAsGuest();
      expect(guest.isGuest, isTrue);
      await auth.signOut();

      final sync = CloudSyncService(useFirebaseOverride: false);
      final stamp = await sync.pushToFirebase(
        userId: 'offline_user',
        profile: UserProfile.starter(),
        downloadedLessonIds: const <String>['les_beg_1'],
      );
      expect(stamp, isNotEmpty);
      expect(await sync.pullFromFirebase('offline_user'), isNull);
      sync.dispose();

      final fns = CloudFunctionsService(useFirebaseOverride: false);
      final rem = await fns.dispatchStudyReminder(
        userId: 'offline_user',
        completedModules: 9,
        totalModules: 9,
      );
      expect(rem['remainingLessons'], 0);
    });
  });
}
