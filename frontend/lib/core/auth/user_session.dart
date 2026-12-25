import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:flutter/foundation.dart';

/// In-memory session model for the active user.
///
/// Access tokens are held separately in `InMemoryAccessTokenStore` (RAM only);
/// refresh tokens live in `HttpOnly` cookies on Web or secure storage on Mobile.
@immutable
final class UserSession {
  const UserSession({
    required this.role,
    this.userId,
    this.displayName,
    this.email,
    this.avatarUrl,
    this.ageConfirmed = false,
  });

  const UserSession.guest()
    : role = AuthRole.guest,
      userId = null,
      displayName = null,
      email = null,
      avatarUrl = null,
      ageConfirmed = false;

  final AuthRole role;
  final String? userId;
  final String? displayName;
  final String? email;
  final String? avatarUrl;
  final bool ageConfirmed;

  bool get isAuthenticated => role.isAuthenticated;

  UserSession copyWith({
    AuthRole? role,
    String? userId,
    String? displayName,
    String? email,
    String? avatarUrl,
    bool? ageConfirmed,
  }) {
    return UserSession(
      role: role ?? this.role,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      ageConfirmed: ageConfirmed ?? this.ageConfirmed,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is UserSession &&
            other.role == role &&
            other.userId == userId &&
            other.displayName == displayName &&
            other.email == email &&
            other.avatarUrl == avatarUrl &&
            other.ageConfirmed == ageConfirmed);
  }

  @override
  int get hashCode =>
      Object.hash(role, userId, displayName, email, avatarUrl, ageConfirmed);
}
