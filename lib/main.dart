import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'session_gate.dart';
import 'core/config/khadem_config.dart';
import 'core/diagnostics/crash_reporting.dart';
import 'core/network/api_client.dart';
import 'core/theme/khadem_theme.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'splash_screen.dart';
import 'onboarding_screen.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'package:device_preview/device_preview.dart';

Future<void> main() async {
  if (kDebugMode && const bool.fromEnvironment('DEVICE_PREVIEW')) {
  DevicePreview.enable();
}
  WidgetsFlutterBinding.ensureInitialized();
  _registerArabicFontLicense();

  if (kReleaseMode && KhademConfig.invalidReleaseSettings.isNotEmpty) {
    runApp(const _MissingReleaseConfiguration());
    return;
  }

  installCrashReporting();

  final preferences = await SharedPreferences.getInstance();
  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage);

  final authRepository = AuthRepositoryImpl(
    remoteDataSource: AuthRemoteDataSource(apiClient),
    tokenStorage: tokenStorage,
  );

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApiClient>.value(value: apiClient),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
      ],
      child: BlocProvider<AuthCubit>(
        create: (_) {
          final authCubit = AuthCubit(authRepository);

          apiClient.onSessionExpired = authCubit.handleSessionExpired;

          return authCubit;
        },
        child: RiwaqApp(preferences: preferences),
      ),
    ),
  );
}

class RiwaqApp extends StatelessWidget {
  const RiwaqApp({super.key, required this.preferences});
  final SharedPreferences preferences;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'خادم | العناية بالمساجد',
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: KhademTheme.light,

    home: SplashScreen(
      nextBuilder: (_) => preferences.getBool('onboarding_complete') == true
          ? const SessionGate()
          : OnboardingScreen(preferences: preferences),
    ),
  );
}

void _registerArabicFontLicense() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/Noto-LICENSE.txt');
    yield LicenseEntryWithLineBreaks(const ['Noto Sans Arabic'], text);
  });
}

class _MissingReleaseConfiguration extends StatelessWidget {
  const _MissingReleaseConfiguration();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: KhademTheme.light,
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'تعذر تشغيل خادم. إعدادات هذه النسخة غير مكتملة.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
