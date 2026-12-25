import 'dart:async';

import 'package:docviet_frontend/app/router/route_guards.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/error/result.dart';
import 'package:docviet_frontend/features/auth/domain/entities/auth_session_entity.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

@immutable
final class AuthUiState {
  const AuthUiState({this.isLoading = false, this.failure});

  final bool isLoading;
  final Failure? failure;

  AuthUiState copyWith({
    bool? isLoading,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return AuthUiState(
      isLoading: isLoading ?? this.isLoading,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AuthUiState &&
            other.isLoading == isLoading &&
            other.failure == failure);
  }

  @override
  int get hashCode => Object.hash(isLoading, failure);
}

/// Coordinates Google OAuth sign-in redirects, `HttpOnly` cookie session
/// hydration (F5 reload / `/auth/callback`), and server-side logout.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  Future<AppResult<AuthSessionEntity>>? _inFlightRefresh;

  @override
  AuthUiState build() => const AuthUiState();

  /// Maps an OAuth redirect query error code (e.g. `?error=AUTH_USER_BANNED`)
  /// into a standardized [Failure] displayed on the login page.
  static Failure failureFromRedirectCode(String rawCode) {
    final normalized = rawCode.trim().toUpperCase();
    return switch (normalized) {
      ErrorCodes.authUserBanned ||
      ErrorCodes.authEmailNotVerified ||
      ErrorCodes.authCsrfValidationFailed => Failure.forbidden(
        code: normalized,
      ),
      ErrorCodes.authOAuthStateInvalid => Failure.validation(code: normalized),
      ErrorCodes.authRequired ||
      ErrorCodes.authTokenExpired ||
      ErrorCodes.authTokenReused ||
      ErrorCodes.authOAuthFailed => Failure.unauthorized(code: normalized),
      _ => const Failure.unauthorized(code: ErrorCodes.authOAuthFailed),
    };
  }

  /// Launches the top-level browser redirect to `/api/v1/auth/google/start`.
  Future<void> signInWithGoogle({String? fromPath}) async {
    if (state.isLoading) {
      return;
    }

    state = state.copyWith(isLoading: true, clearFailure: true);

    final safeReturnTo = RouteGuards.sanitizeInternalRedirect(fromPath);
    final authUri = ref
        .read(authRepositoryProvider)
        .buildGoogleLoginUri(returnTo: safeReturnTo);

    try {
      await ref.read(oauthRedirectLauncherProvider).launch(authUri);
    } on Object {
      state = const AuthUiState(
        failure: Failure.unauthorized(code: ErrorCodes.authOAuthFailed),
      );
    }
  }

  /// Hydrates the in-memory session on app startup / F5 reload using the
  /// browser's `HttpOnly` refresh cookie. Expected unauthenticated responses
  /// keep the user quietly in `Guest` mode without surfacing an error banner.
  Future<AppResult<AuthSessionEntity>> hydrateSession() async {
    final result = await _refreshSessionSingleFlight();
    switch (result) {
      case AppSuccess<AuthSessionEntity>(:final value):
        _applySession(value);
      case AppFailure<AuthSessionEntity>():
        await _clearLocalSession();
    }
    return result;
  }

  /// Completes the `/auth/callback` landing page flow after Google redirects
  /// back to DocViet (no tokens ever appear in the URL).
  Future<AppResult<AuthSessionEntity>> completeOAuthCallback() async {
    state = state.copyWith(isLoading: true, clearFailure: true);

    final result = await _refreshSessionSingleFlight();
    switch (result) {
      case AppSuccess<AuthSessionEntity>(:final value):
        _applySession(value);
        state = const AuthUiState();
      case AppFailure<AuthSessionEntity>(:final failure):
        await _clearLocalSession();
        state = AuthUiState(failure: failure);
    }
    return result;
  }

  /// Revokes the active refresh token family on the server and clears all
  /// in-memory credentials regardless of network outcome.
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      await _clearLocalSession();
      state = const AuthUiState();
    }
  }

  void clearError() {
    if (state.failure != null) {
      state = state.copyWith(clearFailure: true);
    }
  }

  Future<AppResult<AuthSessionEntity>> _refreshSessionSingleFlight() {
    final existing = _inFlightRefresh;
    if (existing != null) {
      return existing;
    }

    final future = ref.read(authRepositoryProvider).refreshSession();
    _inFlightRefresh = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_inFlightRefresh, future)) {
          _inFlightRefresh = null;
        }
      }),
    );
    return future;
  }

  void _applySession(AuthSessionEntity session) {
    ref.read(inMemoryAccessTokenStoreProvider).write(session.accessToken);
    ref
        .read(sessionControllerProvider.notifier)
        .signIn(
          userId: session.user.id,
          displayName: session.user.displayName,
          role: session.user.primaryRole,
          email: session.user.email,
          avatarUrl: session.user.avatarUrl,
          ageConfirmed: session.user.ageConfirmed,
        );
  }

  Future<void> _clearLocalSession() async {
    ref.read(inMemoryAccessTokenStoreProvider).clear();
    await ref.read(refreshTokenStorageProvider).clear();
    ref.read(sessionControllerProvider.notifier).signOut();
  }
}
