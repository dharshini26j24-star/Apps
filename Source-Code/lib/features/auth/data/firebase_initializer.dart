import 'package:firebase_core/firebase_core.dart';

/// Initializes Firebase safely across Android APK and Web Portal.
/// If native/web Firebase config files are not yet attached, records a
/// diagnostic message and returns false so the app falls back cleanly to
/// offline-first storage and authentication without crashing.
abstract final class FirebaseInitializer {
  static bool _isReady = false;
  static String? _lastError;

  static bool get isReady => _isReady;
  static String? get lastError => _lastError;

  static Future<bool> initialize() async {
    if (_isReady) return true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _isReady = Firebase.apps.isNotEmpty;
      _lastError = null;
      return _isReady;
    } catch (error) {
      _isReady = false;
      _lastError = error.toString();
      return false;
    }
  }
}
