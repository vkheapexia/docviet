import 'package:docviet_frontend/core/error/result.dart';
import 'package:docviet_frontend/features/auth/domain/entities/auth_session_entity.dart';

/// Domain contract for Google OAuth login, HttpOnly cookie refresh rotation,
/// and session logout.
abstract interface class AuthRepository {
  /// Builds the backend URL starting the Google OAuth PKCE flow.
  Uri buildGoogleLoginUri({String? returnTo});

  /// Exchanges the browser's `HttpOnly` refresh cookie (rotating it) for a new
  /// short-lived JWT access token and user profile.
  Future<AppResult<AuthSessionEntity>> refreshSession();

  /// Revokes the active refresh token family on the server and clears the
  /// `HttpOnly` cookie.
  Future<AppResult<void>> logout();

  /// Fetches the authenticated user's profile via `GET /api/v1/auth/me`.
  Future<AppResult<AuthUserEntity>> getCurrentUser();
}
