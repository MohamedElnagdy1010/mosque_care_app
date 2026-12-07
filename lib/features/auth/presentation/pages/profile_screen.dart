import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/khadem_theme.dart';

import '../../../inventory/presentation/pages/inventory_history_screen.dart';
import '../../../inventory/presentation/pages/inventory_screen.dart';
import '../../../requests/presentation/pages/my_requests_screen.dart';
import '../../../requests/presentation/pages/service_request_screen.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_info_tile.dart';

import '../widgets/auth_guard.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onLogout});

  final VoidCallback? onLogout;

  static const _brown = KhademColors.darkBrown;
  static const _gold = KhademColors.gold;
  static const _background = KhademColors.cream;

  @override
  Widget build(BuildContext context) {
    return AuthGuard(builder: _buildProfile);
  }

  Widget _buildProfile(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text(
          'حسابي',
          style: TextStyle(color: _brown, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _background,
        foregroundColor: _brown,
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            final user = state.user;

            if (state.status != AuthStatus.authenticated || user == null) {
              return const Center(
                child: Text(
                  'يرجى تسجيل الدخول للوصول إلى حسابك.',
                  textAlign: TextAlign.center,
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ProfileHeader(user: user),

                const SizedBox(height: 24),

                _sectionTitle('البيانات الشخصية'),

                const SizedBox(height: 12),

                _sectionCard(
                  children: [
                    ProfileInfoTile(
                      icon: Icons.person_outline,
                      label: 'الاسم الكامل',
                      value: user.fullName,
                    ),
                    const Divider(height: 1),
                    ProfileInfoTile(
                      icon: Icons.email_outlined,
                      label: 'البريد الإلكتروني',
                      value: user.email,
                      isLtr: true,
                    ),
                    const Divider(height: 1),
                    ProfileInfoTile(
                      icon: Icons.phone_outlined,
                      label: 'رقم الجوال',
                      value: user.phone,
                      isLtr: true,
                    ),
                    const Divider(height: 1),
                    ProfileInfoTile(
                      icon: Icons.verified_user_outlined,
                      label: 'صفة الحساب',
                      value: user.roleLabel,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                _sectionTitle('خدماتي'),

                const SizedBox(height: 12),

                _sectionCard(
                  children: [
                    _actionTile(
                      context,
                      title: 'طلب خدمة جديدة',
                      icon: Icons.add_circle_outline,
                      page: const ServiceRequestScreen(),
                    ),
                    const Divider(height: 1),
                    _actionTile(
                      context,
                      title: 'طلباتي',
                      icon: Icons.assignment_outlined,
                      page: const MyRequestsScreen(),
                    ),
                    const Divider(height: 1),
                    _actionTile(
                      context,
                      title: 'توثيق الموجودات',
                      icon: Icons.inventory_2_outlined,
                      page: const InventoryScreen(),
                    ),
                    const Divider(height: 1),
                    _actionTile(
                      context,
                      title: 'سجل توثيقاتي',
                      icon: Icons.history,
                      page: const InventoryHistoryScreen(),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                OutlinedButton.icon(
                  onPressed: onLogout == null
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          onLogout?.call();
                        },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('تسجيل الخروج'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB91C1C),
                    backgroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    side: const BorderSide(color: Color(0xFFEAC6C2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'خادم | منصة العناية ببيوت الله',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF9B8B7A), fontSize: 12),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: _brown,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _sectionCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8D9C3)),
      ),
      child: Column(children: children),
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget page,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: _gold),
      title: Text(
        title,
        style: const TextStyle(color: _brown, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.chevron_left_rounded, color: _brown),
      onTap: () {
        if (context.read<AuthCubit>().state.status !=
            AuthStatus.authenticated) {
          return;
        }

        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
      },
    );
  }
}
