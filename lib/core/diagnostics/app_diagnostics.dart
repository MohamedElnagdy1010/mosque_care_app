import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

void logHandledError(String operation, Object error) {
  if (!kDebugMode) return;

  final details = error is DioException
      ? '${error.type.name} / HTTP ${error.response?.statusCode ?? 'n/a'}'
      : error.runtimeType.toString();
  debugPrint('$operation: $details');
}
