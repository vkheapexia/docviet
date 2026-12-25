import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:flutter/foundation.dart';

/// Authenticated user profile returned by DocViet's Identity endpoints.
@immutable
final class AuthUserEntity {
  const AuthUserEntity({
    required this.id,
    required this.email,
    required this.displayName,
    required this.roles,
    required this.primaryRole,
    required this.ageConfirmed,
    this.avatarUrl,
  });

  final String id;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final List<String> roles;
  final AuthRole primaryRole;
  final bool ageConfirmed;

  /// Resolves the highest-privilege [AuthRole] from backend role claim names.
  static AuthRole resolvePrimaryRole(Iterable<String> rawRoles) {
    var highest = AuthRole.reader;
    for (final raw in rawRoles) {
      switch (raw.trim().toLowerCase()) {
        case 'admin':
          return AuthRole.admin;
        case 'creator':
          if (highest != AuthRole.admin) {
            highest = AuthRole.creator;
          }
        case 'vipreader':
        case 'vip_reader':
          if (highest == AuthRole.reader) {
            highest = AuthRole.vipReader;
          }
        case 'reader':
          break;
      }
    }
    return highest;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AuthUserEntity &&
            other.id == id &&
            other.email == email &&
            other.displayName == displayName &&
            other.avatarUrl == avatarUrl &&
            other.primaryRole == primaryRole &&
            other.ageConfirmed == ageConfirmed &&
            listEquals(other.roles, roles));
  }

  @override
  int get hashCode => Object.hash(
    id,
    email,
    displayName,
    avatarUrl,
    primaryRole,
    ageConfirmed,
    Object.hashAll(roles),
  );
}

/// Authenticated session payload produced by `/api/v1/auth/refresh`.
@immutable
final class AuthSessionEntity {
  const AuthSessionEntity({
    required this.accessToken,
    required this.expiresAtUtc,
    required this.user,
  });

  final String accessToken;
  final DateTime expiresAtUtc;
  final AuthUserEntity user;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AuthSessionEntity &&
            other.accessToken == accessToken &&
            other.expiresAtUtc == expiresAtUtc &&
            other.user == user);
  }

  @override
  int get hashCode => Object.hash(accessToken, expiresAtUtc, user);
}
