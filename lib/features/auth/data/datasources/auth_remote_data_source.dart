import 'package:dio/dio.dart';

import '../../../../core/network/api_auth_mode.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/login_response_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<LoginResponseModel> login({
    required String username,
    required String password,
  }) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      queryParameters: {'lang': 'ar'},
      data: {'username': username.trim(), 'password': password},
      options: Options(
        contentType: Headers.jsonContentType,
        extra: {'authMode': ApiAuthMode.none},
      ),
    );

    final data = response.data;

    if (data == null) {
      throw const FormatException('رد تسجيل الدخول فارغ.');
    }

    return LoginResponseModel.fromJson(data);
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      ApiEndpoints.profile,
      queryParameters: {'lang': 'ar'},
      options: Options(
        extra: {'authMode': ApiAuthMode.required, 'handleSessionExpiry': false},
      ),
    );

    final data = response.data;

    if (data == null || data.isEmpty) {
      throw const FormatException('تعذر قراءة بيانات المستخدم.');
    }

    return data;
  }

  Future<void> forgotPassword({required String userLogin}) async {
    final login = userLogin.trim();

    if (login.isEmpty) {
      throw ArgumentError('Username cannot be empty.');
    }

    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      ApiEndpoints.forgotPassword,
      queryParameters: {'lang': 'ar'},
      data: {'user_login': login},
      options: Options(
        contentType: Headers.jsonContentType,
        extra: {'authMode': ApiAuthMode.none},
      ),
    );

    if (response.data?['success'] != true) {
      throw const FormatException('تعذر إرسال طلب استعادة كلمة المرور.');
    }
  }

  Future<void> logout() async {
    await _apiClient.dio.post<void>(
      ApiEndpoints.logout,
      queryParameters: {'lang': 'ar'},
      options: Options(
        extra: {'authMode': ApiAuthMode.required, 'handleSessionExpiry': false},
      ),
    );
  }
}
