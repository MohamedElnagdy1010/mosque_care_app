import '../config/khadem_config.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static const baseUrl = KhademConfig.apiBaseUrl;

  static const _prefix = 'khadim/v1';

  // Authentication
  static const login = '$_prefix/auth/login';
  static const logout = '$_prefix/auth/logout';
  static const forgotPassword = '$_prefix/auth/forgot-password';
  static const resetPassword = '$_prefix/auth/reset-password';

  // Public APIs
  static const health = '$_prefix/health';
  static const mosques = '$_prefix/mosques';
  static const mosqueFilters = '$_prefix/mosques/filters';
  static const catalogCategories = '$_prefix/catalog/categories';
  static const needs = '$_prefix/needs';
  static const statistics = '$_prefix/statistics';

  // Protected APIs
  static const profile = '$_prefix/me';
  static const catalog = '$_prefix/catalog';
  static const requests = '$_prefix/requests';
  static const photos = '$_prefix/photos';
  static const inventory = '$_prefix/inventory';
}
