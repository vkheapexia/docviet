import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:flutter/foundation.dart';

/// In-memory session model for the active user.
///
/// Access tokens (introduced in DV-013) are kept strictly in memory;
/// refresh tokens live in HttpOnly cookies on Web or secure storage on Mobile.
@immutable
final class UserSession {
  const UserSession({required this.role, this.userId, this.displayName});

  const UserSession.guest()
    : role = AuthRole.guest,
      userId = null,
      displayName = null;

  final AuthRole role;
  final String? userId;
  final String? displayName;

  bool get isAuthenticated => role.isAuthenticated;

  UserSession copyWith({AuthRole? role, String? userId, String? displayName}) {
    return UserSession(
      role: role ?? this.role,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is UserSession &&
            other.role == role &&
            other.userId == userId &&
            other.displayName == displayName);
  }

  @override
  int get hashCode => Object.hash(role, userId, displayName);
}
