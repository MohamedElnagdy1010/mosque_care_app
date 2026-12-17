import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/home/presentation/models/user_role.dart';
import 'features/home/presentation/pages/main_navigation_screen.dart';
import 'login_screen.dart';

class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  late Future<void> _restoreFuture;

  bool _isLeavingSession = false;

  @override
  void initState() {
    super.initState();

    _restoreFuture = context.read<AuthCubit>().restoreSession();
  }

  void _retry() {
    if (_isLeavingSession) return;

    setState(() {
      _restoreFuture = context.read<AuthCubit>().restoreSession();
    });
  }

  Future<void> _continueToLogin() async {
    if (_isLeavingSession) return;

    setState(() {
      _isLeavingSession = true;
    });

    final authCubit = context.read<AuthCubit>();

    await authCubit.logout();

    if (!mounted) return;

    final message = authCubit.state.errorMessage;
    final messenger = ScaffoldMessenger.of(context);

    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );

    if (message != null && message.trim().isNotEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _restoreFuture,
      builder: (context, snapshot) {
        if (_isLeavingSession ||
            snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final authState = context.read<AuthCubit>().state;

        if (authState.status == AuthStatus.authenticated &&
            authState.user != null) {
          return const MainNavigationScreen(role: UserRole.authenticatedUser);
        }

        if (authState.status == AuthStatus.failure || snapshot.hasError) {
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        size: 54,
                        color: KhademColors.primary,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'تعذر التحقق من جلسة الدخول',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _retry,
                        child: const Text('إعادة المحاولة'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _continueToLogin,
                        child: const Text(
                          'إنهاء الجلسة والانتقال إلى تسجيل الدخول',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return const LoginScreen();
      },
    );
  }
}
