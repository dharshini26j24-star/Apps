import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first key-value & JSON storage backed by SharedPreferences.
/// Works consistently across Android APK and Web Portal (localStorage).
class LocalStorageService {
  static const String _themeModeKey = 'licensia_theme_mode';
  static const String _workspaceKey = 'licensia_workspace_profile';
  static const String _userEmailKey = 'licensia_user_email';
  static const String _accessibilityKey = 'licensia_accessibility_prefs';
  static const String _notificationPrefsKey = 'licensia_notification_prefs';
  static const String _readNotificationsKey = 'licensia_read_notifications';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<String?> getThemeModeName() async {
    try {
      final prefs = await _ensurePrefs();
      return prefs.getString(_themeModeKey);
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveThemeModeName(String modeName) async {
    try {
      final prefs = await _ensurePrefs();
      return await prefs.setString(_themeModeKey, modeName);
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> readJson(String key) async {
    try {
      final prefs = await _ensurePrefs();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return <String, dynamic>{};
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<bool> writeJson(String key, Map<String, dynamic> value) async {
    try {
      final prefs = await _ensurePrefs();
      return await prefs.setString(key, jsonEncode(value));
    } catch (_) {
      return false;
    }
  }

  Future<String> getWorkspaceName() async {
    final data = await readJson(_workspaceKey);
    final name = data['name'];
    return name is String && name.trim().isNotEmpty ? name : 'Default Organization';
  }

  Future<bool> saveWorkspaceName(String name) async {
    return writeJson(_workspaceKey, <String, dynamic>{'name': name.trim()});
  }

  Future<String?> getUserEmail() async {
    try {
      final prefs = await _ensurePrefs();
      final email = prefs.getString(_userEmailKey);
      return email != null && email.trim().isNotEmpty ? email.trim() : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveUserEmail(String? email) async {
    try {
      final prefs = await _ensurePrefs();
      if (email == null || email.trim().isEmpty) {
        return await prefs.remove(_userEmailKey);
      }
      return await prefs.setString(_userEmailKey, email.trim());
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getAccessibilityPrefs() async {
    return readJson(_accessibilityKey);
  }

  Future<bool> saveAccessibilityPrefs({
    required double fontScale,
    required bool highContrast,
    required double speechRate,
  }) async {
    return writeJson(_accessibilityKey, <String, dynamic>{
      'fontScale': fontScale,
      'highContrast': highContrast,
      'speechRate': speechRate,
    });
  }

  Future<Map<String, dynamic>> getNotificationPrefs() async {
    return readJson(_notificationPrefsKey);
  }

  Future<bool> saveNotificationPrefs(Map<String, dynamic> prefs) async {
    return writeJson(_notificationPrefsKey, prefs);
  }

  Future<List<String>> getReadNotificationIds() async {
    final data = await readJson(_readNotificationsKey);
    final raw = data['ids'];
    return raw is List ? raw.whereType<String>().toList() : <String>[];
  }

  Future<bool> saveReadNotificationIds(List<String> ids) async {
    return writeJson(_readNotificationsKey, <String, dynamic>{'ids': ids});
  }
}
