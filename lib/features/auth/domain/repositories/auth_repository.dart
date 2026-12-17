import '../entities/auth_user.dart';

abstract class AuthRepository {
  Future<AuthUser> login({required String username, required String password});

  Future<AuthUser?> restoreSession();

  Future<void> logout();

  Future<void> forgotPassword({required String userLogin});
}
