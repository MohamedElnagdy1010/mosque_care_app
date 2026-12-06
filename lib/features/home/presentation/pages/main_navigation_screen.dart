import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/pages/profile_screen.dart';
import '../../../mosques/data/repositories/remote_mosque_repository.dart';
import '../../../mosques/presentation/cubit/mosques/mosques_cubit.dart';
import '../../../mosques/presentation/pages/mosques_screen.dart';
import '../association_links.dart';
import '../models/user_role.dart';
import '../widgets/home_bottom_nav_bar.dart';
import 'association_web_screen.dart';
import 'home_screen.dart';
import 'more_screen.dart';

import 'package:mosque_care_app/login_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  bool _isNavigatingToLogin = false;

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج من حسابك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final authCubit = context.read<AuthCubit>();

    if (authCubit.state.status == AuthStatus.loading) {
      return;
    }

    await authCubit.logout();

    if (!mounted) return;

    _goToLogin(message: authCubit.state.errorMessage);
  }

  void _goToLogin({String? message}) {
    if (!mounted || _isNavigatingToLogin) {
      return;
    }

    _isNavigatingToLogin = true;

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

  void _selectTab(int index) {
    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });
  }

  void _openProfile() {
    final authState = context.read<AuthCubit>().state;
    if (authState.status == AuthStatus.loading) return;

    if (authState.status != AuthStatus.authenticated ||
        authState.user == null) {
      _goToLogin();
      return;
    }

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(onLogout: _confirmLogout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;

    final role =
        authState.status == AuthStatus.authenticated && authState.user != null
        ? UserRole.authenticatedUser
        : UserRole.visitor;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          !previous.sessionExpired && current.sessionExpired,
      listener: (context, state) {
        _goToLogin(message: state.errorMessage);
      },
      child: PopScope(
        canPop: _currentIndex == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _currentIndex != 0) {
            _selectTab(0);
          }
        },
        child: Scaffold(
          backgroundColor: KhademColors.background,
          body: TweenAnimationBuilder<double>(
            key: ValueKey(_currentIndex),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 6 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: [
              HomeScreen(
                role: role,
                onTabSelected: _selectTab,
                onLogin: () => _goToLogin(),
                onProfile: _openProfile,
                onLogout: authState.status == AuthStatus.loading
                    ? null
                    : _confirmLogout,
              ),
              BlocProvider(
                key: ValueKey(role),
                create: (context) => MosquesCubit(
                  RemoteMosqueRepository(context.read<ApiClient>()),
                )..loadMosques(),
                child: MosquesScreen(role: role),
              ),
              AssociationWebScreen(
                title: 'تبرع',
                actionLabel: 'التبرع عبر متجر الجمعية',
                url: AssociationLinks.donation,
              ),
              AssociationWebScreen(
                title: 'الأخبار',
                actionLabel: 'عرض أخبار الجمعية',
                url: AssociationLinks.news,
              ),
              MoreScreen(role: role, onProfile: _openProfile),
            ][_currentIndex],
          ),
          bottomNavigationBar: HomeBottomNavBar(
            currentIndex: _currentIndex,
            onItemSelected: _selectTab,
          ),
        ),
      ),
    );
  }
}
