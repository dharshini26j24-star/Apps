import '../../../core/services/local_storage_service.dart';
import 'user_profile.dart';

/// Persists and loads [UserProfile] offline-first via [LocalStorageService].
class ProfileRepository {
  ProfileRepository({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  static const String _profileKey = 'licensia_user_profile';
  final LocalStorageService _storage;

  Future<UserProfile> loadProfile({
    String? fallbackName,
    String? fallbackEmail,
  }) async {
    final data = await _storage.readJson(_profileKey);
    if (data.isEmpty) {
      final starter = UserProfile.starter(
        name: fallbackName ?? 'LICENSIA Member',
        email: fallbackEmail ?? 'member@licensia.org',
      );
      await saveProfile(starter);
      return starter;
    }
    return UserProfile.fromJson(data);
  }

  Future<bool> saveProfile(UserProfile profile) async {
    return _storage.writeJson(_profileKey, profile.toJson());
  }
}
