import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/user_session.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_controller.g.dart';

/// Manages the active user session strictly in memory.
///
/// Full Google/Facebook OAuth token exchange & HttpOnly refresh cookie
/// lifecycle are integrated in DV-012 / DV-013.
@Riverpod(keepAlive: true)
class SessionController extends _$SessionController {
  @override
  UserSession build() => const UserSession.guest();

  void signIn({
    required String userId,
    required String displayName,
    required AuthRole role,
  }) {
    if (role == AuthRole.guest) {
      state = const UserSession.guest();
      return;
    }

    state = UserSession(role: role, userId: userId, displayName: displayName);
  }

  void signOut() {
    state = const UserSession.guest();
  }
}
