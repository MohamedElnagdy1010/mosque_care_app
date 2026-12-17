import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/features/auth/domain/entities/auth_user.dart';
import 'package:mosque_care_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mosque_care_app/features/auth/presentation/cubit/auth_cubit.dart';

class FakeAuthRepository implements AuthRepository {
  static const testUser = AuthUser(
    id: 3,
    email: 'test@example.com',
    nicename: 'test_user',
    displayName: 'Test User',
    roles: ['mosque_supervisor'],
  );

  int loginCalls = 0;
  int restoreCalls = 0;
  int logoutCalls = 0;

  bool failLogin = false;
  bool failRestore = false;
  bool failLogout = false;

  AuthUser? restoredUser;

  Completer<AuthUser>? pendingLogin;

  @override
  Future<AuthUser> login({
    required String username,
    required String password,
  }) async {
    loginCalls++;

    if (failLogin) {
      throw Exception('Login failed');
    }

    if (pendingLogin != null) {
      return pendingLogin!.future;
    }

    return testUser;
  }

  @override
  Future<AuthUser?> restoreSession() async {
    restoreCalls++;

    if (failRestore) {
      throw Exception('Restore failed');
    }

    return restoredUser;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;

    if (failLogout) {
      throw Exception('Logout failed');
    }
  }

  @override
  Future<void> forgotPassword({required String userLogin}) async {}
}

void main() {
  late FakeAuthRepository repository;
  late AuthCubit cubit;

  Future<void> login() {
    return cubit.login(username: 'test_user', password: 'test_password');
  }

  setUp(() {
    repository = FakeAuthRepository();
    cubit = AuthCubit(repository);
  });

  tearDown(() async {
    if (!cubit.isClosed) {
      await cubit.close();
    }
  });

  group('AuthCubit Initial State', () {
    test('starts with initial unauthenticated state', () {
      expect(cubit.state.status, AuthStatus.initial);
      expect(cubit.state.user, isNull);
      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.sessionExpired, isFalse);
    });
  });

  group('AuthCubit Login', () {
    test('successful login emits loading and authenticated', () async {
      final states = <AuthState>[];

      final subscription = cubit.stream.listen(states.add);

      await login();
      await Future<void>.delayed(Duration.zero);

      expect(states.map((state) => state.status), [
        AuthStatus.loading,
        AuthStatus.authenticated,
      ]);

      expect(cubit.state.user, FakeAuthRepository.testUser);

      expect(repository.loginCalls, 1);

      await subscription.cancel();
    });

    test('failed login emits failure without user', () async {
      repository.failLogin = true;

      await login();

      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.user, isNull);
      expect(cubit.state.errorMessage, isNotEmpty);
    });

    test('prevents duplicate login while loading', () async {
      repository.pendingLogin = Completer<AuthUser>();

      final firstLogin = login();

      expect(cubit.state.status, AuthStatus.loading);

      await login();

      expect(repository.loginCalls, 1);

      repository.pendingLogin!.complete(FakeAuthRepository.testUser);

      await firstLogin;

      expect(cubit.state.status, AuthStatus.authenticated);
    });

    test('does not login again while authenticated', () async {
      await login();
      await login();

      expect(repository.loginCalls, 1);

      expect(cubit.state.status, AuthStatus.authenticated);
    });

    test('does not emit after cubit is closed', () async {
      repository.pendingLogin = Completer<AuthUser>();

      final pending = login();

      await cubit.close();

      repository.pendingLogin!.complete(FakeAuthRepository.testUser);

      await pending;

      expect(cubit.isClosed, isTrue);
    });
  });

  group('AuthCubit Restore Session', () {
    test('restores authenticated user', () async {
      repository.restoredUser = FakeAuthRepository.testUser;

      await cubit.restoreSession();

      expect(cubit.state.status, AuthStatus.authenticated);

      expect(cubit.state.user, FakeAuthRepository.testUser);

      expect(repository.restoreCalls, 1);
    });

    test('missing session returns initial state', () async {
      await cubit.restoreSession();

      expect(cubit.state.status, AuthStatus.initial);
      expect(cubit.state.user, isNull);
    });

    test('restore failure emits failure state', () async {
      repository.failRestore = true;

      await cubit.restoreSession();

      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.errorMessage, isNotEmpty);
      expect(cubit.state.user, isNull);
    });
  });

  group('AuthCubit Session Expiry', () {
    test('expired session clears authenticated user', () async {
      await login();

      cubit.handleSessionExpired();

      expect(cubit.state.status, AuthStatus.initial);
      expect(cubit.state.user, isNull);
      expect(cubit.state.sessionExpired, isTrue);
      expect(cubit.state.errorMessage, isNotEmpty);
    });

    test('ignores expiry while unauthenticated', () {
      cubit.handleSessionExpired();

      expect(cubit.state.status, AuthStatus.initial);
      expect(cubit.state.sessionExpired, isFalse);
    });

    test('duplicate expiry keeps existing state', () async {
      await login();

      cubit.handleSessionExpired();

      final expiredState = cubit.state;

      cubit.handleSessionExpired();

      expect(cubit.state, same(expiredState));
    });

    test('new login resets session expired flag', () async {
      await login();

      cubit.handleSessionExpired();

      await login();

      expect(cubit.state.status, AuthStatus.authenticated);

      expect(cubit.state.sessionExpired, isFalse);
      expect(cubit.state.errorMessage, isNull);
    });
  });

  group('AuthCubit Logout', () {
    test('successful logout clears authenticated state', () async {
      await login();

      await cubit.logout();

      expect(repository.logoutCalls, 1);
      expect(cubit.state.status, AuthStatus.initial);
      expect(cubit.state.user, isNull);
      expect(cubit.state.errorMessage, isNull);
    });

    test('logout failure clears user and exposes warning', () async {
      await login();

      repository.failLogout = true;

      await cubit.logout();

      expect(cubit.state.status, AuthStatus.initial);
      expect(cubit.state.user, isNull);
      expect(cubit.state.errorMessage, isNotEmpty);
    });

    test('ignores logout while login is loading', () async {
      repository.pendingLogin = Completer<AuthUser>();

      final pending = login();

      await cubit.logout();

      expect(repository.logoutCalls, 0);

      repository.pendingLogin!.complete(FakeAuthRepository.testUser);

      await pending;

      expect(cubit.state.status, AuthStatus.authenticated);
    });
  });
}
