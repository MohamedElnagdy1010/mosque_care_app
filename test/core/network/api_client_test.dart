import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/core/network/api_auth_mode.dart';
import 'package:mosque_care_app/core/network/api_client.dart';
import 'package:mosque_care_app/core/network/api_endpoints.dart';
import 'package:mosque_care_app/core/storage/token_storage.dart';

class FakeHttpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  int statusCode = 200;

  Future<ResponseBody> Function(RequestOptions options)? responder;

  static ResponseBody jsonResponse(int statusCode) {
    return ResponseBody.fromString(
      '{"success":true}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);

    if (responder != null) {
      return responder!(options);
    }

    return jsonResponse(statusCode);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStorage tokenStorage;
  late ApiClient apiClient;
  late FakeHttpAdapter adapter;

  late int sessionExpiredCount;

  Options authOptions(ApiAuthMode mode, {bool handleSessionExpiry = true}) {
    return Options(
      extra: {'authMode': mode, 'handleSessionExpiry': handleSessionExpiry},
    );
  }

  bool hasAuthorization(RequestOptions request) {
    return request.headers.keys.any(
      (key) => key.toLowerCase() == 'authorization',
    );
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});

    tokenStorage = TokenStorage();
    apiClient = ApiClient(tokenStorage);
    adapter = FakeHttpAdapter();

    apiClient.dio.httpClientAdapter = adapter;

    sessionExpiredCount = 0;

    apiClient.onSessionExpired = () {
      sessionExpiredCount++;
    };
  });

  tearDown(() {
    apiClient.dio.close(force: true);
  });

  group('Public API Security', () {
    test('does not attach stored token to public API', () async {
      await tokenStorage.saveToken('test_token');

      await apiClient.dio.get(
        ApiEndpoints.mosques,
        options: authOptions(ApiAuthMode.none),
      );

      expect(adapter.requests.length, 1);
      expect(hasAuthorization(adapter.requests.single), isFalse);
    });

    test('removes manually supplied authorization', () async {
      await apiClient.dio.get(
        ApiEndpoints.statistics,
        options: Options(
          headers: {'authorization': 'Bearer manual_token'},
          extra: {'authMode': ApiAuthMode.none},
        ),
      );

      expect(hasAuthorization(adapter.requests.single), isFalse);
    });

    test('public 401 does not invalidate stored token', () async {
      await tokenStorage.saveToken('test_token');

      adapter.statusCode = 401;

      await expectLater(
        apiClient.dio.get(
          ApiEndpoints.mosques,
          options: authOptions(ApiAuthMode.none),
        ),
        throwsA(isA<DioException>()),
      );

      expect(await tokenStorage.readToken(), 'test_token');

      expect(sessionExpiredCount, 0);
    });
  });

  group('Protected API Security', () {
    test('attaches bearer token to protected API', () async {
      await tokenStorage.saveToken('test_token');

      await apiClient.dio.get(
        ApiEndpoints.profile,
        options: authOptions(ApiAuthMode.required),
      );

      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer test_token',
      );
    });

    test('disables redirects for authenticated requests', () async {
      await tokenStorage.saveToken('test_token');

      await apiClient.dio.get(
        ApiEndpoints.profile,
        options: authOptions(ApiAuthMode.required),
      );

      expect(adapter.requests.single.followRedirects, isFalse);
    });

    test('rejects protected API without token', () async {
      await expectLater(
        apiClient.dio.get(
          ApiEndpoints.profile,
          options: authOptions(ApiAuthMode.required),
        ),
        throwsA(isA<DioException>()),
      );

      expect(adapter.requests, isEmpty);
    });

    test('rejects authenticated request to external host', () async {
      await tokenStorage.saveToken('test_token');

      await expectLater(
        apiClient.dio.get(
          'https://example.com/private',
          options: authOptions(ApiAuthMode.required),
        ),
        throwsA(isA<DioException>()),
      );

      expect(adapter.requests, isEmpty);

      expect(await tokenStorage.readToken(), 'test_token');
    });

    test('rejects authenticated request outside API path', () async {
      await tokenStorage.saveToken('test_token');

      await expectLater(
        apiClient.dio.get(
          'https://wordpress.aait-sa.com/private',
          options: authOptions(ApiAuthMode.required),
        ),
        throwsA(isA<DioException>()),
      );

      expect(adapter.requests, isEmpty);
    });

    test('rejects authenticated request over HTTP', () async {
      await tokenStorage.saveToken('test_token');

      final insecureUrl = ApiEndpoints.baseUrl.replaceFirst(
        'https://',
        'http://',
      );

      await expectLater(
        apiClient.dio.get(
          '$insecureUrl${ApiEndpoints.profile}',
          options: authOptions(ApiAuthMode.required),
        ),
        throwsA(isA<DioException>()),
      );

      expect(adapter.requests, isEmpty);
    });

    test('supports optional auth without token', () async {
      await apiClient.dio.get(
        ApiEndpoints.mosques,
        options: authOptions(ApiAuthMode.optional),
      );

      expect(adapter.requests.length, 1);

      expect(hasAuthorization(adapter.requests.single), isFalse);
    });

    test('supports legacy requiresAuth option', () async {
      await tokenStorage.saveToken('test_token');

      await apiClient.dio.get(
        ApiEndpoints.profile,
        options: Options(extra: {'requiresAuth': true}),
      );

      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer test_token',
      );
    });
  });

  group('Session Expiry Security', () {
    test('401 invalidates current token', () async {
      await tokenStorage.saveToken('test_token');

      adapter.statusCode = 401;

      await expectLater(
        apiClient.dio.get(
          ApiEndpoints.requests,
          options: authOptions(ApiAuthMode.required),
        ),
        throwsA(isA<DioException>()),
      );

      expect(await tokenStorage.readToken(), isNull);
      expect(sessionExpiredCount, 1);
    });

    test('403 does not invalidate session', () async {
      await tokenStorage.saveToken('test_token');

      adapter.statusCode = 403;

      await expectLater(
        apiClient.dio.get(
          ApiEndpoints.requests,
          options: authOptions(ApiAuthMode.required),
        ),
        throwsA(isA<DioException>()),
      );

      expect(await tokenStorage.readToken(), 'test_token');

      expect(sessionExpiredCount, 0);
    });

    test('respects disabled session expiry handling', () async {
      await tokenStorage.saveToken('test_token');

      adapter.statusCode = 401;

      await expectLater(
        apiClient.dio.get(
          ApiEndpoints.profile,
          options: authOptions(
            ApiAuthMode.required,
            handleSessionExpiry: false,
          ),
        ),
        throwsA(isA<DioException>()),
      );

      expect(await tokenStorage.readToken(), 'test_token');

      expect(sessionExpiredCount, 0);
    });

    test('connection timeout preserves session', () async {
      await tokenStorage.saveToken('test_token');

      adapter.responder = (options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        );
      };

      await expectLater(
        apiClient.dio.get(
          ApiEndpoints.requests,
          options: authOptions(ApiAuthMode.required),
        ),
        throwsA(isA<DioException>()),
      );

      expect(await tokenStorage.readToken(), 'test_token');

      expect(sessionExpiredCount, 0);
    });

    test('old 401 cannot invalidate a new different token', () async {
      await tokenStorage.saveToken('old_token');

      final requestStarted = Completer<void>();
      final responseCompleter = Completer<ResponseBody>();

      adapter.responder = (options) {
        requestStarted.complete();

        return responseCompleter.future;
      };

      final request = apiClient.dio.get(
        ApiEndpoints.requests,
        options: authOptions(ApiAuthMode.required),
      );

      final assertion = expectLater(request, throwsA(isA<DioException>()));

      await requestStarted.future;

      await tokenStorage.saveToken('new_token');

      responseCompleter.complete(FakeHttpAdapter.jsonResponse(401));

      await assertion;

      expect(await tokenStorage.readToken(), 'new_token');

      expect(sessionExpiredCount, 0);
    });
  });
}
