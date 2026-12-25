import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/config/app_env.dart';
import 'package:docviet_frontend/core/config/feature_flags.dart';
import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/network/api_headers.dart';
import 'package:docviet_frontend/core/network/auth_token_delegate.dart';
import 'package:docviet_frontend/core/network/dio_client.dart';
import 'package:docviet_frontend/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:docviet_frontend/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:docviet_frontend/features/auth/domain/entities/auth_session_entity.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this._handler);

  final _AdapterHandler _handler;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int statusCode, Object? body) {
  return ResponseBody.fromString(
    body == null ? '' : jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[
        if (statusCode >= 400)
          ApiHeaders.problemJsonMediaType
        else
          ApiHeaders.jsonMediaType,
      ],
    },
  );
}

void main() {
  const env = AppEnv(
    apiBaseUrl: 'http://localhost:5000',
    googleOAuthClientId: 'google-client-id',
    facebookAppId: '',
    features: FeatureFlags(),
  );

  group('AuthRepositoryImpl', () {
    test('builds Google OAuth start URI with optional returnTo query', () {
      final adapter = _RecordingAdapter((_) async => _json(204, null));
      final dio = DioClientFactory.create(
        env: env,
        readLanguageCode: () => 'en',
        tokenDelegate: const NoopAuthTokenDelegate(),
        adapterOverride: adapter,
      );
      addTearDown(dio.close);

      final repo = AuthRepositoryImpl(
        remoteDataSource: AuthRemoteDataSource(
          env: env,
          authDio: dio,
          readApiDio: () => dio,
        ),
      );

      expect(
        repo.buildGoogleLoginUri().toString(),
        equals('http://localhost:5000/api/v1/auth/google/start'),
      );
      expect(
        repo.buildGoogleLoginUri(returnTo: '/profile').toString(),
        equals(
          'http://localhost:5000/api/v1/auth/google/start?returnTo=%2Fprofile',
        ),
      );
    });

    test(
      'refreshSession sends CSRF header, skipAuth, disableRetry and maps session',
      () async {
        final adapter = _RecordingAdapter((_) async {
          return _json(200, <String, Object?>{
            'accessToken': 'jwt-access-123',
            'expiresAtUtc': '2026-12-26T12:15:00Z',
            'user': <String, Object?>{
              'id': '019b58c0-0000-7000-8000-000000000001',
              'email': 'creator@docviet.dev',
              'displayName': 'Solo Creator',
              'avatarUrl': 'https://lh3.googleusercontent.com/a/avatar.png',
              'roles': <String>['Reader', 'Creator'],
              'ageConfirmed': true,
            },
          });
        });

        final dio = DioClientFactory.create(
          env: env,
          readLanguageCode: () => 'en',
          tokenDelegate: const NoopAuthTokenDelegate(),
          adapterOverride: adapter,
        );
        addTearDown(dio.close);

        final repo = AuthRepositoryImpl(
          remoteDataSource: AuthRemoteDataSource(
            env: env,
            authDio: dio,
            readApiDio: () => dio,
          ),
        );

        final result = await repo.refreshSession();

        expect(result.isSuccess, isTrue);
        final session = result.valueOrNull!;
        expect(session.accessToken, equals('jwt-access-123'));
        expect(session.user.displayName, equals('Solo Creator'));
        expect(session.user.primaryRole, equals(AuthRole.creator));
        expect(session.user.ageConfirmed, isTrue);

        final recorded = adapter.requests.single;
        expect(recorded.method, equals('POST'));
        expect(recorded.path, equals('/auth/refresh'));
        expect(recorded.headers[ApiHeaders.csrf], equals(ApiHeaders.csrfValue));
        expect(recorded.extra[ApiRequestExtras.skipAuth], isTrue);
        expect(recorded.extra[ApiRequestExtras.disableRetry], isTrue);
      },
    );

    test(
      'refreshSession maps AUTH_TOKEN_REUSED 401 to UnauthorizedFailure',
      () async {
        final adapter = _RecordingAdapter((_) async {
          return _json(401, <String, Object?>{
            'status': 401,
            'code': ErrorCodes.authTokenReused,
            'traceId': 'trace-reuse-99',
          });
        });

        final dio = DioClientFactory.create(
          env: env,
          readLanguageCode: () => 'en',
          tokenDelegate: const NoopAuthTokenDelegate(),
          adapterOverride: adapter,
        );
        addTearDown(dio.close);

        final repo = AuthRepositoryImpl(
          remoteDataSource: AuthRemoteDataSource(
            env: env,
            authDio: dio,
            readApiDio: () => dio,
          ),
        );

        final result = await repo.refreshSession();

        expect(result.isFailure, isTrue);
        expect(
          result.failureOrNull,
          equals(
            const Failure.unauthorized(
              code: ErrorCodes.authTokenReused,
              traceId: 'trace-reuse-99',
            ),
          ),
        );
      },
    );

    test('logout posts with CSRF header and succeeds on 204', () async {
      final adapter = _RecordingAdapter((_) async => _json(204, null));
      final dio = DioClientFactory.create(
        env: env,
        readLanguageCode: () => 'en',
        tokenDelegate: const NoopAuthTokenDelegate(),
        adapterOverride: adapter,
      );
      addTearDown(dio.close);

      final repo = AuthRepositoryImpl(
        remoteDataSource: AuthRemoteDataSource(
          env: env,
          authDio: dio,
          readApiDio: () => dio,
        ),
      );

      final result = await repo.logout();
      expect(result.isSuccess, isTrue);

      final recorded = adapter.requests.single;
      expect(recorded.method, equals('POST'));
      expect(recorded.path, equals('/auth/logout'));
      expect(recorded.headers[ApiHeaders.csrf], equals(ApiHeaders.csrfValue));
    });

    test('AuthUserEntity.resolvePrimaryRole selects highest privilege', () {
      expect(
        AuthUserEntity.resolvePrimaryRole(<String>['Reader']),
        equals(AuthRole.reader),
      );
      expect(
        AuthUserEntity.resolvePrimaryRole(<String>['Reader', 'VipReader']),
        equals(AuthRole.vipReader),
      );
      expect(
        AuthUserEntity.resolvePrimaryRole(<String>['Reader', 'Creator']),
        equals(AuthRole.creator),
      );
      expect(
        AuthUserEntity.resolvePrimaryRole(<String>[
          'Reader',
          'Creator',
          'Admin',
        ]),
        equals(AuthRole.admin),
      );
    });
  });
}
