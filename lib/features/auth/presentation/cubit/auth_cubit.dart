import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

enum AuthStatus { initial, loading, authenticated, failure }

class AuthState {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.sessionExpired = false,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? errorMessage;
  final bool sessionExpired;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (isClosed ||
        state.status == AuthStatus.loading ||
        state.status == AuthStatus.authenticated) {
      return;
    }

    emit(const AuthState(status: AuthStatus.loading));

    try {
      final user = await _repository.login(
        username: username,
        password: password,
      );

      if (isClosed) return;

      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } catch (error) {
      if (isClosed) return;

      debugPrint('AUTH ERROR TYPE: ${error.runtimeType}');

      if (error is DioException) {
        debugPrint('AUTH HTTP STATUS: ${error.response?.statusCode}');
      }

      emit(
        const AuthState(
          status: AuthStatus.failure,
          errorMessage: 'تعذر تسجيل الدخول. تحقق من البيانات وحاول مرة أخرى.',
        ),
      );
    }
  }

  Future<void> restoreSession() async {
    if (isClosed || state.status == AuthStatus.loading) {
      return;
    }

    emit(const AuthState(status: AuthStatus.loading));

    try {
      final user = await _repository.restoreSession();

      if (isClosed) return;

      if (user == null) {
        emit(const AuthState());
        return;
      }

      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } catch (error) {
      if (isClosed) return;

      debugPrint('SESSION RESTORE ERROR: ${error.runtimeType}');

      emit(
        const AuthState(
          status: AuthStatus.failure,
          errorMessage:
              'تعذر التحقق من جلسة الدخول. تحقق من الإنترنت وحاول مرة أخرى.',
        ),
      );
    }
  }

  void handleSessionExpired() {
    if (isClosed ||
        state.sessionExpired ||
        state.status != AuthStatus.authenticated) {
      return;
    }

    emit(
      const AuthState(
        status: AuthStatus.initial,
        sessionExpired: true,
        errorMessage: 'انتهت صلاحية جلسة الدخول. يرجى تسجيل الدخول مرة أخرى.',
      ),
    );
  }

  Future<void> logout() async {
    if (isClosed || state.status == AuthStatus.loading) {
      return;
    }

    emit(AuthState(status: AuthStatus.loading, user: state.user));

    String? logoutError;

    try {
      await _repository.logout();
    } catch (error) {
      logoutError =
          'تم إنهاء الجلسة محليًا، لكن تعذر إكمال تسجيل الخروج بالكامل.';

      debugPrint('LOGOUT ERROR TYPE: ${error.runtimeType}');

      if (error is DioException) {
        debugPrint('LOGOUT HTTP STATUS: ${error.response?.statusCode}');
      }
    } finally {
      if (!isClosed) {
        emit(AuthState(status: AuthStatus.initial, errorMessage: logoutError));
      }
    }
  }
}
