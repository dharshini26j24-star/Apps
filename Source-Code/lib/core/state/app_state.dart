import 'package:material_ui/material_ui.dart';

import '../services/local_storage_service.dart';

/// Root application state for LICENSIA.
/// Manages theme preference, workspace context, and initialization lifecycle.
class AppState extends ChangeNotifier {
  AppState({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  final LocalStorageService _storage;

  ThemeMode _themeMode = ThemeMode.system;
  String _workspaceName = 'Default Organization';
  String? _userEmail;
  bool _initialized = false;

  ThemeMode get themeMode => _themeMode;
  String get workspaceName => _workspaceName;
  String? get userEmail => _userEmail;
  bool get isSignedIn => _userEmail != null && _userEmail!.isNotEmpty;
  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;
    final savedTheme = await _storage.getThemeModeName();
    _themeMode = _parseThemeMode(savedTheme);
    _workspaceName = await _storage.getWorkspaceName();
    _userEmail = await _storage.getUserEmail();
    _initialized = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeModeName(mode.name);
  }

  Future<void> setWorkspaceName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed == _workspaceName) return;
    _workspaceName = trimmed;
    notifyListeners();
    await _storage.saveWorkspaceName(trimmed);
  }

  Future<void> signIn(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;
    _userEmail = trimmed;
    notifyListeners();
    await _storage.saveUserEmail(trimmed);
  }

  Future<void> signOut() async {
    _userEmail = null;
    notifyListeners();
    await _storage.saveUserEmail(null);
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
