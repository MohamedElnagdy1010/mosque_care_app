import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/password_recovery_cubit.dart';
import 'features/auth/presentation/pages/forgot_password_screen.dart';
import 'features/auth/presentation/widgets/login_artwork.dart';
import 'features/auth/presentation/widgets/login_form.dart';
import 'features/home/presentation/models/user_role.dart';
import 'features/home/presentation/pages/main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onAuthChanged(BuildContext context, AuthState state) {
    if (state.status == AuthStatus.failure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage ?? 'تعذر تسجيل الدخول')),
      );
    }
    if (state.status == AuthStatus.authenticated) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              const MainNavigationScreen(role: UserRole.authenticatedUser),
        ),
      );
    }
  }

  void _signIn() {
    FocusScope.of(context).unfocus();
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك أدخل اسم المستخدم وكلمة المرور')),
      );
      return;
    }
    context.read<AuthCubit>().login(username: username, password: password);
  }

  void _recoverPassword() {
    FocusScope.of(context).unfocus();
    final repository = context.read<AuthRepository>();
    final username = _usernameController.text.trim();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => PasswordRecoveryCubit(repository),
          child: ForgotPasswordScreen(initialUsername: username),
        ),
      ),
    );
  }

  void _continueAsGuest() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 240),
        reverseTransitionDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 180),
        pageBuilder: (_, _, _) =>
            const MainNavigationScreen(role: UserRole.visitor),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: animation.drive(
              CurveTween(
                curve: const Interval(0, 0.85, curve: Curves.easeInOut),
              ),
            ),
            child: SlideTransition(
              position: animation.drive(
                Tween(
                  begin: const Offset(0, 0.025),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeOutCubic)),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select(
      (AuthCubit cubit) => cubit.state.status == AuthStatus.loading,
    );
    return BlocListener<AuthCubit, AuthState>(
      listener: _onAuthChanged,
      child: Scaffold(
        body: LoginArtwork(
          child: LoginForm(
            username: _usernameController,
            password: _passwordController,
            isLoading: isLoading,
            onSignIn: _signIn,
            onForgotPassword: _recoverPassword,
            onContinueAsGuest: _continueAsGuest,
          ),
        ),
      ),
    );
  }
}
