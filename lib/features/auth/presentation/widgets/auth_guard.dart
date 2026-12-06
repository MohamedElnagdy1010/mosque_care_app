import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mosque_care_app/login_screen.dart';

import '../cubit/auth_cubit.dart';

class AuthGuard extends StatelessWidget {
  const AuthGuard({super.key, required this.builder});

  final WidgetBuilder builder;

  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;
  static const _background = KhademColors.background;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.loading) {
          return const Scaffold(
            backgroundColor: _background,
            body: Center(child: CircularProgressIndicator(color: _gold)),
          );
        }

        final isAuthenticated =
            state.status == AuthStatus.authenticated && state.user != null;

        if (isAuthenticated) {
          return builder(context);
        }

        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            title: const Text('تسجيل الدخول مطلوب'),
            centerTitle: true,
            backgroundColor: _background,
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 64,
                      color: _gold,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'هذه الخدمة تتطلب تسجيل الدخول',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'يرجى تسجيل الدخول إلى حسابك '
                      'للاستفادة من هذه الخدمة.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushAndRemoveUntil(
                            MaterialPageRoute<void>(
                              builder: (_) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        icon: const Icon(Icons.login_rounded),
                        label: const Text('تسجيل الدخول'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _ink,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
