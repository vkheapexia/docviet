import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/config/app_env.dart';
import 'package:docviet_frontend/core/network/api_headers.dart';
import 'package:docviet_frontend/core/network/dio_client.dart';
import 'package:docviet_frontend/features/auth/data/models/auth_session_dto.dart';

/// Remote datasource communicating with `DocViet.Api`'s `/api/v1/auth/*` endpoints.
///
/// Uses a dedicated `authDio` instance (without `AuthInterceptor`) for cookie
/// mutation endpoints (`/auth/refresh`, `/auth/logout`) to avoid circular DI
/// dependencies and prevent accidental 401 refresh recursion.
final class AuthRemoteDataSource {
  const AuthRemoteDataSource({
    required AppEnv env,
    required Dio authDio,
    required Dio Function() readApiDio,
  }) : _env = env,
       _authDio = authDio,
       _readApiDio = readApiDio;

  final AppEnv _env;
  final Dio _authDio;
  final Dio Function() _readApiDio;

  static const Map<String, Object> _cookieMutationHeaders = <String, Object>{
    ApiHeaders.csrf: ApiHeaders.csrfValue,
  };

  static const Map<String, Object> _cookieMutationExtras = <String, Object>{
    ApiRequestExtras.skipAuth: true,
    ApiRequestExtras.disableRetry: true,
  };

  Uri buildGoogleStartUri({String? returnTo}) {
    final baseV1 = DioClientFactory.buildApiV1BaseUrl(_env);
    final baseUri = Uri.parse('$baseV1/auth/google/start');
    if (returnTo == null || returnTo.trim().isEmpty) {
      return baseUri;
    }
    return baseUri.replace(
      queryParameters: <String, String>{'returnTo': returnTo.trim()},
    );
  }

  Future<AuthSessionDto> refreshSession() async {
    final response = await _authDio.post<Map<String, Object?>>(
      '/auth/refresh',
      options: Options(
        headers: _cookieMutationHeaders,
        extra: _cookieMutationExtras,
      ),
    );

    final data = response.data;
    if (data == null) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 500,
        requestOptions: response.requestOptions,
        response: response,
      );
    }

    return AuthSessionDto.fromJson(data);
  }

  Future<void> logout() async {
    await _authDio.post<void>(
      '/auth/logout',
      options: Options(
        headers: _cookieMutationHeaders,
        extra: _cookieMutationExtras,
      ),
    );
  }

  Future<AuthUserDto> getCurrentUser() async {
    final response = await _readApiDio().get<Map<String, Object?>>('/auth/me');
    final data = response.data;
    if (data == null) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 500,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    return AuthUserDto.fromJson(data);
  }
}
