/// Role-based access levels across LICENSIA.
enum UserRole { learner, moderator, admin }

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.learner:
        return 'Learner';
      case UserRole.moderator:
        return 'Content Moderator';
      case UserRole.admin:
        return 'Administrator';
    }
  }

  static UserRole fromName(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'admin':
      case 'administrator':
        return UserRole.admin;
      case 'moderator':
        return UserRole.moderator;
      default:
        return UserRole.learner;
    }
  }
}

/// Authenticated or guest user model shared across LICENSIA.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.emailVerified,
    required this.isGuest,
    required this.provider,
    this.role = UserRole.learner,
  });

  final String uid;
  final String email;
  final String displayName;
  final bool emailVerified;
  final bool isGuest;
  final String provider;
  final UserRole role;

  bool get isAdmin => !isGuest && role == UserRole.admin;
  bool get canManageContent =>
      !isGuest && (role == UserRole.admin || role == UserRole.moderator);

  AuthUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    bool? emailVerified,
    bool? isGuest,
    String? provider,
    UserRole? role,
  }) {
    return AuthUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      emailVerified: emailVerified ?? this.emailVerified,
      isGuest: isGuest ?? this.isGuest,
      provider: provider ?? this.provider,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'emailVerified': emailVerified,
        'isGuest': isGuest,
        'provider': provider,
        'role': role.name,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      uid: (json['uid'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      displayName: (json['displayName'] as String?) ?? 'LICENSIA User',
      emailVerified: (json['emailVerified'] as bool?) ?? false,
      isGuest: (json['isGuest'] as bool?) ?? false,
      provider: (json['provider'] as String?) ?? 'local-fallback',
      role: UserRoleX.fromName(json['role'] as String?),
    );
  }
}
