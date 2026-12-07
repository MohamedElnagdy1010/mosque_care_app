import 'package:dio/dio.dart';

import '../config/khadem_config.dart';
import '../diagnostics/app_diagnostics.dart';
import '../storage/token_storage.dart';
import 'api_auth_mode.dart';
import 'api_endpoints.dart';

class ApiClient {
  ApiClient(this._tokenStorage)
    : _baseUri = KhademConfig.parseApiBase(ApiEndpoints.baseUrl) {
    dio = Dio(
      BaseOptions(
        baseUrl: _baseUri.toString(),
        connectTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  final TokenStorage _tokenStorage;
  final Uri _baseUri;

  late final Dio dio;

  void Function()? onSessionExpired;

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final authMode = _resolveAuthMode(options);

      options.headers.removeWhere(
        (key, _) => key.toLowerCase() == 'authorization',
      );

      if (authMode == ApiAuthMode.none) {
        handler.next(options);
        return;
      }

      if (!_isTrustedApiUri(options.uri)) {
        handler.reject(
          DioException(requestOptions: options, error: 'عنوان API غير موثوق.'),
        );
        return;
      }

      final token = (await _tokenStorage.readToken())?.trim();

      final hasToken = token != null && token.isNotEmpty;

      if (!hasToken && authMode == ApiAuthMode.required) {
        handler.reject(
          DioException(
            requestOptions: options,
            error: 'لا توجد جلسة دخول. سجّل الدخول أولًا.',
          ),
        );
        return;
      }

      if (hasToken) {
        options.headers['Authorization'] = 'Bearer $token';

        options.followRedirects = false;
      }

      handler.next(options);
    } catch (error) {
      handler.reject(DioException(requestOptions: options, error: error));
    }
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final options = error.requestOptions;

    final authMode = _resolveAuthMode(options);

    final shouldInvalidate =
        error.response?.statusCode == 401 &&
        authMode != ApiAuthMode.none &&
        options.extra['handleSessionExpiry'] != false &&
        _isTrustedApiUri(options.uri);

    if (!shouldInvalidate) {
      handler.next(error);
      return;
    }

    final authorization = options.headers['Authorization'];

    if (authorization is! String || !authorization.startsWith('Bearer ')) {
      handler.next(error);
      return;
    }

    final failedToken = authorization.substring('Bearer '.length).trim();

    if (failedToken.isEmpty) {
      handler.next(error);
      return;
    }

    try {
      await _tokenStorage.invalidateIfMatches(
        failedToken,
        onInvalidated: () {
          onSessionExpired?.call();
        },
      );
    } catch (storageError) {
      logHandledError('Invalidate expired session', storageError);
    }

    handler.next(error);
  }

  bool _isTrustedApiUri(Uri uri) {
    return uri.scheme == 'https' &&
        uri.scheme == _baseUri.scheme &&
        uri.host == _baseUri.host &&
        uri.port == _baseUri.port &&
        uri.normalizePath().path.startsWith(_baseUri.path);
  }

  ApiAuthMode _resolveAuthMode(RequestOptions options) {
    final mode = options.extra['authMode'];

    if (mode is ApiAuthMode) {
      return mode;
    }

    // Backward compatibility.
    if (options.extra['requiresAuth'] == true) {
      return ApiAuthMode.required;
    }

    return ApiAuthMode.none;
  }
}
