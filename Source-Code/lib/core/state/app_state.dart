import 'package:material_ui/material_ui.dart';

import '../../features/auth/data/auth_service.dart';
import '../../features/auth/data/auth_user.dart';
import '../services/local_storage_service.dart';

/// Root application state for LICENSIA.
/// Manages theme preference, workspace context, and Firebase/offline auth session.
class AppState extends ChangeNotifier {
  AppState({
    LocalStorageService? storage,
    AuthService? authService,
  })  : _storage = storage ?? LocalStorageService(),
        _authService = authService ?? AuthService(storage: storage);

  final LocalStorageService _storage;
  final AuthService _authService;

  ThemeMode _themeMode = ThemeMode.system;
  String _workspaceName = 'Default Organization';
  AuthUser? _currentUser;
  bool _initialized = false;

  ThemeMode get themeMode => _themeMode;
  String get workspaceName => _workspaceName;
  AuthUser? get currentUser => _currentUser;
  String? get userEmail => _currentUser?.email;
  bool get isSignedIn => _currentUser != null && !_currentUser!.isGuest;
  bool get isGuest => _currentUser?.isGuest ?? false;
  bool get isEmailVerified => _currentUser?.emailVerified ?? false;
  bool get isUsingFirebase => _authService.isUsingFirebase;
  String get authProviderLabel =>
      isUsingFirebase ? 'Firebase Auth' : 'Firebase Ready (Offline Mode)';
  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;
    final savedTheme = await _storage.getThemeModeName();
    _themeMode = _parseThemeMode(savedTheme);
    _workspaceName = await _storage.getWorkspaceName();
    _currentUser = await _authService.loadCurrentUser();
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
    notifyListeners();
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
    notifyListeners();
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

  Future<void> signOut() async {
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
