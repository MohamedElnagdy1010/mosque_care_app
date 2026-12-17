import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:gap/gap.dart';

import '../../../../core/widgets/photo_frame.dart';
import '../models/user_role.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_drawer.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_needs_section.dart';
import '../widgets/home_reminders_card.dart';
import '../widgets/home_role_actions_section.dart';
import '../widgets/home_services_section.dart';
import '../widgets/home_stats_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.role,
    this.onTabSelected,
    this.onLogin,
    this.onLogout,
    this.onProfile,
  });

  final UserRole role;
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onLogin;
  final VoidCallback? onLogout;
  final VoidCallback? onProfile;

  static const Color ink = KhademColors.ink;
  static const Color gold = KhademColors.accent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KhademColors.background,
      appBar: HomeAppbar(onProfilePressed: onProfile),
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
                child: PhotoFrame(
                  child: Image.asset('assets/images/home/banner_4.webp'),
                ),
              ),
              Gap(15),
              HomeNeedsSection(role: role),
              Gap(20),
              HomeRemindersCard(),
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
