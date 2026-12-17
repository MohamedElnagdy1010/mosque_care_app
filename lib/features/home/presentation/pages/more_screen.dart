import 'package:flutter/material.dart';

import '../association_links.dart';
import '../models/user_role.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.role, required this.onProfile});

  final UserRole role;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final privacyPolicy = AssociationLinks.privacyPolicy;
    return Scaffold(
      appBar: AppBar(title: const Text('المزيد'), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(
                  role == UserRole.visitor ? 'تسجيل الدخول' : 'حسابي',
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: onProfile,
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.language_outlined),
                title: const Text('موقع الجمعية'),
                trailing: const Icon(Icons.open_in_new),
                onTap: () =>
                    AssociationLinks.open(context, AssociationLinks.website),
              ),
            ),
            if (privacyPolicy != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('سياسة الخصوصية'),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => AssociationLinks.open(context, privacyPolicy),
                ),
              ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.support_agent_outlined),
                title: const Text('تواصل معنا'),
                trailing: const Icon(Icons.open_in_new),
                onTap: () =>
                    AssociationLinks.open(context, AssociationLinks.contact),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
