import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/features/auth/domain/entities/auth_user.dart';
import 'package:mosque_care_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mosque_care_app/features/auth/presentation/cubit/password_recovery_cubit.dart';
import 'package:mosque_care_app/features/auth/presentation/cubit/password_recovery_state.dart';

class FakeAuthRepository implements AuthRepository {
  int calls = 0;

  String? receivedUsername;

  bool shouldFail = false;

  Completer<void>? pending;

  @override
  Future<void> forgotPassword({required String userLogin}) async {
    calls++;
    receivedUsername = userLogin;

    if (shouldFail) {
      throw Exception('Request failed');
    }

    if (pending != null) {
      await pending!.future;
    }
  }

  @override
  Future<AuthUser> login({required String username, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<void> logout() async {}
}

void main() {
  late FakeAuthRepository repository;
  late PasswordRecoveryCubit cubit;

  setUp(() {
    repository = FakeAuthRepository();
    cubit = PasswordRecoveryCubit(repository);
  });

  tearDown(() async {
    if (!cubit.isClosed) {
      await cubit.close();
    }
  });

  test('initial state is correct', () {
    expect(cubit.state.status, PasswordRecoveryStatus.initial);
  });

  test('rejects empty username', () async {
    await cubit.forgotPassword('   ');

    expect(repository.calls, 0);

    expect(cubit.state.status, PasswordRecoveryStatus.failure);
  });

  test('trims username and completes successfully', () async {
    await cubit.forgotPassword('  test_user  ');

    expect(repository.receivedUsername, 'test_user');
    expect(repository.calls, 1);

    expect(cubit.state.status, PasswordRecoveryStatus.success);
  });

  test('handles repository failure', () async {
    repository.shouldFail = true;

    await cubit.forgotPassword('test_user');

    expect(cubit.state.status, PasswordRecoveryStatus.failure);
  });

  test('prevents duplicate requests while loading', () async {
    repository.pending = Completer<void>();

    final firstRequest = cubit.forgotPassword('test_user');

    expect(cubit.state.status, PasswordRecoveryStatus.loading);

    await cubit.forgotPassword('test_user');

    expect(repository.calls, 1);

    repository.pending!.complete();

    await firstRequest;
  });

  test('prevents another request after success', () async {
    await cubit.forgotPassword('test_user');

    await cubit.forgotPassword('test_user');

    expect(repository.calls, 1);
  });

  test('does not emit after cubit is closed', () async {
    repository.pending = Completer<void>();

    final request = cubit.forgotPassword('test_user');

    await cubit.close();

    repository.pending!.complete();

    await request;

    expect(cubit.isClosed, isTrue);
  });
}
