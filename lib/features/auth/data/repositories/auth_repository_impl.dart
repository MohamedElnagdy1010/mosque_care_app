import 'package:dio/dio.dart';

import '../../../../core/diagnostics/app_diagnostics.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remoteDataSource,
    required this._tokenStorage,
  });

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<AuthUser> login({
    required String username,
    required String password,
  }) async {
    final response = await _remoteDataSource.login(
      username: username,
      password: password,
    );

    await _tokenStorage.saveToken(response.token.trim());

    try {
      return await _getCurrentUser();
    } catch (_) {
      try {
        await _remoteDataSource.logout();
      } catch (error) {
        logHandledError('Clean up an incomplete sign-in', error);
      } finally {
        await _tokenStorage.deleteToken();
      }

      rethrow;
    }
  }

  Future<AuthUser> _getCurrentUser() async {
    final data = await _remoteDataSource.getCurrentUser();

    return AuthUserModel.fromJson(data);
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final token = await _tokenStorage.readToken();

    if (token == null || token.trim().isEmpty) {
      return null;
    }

    try {
      return await _getCurrentUser();
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await _tokenStorage.deleteToken();

        return null;
      }

      rethrow;
    }
  }

  @override
  Future<void> forgotPassword({required String userLogin}) {
    return _remoteDataSource.forgotPassword(userLogin: userLogin);
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logout();
    } finally {
      await _tokenStorage.deleteToken();
    }
  }
}
