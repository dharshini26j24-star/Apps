/// Authenticated or guest user model shared across LICENSIA.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.emailVerified,
    required this.isGuest,
    required this.provider,
  });

  final String uid;
  final String email;
  final String displayName;
  final bool emailVerified;
  final bool isGuest;
  final String provider;

  AuthUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    bool? emailVerified,
    bool? isGuest,
    String? provider,
  }) {
    return AuthUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      emailVerified: emailVerified ?? this.emailVerified,
      isGuest: isGuest ?? this.isGuest,
      provider: provider ?? this.provider,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'emailVerified': emailVerified,
        'isGuest': isGuest,
        'provider': provider,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      uid: (json['uid'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      displayName: (json['displayName'] as String?) ?? 'LICENSIA User',
      emailVerified: (json['emailVerified'] as bool?) ?? false,
      isGuest: (json['isGuest'] as bool?) ?? false,
      provider: (json['provider'] as String?) ?? 'local-fallback',
    );
  }
}
