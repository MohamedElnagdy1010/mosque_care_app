import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'session_gate.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/khadem_theme.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'splash_screen.dart';
import 'onboarding_screen.dart';
import 'features/auth/domain/repositories/auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
    theme: KhademTheme.light,
    builder: (context, child) => Directionality(
      textDirection: TextDirection.rtl,
      child: child ?? const SizedBox.shrink(),
    ),

    home: SplashScreen(
      nextBuilder: (_) => preferences.getBool('onboarding_complete') == true
          ? const SessionGate()
          : OnboardingScreen(preferences: preferences),
    ),
  );
}
