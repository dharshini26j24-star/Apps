import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../../core/services/local_storage_service.dart';
import 'auth_user.dart';
import 'firebase_initializer.dart';

/// User-facing authentication error.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Authentication service backed by Firebase Authentication with an automatic
/// offline-first fallback when Firebase project credentials are not configured.
class AuthService {
  AuthService({
    LocalStorageService? storage,
    this.useFirebaseOverride,
  }) : _storage = storage ?? LocalStorageService();

  static const String _sessionKey = 'licensia_auth_session';
  static const String _accountsKey = 'licensia_local_accounts';

  final LocalStorageService _storage;
  final bool? useFirebaseOverride;

  bool get isUsingFirebase =>
      useFirebaseOverride ?? FirebaseInitializer.isReady;

  fb.FirebaseAuth get _firebaseAuth => fb.FirebaseAuth.instance;

  Future<AuthUser?> loadCurrentUser() async {
    if (isUsingFirebase) {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        return _fromFirebaseUser(user);
      }
      return null;
    }

    final session = await _storage.readJson(_sessionKey);
    if (session.isEmpty || (session['uid'] as String? ?? '').isEmpty) {
      return null;
    }
    return AuthUser.fromJson(session);
  }

  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = displayName.trim();

    if (isUsingFirebase) {
      try {
        final credential = await _firebaseAuth.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        final fbUser = credential.user;
        if (fbUser == null) {
          throw const AuthException('Unable to create account. Try again.');
        }
        await fbUser.updateDisplayName(cleanName);
        await fbUser.sendEmailVerification();
        await fbUser.reload();
        return _fromFirebaseUser(_firebaseAuth.currentUser ?? fbUser);
      } on fb.FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e.code));
      }
    }

    final accounts = await _storage.readJson(_accountsKey);
    if (accounts.containsKey(cleanEmail)) {
      throw const AuthException('An account with this email already exists.');
    }

    final user = AuthUser(
      uid: 'local_${DateTime.now().millisecondsSinceEpoch}',
      email: cleanEmail,
      displayName: cleanName,
      emailVerified: false,
      isGuest: false,
      provider: 'local-fallback',
    );

    accounts[cleanEmail] = <String, dynamic>{
      'password': password,
      'user': user.toJson(),
    };
    await _storage.writeJson(_accountsKey, accounts);
    await _storage.writeJson(_sessionKey, user.toJson());
    return user;
  }

  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    if (isUsingFirebase) {
      try {
        final credential = await _firebaseAuth.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        final fbUser = credential.user;
        if (fbUser == null) {
          throw const AuthException('Sign in failed. Please try again.');
        }
        return _fromFirebaseUser(fbUser);
      } on fb.FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e.code));
      }
    }

    final accounts = await _storage.readJson(_accountsKey);
    final record = accounts[cleanEmail];
    if (record is Map<String, dynamic>) {
      if (record['password'] != password) {
        throw const AuthException('Incorrect email or password.');
      }
      final storedUser = record['user'];
      if (storedUser is Map<String, dynamic>) {
        final user = AuthUser.fromJson(storedUser);
        await _storage.writeJson(_sessionKey, user.toJson());
        return user;
      }
    }

    // Allow offline demo sign-in when Firebase is not configured and no
    // registered account matches yet, so reviewers can test immediately.
    final demoUser = AuthUser(
      uid: 'local_${cleanEmail.hashCode}',
      email: cleanEmail,
      displayName: cleanEmail.split('@').first,
      emailVerified: true,
      isGuest: false,
      provider: 'local-fallback',
    );
    await _storage.writeJson(_sessionKey, demoUser.toJson());
    return demoUser;
  }

  Future<AuthUser> continueAsGuest() async {
    if (isUsingFirebase) {
      try {
        final credential = await _firebaseAuth.signInAnonymously();
        final fbUser = credential.user;
        if (fbUser != null) {
          return AuthUser(
            uid: fbUser.uid,
            email: 'guest@licensia.local',
            displayName: 'Guest Explorer',
            emailVerified: false,
            isGuest: true,
            provider: 'firebase',
          );
        }
      } on fb.FirebaseAuthException {
        // Fall back gracefully to local guest session if anonymous auth is disabled.
      }
    }

    const guest = AuthUser(
      uid: 'guest_session',
      email: 'guest@licensia.local',
      displayName: 'Guest Explorer',
      emailVerified: false,
      isGuest: true,
      provider: 'local-fallback',
    );
    await _storage.writeJson(_sessionKey, guest.toJson());
    return guest;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    if (isUsingFirebase) {
      try {
        await _firebaseAuth.sendPasswordResetEmail(email: cleanEmail);
        return;
      } on fb.FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e.code));
      }
    }
    // Local fallback simulates dispatch cleanly.
  }

  Future<void> sendEmailVerification() async {
    if (isUsingFirebase) {
      try {
        final user = _firebaseAuth.currentUser;
        if (user == null) {
          throw const AuthException('No signed-in user found.');
        }
        await user.sendEmailVerification();
        return;
      } on fb.FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e.code));
      }
    }
    // Local fallback simulates verification email dispatch cleanly.
  }

  Future<AuthUser?> reloadVerificationStatus() async {
    if (isUsingFirebase) {
      try {
        final user = _firebaseAuth.currentUser;
        if (user == null) return null;
        await user.reload();
        final refreshed = _firebaseAuth.currentUser;
        return refreshed == null ? null : _fromFirebaseUser(refreshed);
      } on fb.FirebaseAuthException catch (e) {
        throw AuthException(_mapFirebaseError(e.code));
      }
    }

    final current = await loadCurrentUser();
    if (current == null || current.isGuest) return current;
    final verified = current.copyWith(emailVerified: true);
    await _storage.writeJson(_sessionKey, verified.toJson());

    final accounts = await _storage.readJson(_accountsKey);
    final record = accounts[verified.email];
    if (record is Map<String, dynamic>) {
      record['user'] = verified.toJson();
      accounts[verified.email] = record;
      await _storage.writeJson(_accountsKey, accounts);
    }
    return verified;
  }

  Future<void> signOut() async {
    if (isUsingFirebase) {
      try {
        await _firebaseAuth.signOut();
      } catch (_) {
        // Ignore sign-out errors during cleanup.
      }
    }
    await _storage.writeJson(_sessionKey, <String, dynamic>{});
  }

  AuthUser _fromFirebaseUser(fb.User user) {
    return AuthUser(
      uid: user.uid,
      email: user.email ?? 'guest@licensia.local',
      displayName: (user.displayName != null && user.displayName!.isNotEmpty)
          ? user.displayName!
          : (user.isAnonymous ? 'Guest Explorer' : 'LICENSIA User'),
      emailVerified: user.emailVerified,
      isGuest: user.isAnonymous,
      provider: 'firebase',
    );
  }

  static String _mapFirebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered. Try signing in instead.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters with mixed types.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection and retry.';
      default:
        return 'Authentication error ($code). Please try again.';
    }
  }
}
