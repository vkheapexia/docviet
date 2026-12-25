import 'package:docviet_frontend/features/auth/domain/entities/auth_session_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_session_dto.freezed.dart';
part 'auth_session_dto.g.dart';

@freezed
abstract class AuthUserDto with _$AuthUserDto {
  const factory AuthUserDto({
    required String id,
    required String email,
    required String displayName,
    required List<String> roles,
    required bool ageConfirmed,
    String? avatarUrl,
  }) = _AuthUserDto;

  const AuthUserDto._();

  factory AuthUserDto.fromJson(Map<String, Object?> json) =>
      _$AuthUserDtoFromJson(json);

  AuthUserEntity toEntity() {
    return AuthUserEntity(
      id: id,
      email: email,
      displayName: displayName,
      avatarUrl: avatarUrl,
      roles: List<String>.unmodifiable(roles),
      primaryRole: AuthUserEntity.resolvePrimaryRole(roles),
      ageConfirmed: ageConfirmed,
    );
  }
}

@freezed
abstract class AuthSessionDto with _$AuthSessionDto {
  const factory AuthSessionDto({
    required String accessToken,
    required DateTime expiresAtUtc,
    required AuthUserDto user,
  }) = _AuthSessionDto;

  const AuthSessionDto._();

  factory AuthSessionDto.fromJson(Map<String, Object?> json) =>
      _$AuthSessionDtoFromJson(json);

  AuthSessionEntity toEntity() {
    return AuthSessionEntity(
      accessToken: accessToken,
      expiresAtUtc: expiresAtUtc.toUtc(),
      user: user.toEntity(),
    );
  }
}
