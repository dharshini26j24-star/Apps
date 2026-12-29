import 'package:firebase_core/firebase_core.dart';

/// Initializes Firebase safely across Android APK and Web Portal.
/// If native/web Firebase config files are not yet attached, returns false
/// so the app falls back cleanly to offline demo authentication.
abstract final class FirebaseInitializer {
  static bool _isReady = false;

  static bool get isReady => _isReady;

  static Future<bool> initialize() async {
    if (_isReady) return true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _isReady = Firebase.apps.isNotEmpty;
      return _isReady;
    } catch (_) {
      _isReady = false;
      return false;
    }
  }
}
