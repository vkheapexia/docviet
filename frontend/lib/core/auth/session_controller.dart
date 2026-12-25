import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/user_session.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_controller.g.dart';

/// Manages the active user session strictly in memory.
@Riverpod(keepAlive: true)
class SessionController extends _$SessionController {
  @override
  UserSession build() => const UserSession.guest();

  void signIn({
    required String userId,
    required String displayName,
    required AuthRole role,
    String? email,
    String? avatarUrl,
    bool ageConfirmed = false,
  }) {
    if (role == AuthRole.guest) {
      state = const UserSession.guest();
      return;
    }

    state = UserSession(
      role: role,
      userId: userId,
      displayName: displayName,
      email: email,
      avatarUrl: avatarUrl,
      ageConfirmed: ageConfirmed,
    );
  }

  void signOut() {
    state = const UserSession.guest();
  }
}
