import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../models/user_role.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_drawer.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_needs_section.dart';
import '../widgets/home_news_section.dart';
import '../widgets/home_role_actions_section.dart';
import '../widgets/home_services_section.dart';
import '../widgets/home_stats_section.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/pages/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.role,
    this.onTabSelected,
    this.onLogin,
    this.onLogout,
  });

  final UserRole role;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onLogin;
  final VoidCallback? onLogout;

  static const Color darkBrown = Color(0xFF4A2A16);
  static const Color gold = Color(0xFFD6A343);

  void _openProfile(BuildContext context) {
    final authState = context.read<AuthCubit>().state;

    if (authState.status == AuthStatus.loading) {
      return;
    }

    if (authState.status != AuthStatus.authenticated ||
        authState.user == null) {
      onLogin?.call();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(onLogout: onLogout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF4E2),
      appBar: HomeAppbar(onProfilePressed: () => _openProfile(context)),
      drawer: HomeDrawer(
        role: role,
        onTabSelected: onTabSelected,
        onLogin: onLogin,
        onLogout: onLogout,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              HomeHeroBanner(),
              Gap(12),
              HomeStatsSection(role: role),
              Gap(20),
              HomeServicesSection(onTabSelected: onTabSelected, role: role),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 10,
                ),
                child: Image.asset('assets/images/home/banner_4.png'),
              ),
              Gap(15),
              HomeNeedsSection(role: role),
              Gap(20),
              HomeNewsSection(),
              const Gap(20),
              HomeRoleActionsSection(role: role, onTabSelected: onTabSelected),
              const Gap(25),
            ],
          ),
        ),
      ),
    );
  }
}
