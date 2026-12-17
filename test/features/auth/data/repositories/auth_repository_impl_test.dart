import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/core/network/api_client.dart';
import 'package:mosque_care_app/core/network/api_endpoints.dart';
import 'package:mosque_care_app/core/storage/token_storage.dart';
import 'package:mosque_care_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mosque_care_app/features/auth/data/repositories/auth_repository_impl.dart';

import '../../../../core/network/api_client_test.dart' show FakeHttpAdapter;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TokenStorage tokenStorage;
  late ApiClient apiClient;
  late FakeHttpAdapter adapter;
  late AuthRepositoryImpl repository;

  const loginResponse = {
    'token': 'test_auth_token',
    'user_email': 'test@example.com',
    'user_nicename': 'test_user',
    'user_display_name': 'Test User',
  };

  const profileResponse = {
    'id': 3,
    'email': 'test@example.com',
    'nicename': 'test_user',
    'display_name': 'Test User',
    'roles': ['mosque_supervisor'],
    'role_label': 'مشرف مسجد',
    'phone': '0500000000',
  };

  ResponseBody jsonResponse(Map<String, dynamic> data, {int statusCode = 200}) {
    return ResponseBody.fromString(
      jsonEncode(data),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  bool matchesEndpoint(RequestOptions options, String endpoint) {
    return options.uri.path.endsWith('/$endpoint');
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});

    tokenStorage = TokenStorage();
    apiClient = ApiClient(tokenStorage);
    adapter = FakeHttpAdapter();

    apiClient.dio.httpClientAdapter = adapter;

    repository = AuthRepositoryImpl(
      remoteDataSource: AuthRemoteDataSource(apiClient),
      tokenStorage: tokenStorage,
    );

    adapter.responder = (options) async {
      if (matchesEndpoint(options, ApiEndpoints.login)) {
        return jsonResponse(loginResponse);
      }

      if (matchesEndpoint(options, ApiEndpoints.profile)) {
        return jsonResponse(profileResponse);
      }

      if (matchesEndpoint(options, ApiEndpoints.logout)) {
        return jsonResponse({'success': true});
      }

      if (matchesEndpoint(options, ApiEndpoints.forgotPassword)) {
        return jsonResponse({'success': true});
      }

      return jsonResponse({'message': 'Unknown endpoint'}, statusCode: 404);
    };
  });

  tearDown(() {
    apiClient.dio.close(force: true);
  });

  group('AuthRepository Login', () {
    test('login saves token and returns current user', () async {
      final user = await repository.login(
        username: 'test_user',
        password: 'test_password',
      );

      expect(user.id, 3);
      expect(user.email, 'test@example.com');

      expect(await tokenStorage.readToken(), 'test_auth_token');

      expect(adapter.requests.length, 2);

      expect(adapter.requests.first.headers['Authorization'], isNull);

      expect(
        adapter.requests.last.headers['Authorization'],
        'Bearer test_auth_token',
      );
    });

    test('failed login does not save token', () async {
      adapter.responder = (options) async {
        return jsonResponse({
          'message': 'Invalid credentials',
        }, statusCode: 401);
      };

      await expectLater(
        repository.login(username: 'test_user', password: 'wrong_password'),
        throwsA(isA<DioException>()),
      );

      expect(await tokenStorage.readToken(), isNull);
      expect(adapter.requests.length, 1);
    });

    test('profile failure after login cleans up token', () async {
      adapter.responder = (options) async {
        if (matchesEndpoint(options, ApiEndpoints.login)) {
          return jsonResponse(loginResponse);
        }

        if (matchesEndpoint(options, ApiEndpoints.profile)) {
          return jsonResponse({'message': 'Server error'}, statusCode: 500);
        }

        return jsonResponse({'success': true});
      };

      await expectLater(
        repository.login(username: 'test_user', password: 'test_password'),
        throwsA(isA<DioException>()),
      );

      expect(await tokenStorage.readToken(), isNull);

      expect(adapter.requests.length, 3);

      expect(
        matchesEndpoint(adapter.requests.last, ApiEndpoints.logout),
        isTrue,
      );
    });

    test('invalid profile response cleans up token', () async {
      adapter.responder = (options) async {
        if (matchesEndpoint(options, ApiEndpoints.login)) {
          return jsonResponse(loginResponse);
        }

        if (matchesEndpoint(options, ApiEndpoints.profile)) {
          return jsonResponse({'success': true});
        }

        return jsonResponse({'success': true});
      };

      await expectLater(
        repository.login(username: 'test_user', password: 'test_password'),
        throwsA(isA<FormatException>()),
      );

      expect(await tokenStorage.readToken(), isNull);
    });
  });

  group('AuthRepository Restore Session', () {
    test('returns null without stored token', () async {
      final user = await repository.restoreSession();

      expect(user, isNull);
      expect(adapter.requests, isEmpty);
    });

    test('restores user with valid stored token', () async {
      await tokenStorage.saveToken('existing_token');

      final user = await repository.restoreSession();

      expect(user?.id, 3);

      expect(await tokenStorage.readToken(), 'existing_token');

      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer existing_token',
      );
    });

    test('expired token returns null and clears storage', () async {
      await tokenStorage.saveToken('expired_token');

      adapter.responder = (options) async {
        return jsonResponse({'message': 'Unauthorized'}, statusCode: 401);
      };

      final user = await repository.restoreSession();

      expect(user, isNull);
      expect(await tokenStorage.readToken(), isNull);
    });

    test('server failure preserves stored token', () async {
      await tokenStorage.saveToken('existing_token');

      adapter.responder = (options) async {
        return jsonResponse({'message': 'Server unavailable'}, statusCode: 500);
      };

      await expectLater(
        repository.restoreSession(),
        throwsA(isA<DioException>()),
      );

      expect(await tokenStorage.readToken(), 'existing_token');
    });
  });

  group('AuthRepository Logout', () {
    test('successful logout clears token', () async {
      await tokenStorage.saveToken('existing_token');

      await repository.logout();

      expect(await tokenStorage.readToken(), isNull);

      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer existing_token',
      );
    });

    test('failed remote logout still clears local token', () async {
      await tokenStorage.saveToken('existing_token');

      adapter.responder = (options) async {
        return jsonResponse({'message': 'Server error'}, statusCode: 500);
      };

      await expectLater(repository.logout(), throwsA(isA<DioException>()));

      expect(await tokenStorage.readToken(), isNull);
    });
  });

  group('AuthRepository Password Recovery', () {
    test('forgot password does not send stored token', () async {
      await tokenStorage.saveToken('existing_token');

      await repository.forgotPassword(userLogin: ' test_user ');

      final request = adapter.requests.single;

      expect(request.headers['Authorization'], isNull);

      expect(request.data, {'user_login': 'test_user'});

      expect(await tokenStorage.readToken(), 'existing_token');
    });
  });
}
