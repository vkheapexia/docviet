import 'package:docviet_frontend/core/error/result.dart';
import 'package:docviet_frontend/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:docviet_frontend/features/auth/domain/entities/auth_session_entity.dart';
import 'package:docviet_frontend/features/auth/domain/repositories/auth_repository.dart';

/// Concrete implementation of [AuthRepository] backed by [AuthRemoteDataSource].
final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required AuthRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Uri buildGoogleLoginUri({String? returnTo}) =>
      _remoteDataSource.buildGoogleStartUri(returnTo: returnTo);

  @override
  Future<AppResult<AuthSessionEntity>> refreshSession() {
    return guardApiCall<AuthSessionEntity>(() async {
      final dto = await _remoteDataSource.refreshSession();
      return dto.toEntity();
    });
  }

  @override
  Future<AppResult<void>> logout() {
    return guardApiCall<void>(_remoteDataSource.logout);
  }

  @override
  Future<AppResult<AuthUserEntity>> getCurrentUser() {
    return guardApiCall<AuthUserEntity>(() async {
      final dto = await _remoteDataSource.getCurrentUser();
      return dto.toEntity();
    });
  }
}
