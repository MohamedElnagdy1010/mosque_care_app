import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sentry/sentry.dart';

import '../config/khadem_config.dart';

void installCrashReporting() {
  const dsn = String.fromEnvironment('KHADEM_CRASH_DSN');
  if (!kReleaseMode || !KhademConfig.isValidCrashDsn(dsn)) return;

  // An isolated client avoids automatic instrumentation and session context.
  final client = SentryClient(
    SentryOptions(dsn: dsn)
      ..environment = 'production'
      ..sendDefaultPii = false
      ..sendClientReports = false,
  );

  Future<void> capture(String area, Object error, StackTrace? stack) async {
    try {
      await client.captureEvent(
        SentryEvent(
          level: SentryLevel.error,
          message: SentryMessage('$area: ${error.runtimeType}'),
        ),
        stackTrace: stack,
      );
    } catch (_) {
      // Reporting failures must not cause more application errors.
    }
  }

  final previousFlutterHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    unawaited(capture('Flutter framework', details.exception, details.stack));
    previousFlutterHandler?.call(details);
  };

  final dispatcher = PlatformDispatcher.instance;
  final previousPlatformHandler = dispatcher.onError;
  dispatcher.onError = (error, stack) {
    unawaited(capture('Flutter isolate', error, stack));
    return previousPlatformHandler?.call(error, stack) ?? false;
  };
}
