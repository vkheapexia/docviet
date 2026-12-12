import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/config/app_env.dart';
import 'package:docviet_frontend/core/config/feature_flags.dart';
import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/network/api_headers.dart';
import 'package:docviet_frontend/core/network/auth_token_delegate.dart';
import 'package:docviet_frontend/core/network/dio_client.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

final class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final _AdapterHandler _handler;
  final List<RequestOptions> recordedRequests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    recordedRequests.add(options);
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

final class _FakeTokenDelegate implements AuthTokenDelegate {
  _FakeTokenDelegate({this.accessToken, Future<String?> Function()? onRefresh})
    : _onRefresh = onRefresh;

  String? accessToken;
  final Future<String?> Function()? _onRefresh;
  int refreshCalls = 0;
  int sessionExpiredCalls = 0;

  @override
  String? readAccessToken() => accessToken;

  @override
  Future<String?> refreshAccessToken() async {
    refreshCalls += 1;
    final next = await _onRefresh?.call();
    if (next != null) {
      accessToken = next;
    }
    return next;
  }

  @override
  Future<void> onSessionExpired() async {
    sessionExpiredCalls += 1;
    accessToken = null;
  }
}

ResponseBody _jsonResponse(
  int statusCode,
  Object body, {
  Map<String, List<String>>? headers,
}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[
        if (statusCode >= 400)
          ApiHeaders.problemJsonMediaType
        else
          ApiHeaders.jsonMediaType,
      ],
      ...?headers,
    },
  );
}

void main() {
  const testEnv = AppEnv(
    apiBaseUrl: 'https://api.docviet.domain',
    googleOAuthClientId: '',
    facebookAppId: '',
    features: FeatureFlags(),
  );

  group('DioClientFactory & RequestContextInterceptor', () {
    test('normalizes /api/v1 baseUrl without duplicating segments', () {
      expect(
        DioClientFactory.buildApiV1BaseUrl(testEnv),
        equals('https://api.docviet.domain/api/v1'),
      );
      expect(
        DioClientFactory.buildApiV1BaseUrl(
          const AppEnv(
            apiBaseUrl: 'https://api.docviet.domain/api/v1/',
            googleOAuthClientId: '',
            facebookAppId: '',
            features: FeatureFlags(),
          ),
        ),
        equals('https://api.docviet.domain/api/v1'),
      );
    });

    test(
      'attaches dynamic Accept-Language and valid X-Request-Id headers',
      () async {
        var currentLang = 'en';
        final adapter = _FakeHttpClientAdapter(
          (_) async => _jsonResponse(200, <String, Object>{'ok': true}),
        );

        final dio = DioClientFactory.create(
          env: testEnv,
          readLanguageCode: () => currentLang,
          tokenDelegate: const NoopAuthTokenDelegate(),
          adapterOverride: adapter,
          retryDelayFn: (_) async {},
        );
        addTearDown(dio.close);

        await dio.get<Map<String, Object?>>('/home');
        currentLang = 'vi';
        await dio.get<Map<String, Object?>>('/stories');

        expect(adapter.recordedRequests, hasLength(2));

        final firstHeaders = adapter.recordedRequests[0].headers;
        expect(firstHeaders[ApiHeaders.acceptLanguage], equals('en'));
        final reqId = firstHeaders[ApiHeaders.requestId] as String?;
        expect(reqId, isNotNull);
        expect(reqId!.length, lessThanOrEqualTo(64));
        expect(RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(reqId), isTrue);

        final secondHeaders = adapter.recordedRequests[1].headers;
        expect(secondHeaders[ApiHeaders.acceptLanguage], equals('vi'));
      },
    );
  });

  group('AuthInterceptor', () {
    test(
      'attaches Bearer token and deduplicates concurrent 401 token refreshes',
      () async {
        final delegate = _FakeTokenDelegate(
          accessToken: 'expired-jwt',
          onRefresh: () async {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            return 'fresh-jwt';
          },
        );

        final adapter = _FakeHttpClientAdapter((options) async {
          final auth = options.headers[ApiHeaders.authorization] as String?;
          if (auth == 'Bearer fresh-jwt') {
            return _jsonResponse(200, <String, Object>{'path': options.path});
          }
          return _jsonResponse(401, <String, Object>{
            'status': 401,
            'code': ErrorCodes.authRequired,
            'traceId': 'trace-expired',
          });
        });

        final dio = DioClientFactory.create(
          env: testEnv,
          readLanguageCode: () => 'en',
          tokenDelegate: delegate,
          adapterOverride: adapter,
          retryDelayFn: (_) async {},
        );
        addTearDown(dio.close);

        final responses = await Future.wait<Response<Map<String, Object?>>>(
          <Future<Response<Map<String, Object?>>>>[
            dio.get<Map<String, Object?>>('/me'),
            dio.get<Map<String, Object?>>('/me/progress'),
            dio.get<Map<String, Object?>>('/studio/stories'),
          ],
        );

        expect(responses.every((r) => r.statusCode == 200), isTrue);
        expect(delegate.refreshCalls, equals(1));
        expect(delegate.sessionExpiredCalls, equals(0));
      },
    );

    test('notifies session expired on failed refresh for authenticated requests '
        'and skips for guest 401', () async {
      final authedDelegate = _FakeTokenDelegate(
        accessToken: 'revoked-jwt',
        onRefresh: () async => null,
      );

      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse(401, <String, Object>{
          'status': 401,
          'code': ErrorCodes.authTokenReused,
          'traceId': 'trace-reused',
        }),
      );

      final authedDio = DioClientFactory.create(
        env: testEnv,
        readLanguageCode: () => 'en',
        tokenDelegate: authedDelegate,
        adapterOverride: adapter,
        retryDelayFn: (_) async {},
      );
      addTearDown(authedDio.close);

      await expectLater(
        authedDio.get<Object?>('/me'),
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'mapped Failure',
            equals(
              const Failure.unauthorized(
                code: ErrorCodes.authTokenReused,
                traceId: 'trace-reused',
              ),
            ),
          ),
        ),
      );
      expect(authedDelegate.refreshCalls, equals(1));
      expect(authedDelegate.sessionExpiredCalls, equals(1));

      // Guest request without Authorization header should not trigger signOut.
      final guestDelegate = _FakeTokenDelegate(onRefresh: () async => null);
      final guestDio = DioClientFactory.create(
        env: testEnv,
        readLanguageCode: () => 'en',
        tokenDelegate: guestDelegate,
        adapterOverride: adapter,
        retryDelayFn: (_) async {},
      );
      addTearDown(guestDio.close);

      await expectLater(
        guestDio.get<Object?>('/chapters/2/pages'),
        throwsA(isA<DioException>()),
      );
      expect(guestDelegate.sessionExpiredCalls, equals(0));
    });

    test(
      'respects skipAuth extra flag without attaching Authorization',
      () async {
        final delegate = _FakeTokenDelegate(accessToken: 'secret-token');
        final adapter = _FakeHttpClientAdapter(
          (_) async => _jsonResponse(200, <String, Object>{'ok': true}),
        );

        final dio = DioClientFactory.create(
          env: testEnv,
          readLanguageCode: () => 'en',
          tokenDelegate: delegate,
          adapterOverride: adapter,
          retryDelayFn: (_) async {},
        );
        addTearDown(dio.close);

        await dio.post<Object?>(
          '/auth/refresh',
          options: Options(
            extra: const <String, Object>{ApiRequestExtras.skipAuth: true},
          ),
        );

        expect(
          adapter.recordedRequests.single.headers[ApiHeaders.authorization],
          isNull,
        );
      },
    );
  });

  group('RetryInterceptor & ErrorInterceptor', () {
    test(
      'retries idempotent GET on 503 and recovers on subsequent attempt',
      () async {
        var attempts = 0;
        final adapter = _FakeHttpClientAdapter((_) async {
          attempts += 1;
          if (attempts < 3) {
            return _jsonResponse(503, <String, Object>{
              'status': 503,
              'code': ErrorCodes.internalError,
            });
          }
          return _jsonResponse(200, <String, Object>{'recovered': true});
        });

        final dio = DioClientFactory.create(
          env: testEnv,
          readLanguageCode: () => 'en',
          tokenDelegate: const NoopAuthTokenDelegate(),
          adapterOverride: adapter,
          retryDelayFn: (_) async {},
        );
        addTearDown(dio.close);

        final response = await dio.get<Map<String, Object?>>('/home');
        expect(response.statusCode, equals(200));
        expect(attempts, equals(3));
      },
    );

    test(
      'does not retry non-idempotent POST unless Idempotency-Key is set',
      () async {
        var postAttempts = 0;
        final adapter = _FakeHttpClientAdapter((_) async {
          postAttempts += 1;
          return _jsonResponse(503, <String, Object>{
            'status': 503,
            'code': ErrorCodes.internalError,
            'traceId': 'trace-503',
          });
        });

        final dio = DioClientFactory.create(
          env: testEnv,
          readLanguageCode: () => 'en',
          tokenDelegate: const NoopAuthTokenDelegate(),
          adapterOverride: adapter,
          retryDelayFn: (_) async {},
        );
        addTearDown(dio.close);

        await expectLater(
          dio.post<Object?>('/chapters/1/comments', data: <String, Object>{}),
          throwsA(
            isA<DioException>().having(
              (e) => e.error,
              'ServerFailure',
              equals(
                const Failure.server(statusCode: 503, traceId: 'trace-503'),
              ),
            ),
          ),
        );
        expect(postAttempts, equals(1));

        postAttempts = 0;
        await expectLater(
          dio.post<Object?>(
            '/studio/media/uploads',
            options: Options(
              headers: const <String, Object>{
                ApiHeaders.idempotencyKey: 'idem-001',
              },
            ),
          ),
          throwsA(isA<DioException>()),
        );
        // 1 initial attempt + 2 retries
        expect(postAttempts, equals(3));
      },
    );

    test(
      'never retries 4xx business responses and wraps RFC 9457 Failure',
      () async {
        var attempts = 0;
        final adapter = _FakeHttpClientAdapter((_) async {
          attempts += 1;
          return _jsonResponse(403, <String, Object>{
            'status': 403,
            'code': ErrorCodes.chapterLocked,
            'traceId': 'trace-locked-1',
          });
        });

        final dio = DioClientFactory.create(
          env: testEnv,
          readLanguageCode: () => 'vi',
          tokenDelegate: const NoopAuthTokenDelegate(),
          adapterOverride: adapter,
          retryDelayFn: (_) async {},
        );
        addTearDown(dio.close);

        await expectLater(
          dio.get<Object?>('/chapters/5/pages'),
          throwsA(
            isA<DioException>().having(
              (e) => e.error,
              'Failure',
              equals(
                const Failure.forbidden(
                  code: ErrorCodes.chapterLocked,
                  traceId: 'trace-locked-1',
                ),
              ),
            ),
          ),
        );
        expect(attempts, equals(1));
      },
    );
  });
}
