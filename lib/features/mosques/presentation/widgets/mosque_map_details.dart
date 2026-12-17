import 'package:flutter/material.dart';

import '../../../home/presentation/association_links.dart';
import '../../../home/presentation/models/user_role.dart';
import '../../domain/entities/mosque.dart';
import '../pages/mosque_details_route.dart';

class MosqueMapDetails extends StatelessWidget {
  const MosqueMapDetails({super.key, required this.mosque, required this.role});

  final Mosque mosque;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(mosque.name, style: Theme.of(context).textTheme.titleLarge),
            if (mosque.neighborhood.trim().isNotEmpty)
              Text(mosque.neighborhood),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => Navigator.of(context)
                      .pushReplacement<void, void>(
                        mosqueDetailsRoute(mosqueId: mosque.id, role: role),
                      ),
                  icon: const Icon(Icons.mosque_outlined),
                  label: const Text('تفاصيل المسجد'),
                ),
                OutlinedButton.icon(
                  onPressed: () => AssociationLinks.open(
                    context,
                    Uri.https('www.google.com', '/maps/dir/', {
                      'api': '1',
                      'destination': '${mosque.latitude},${mosque.longitude}',
                    }),
                  ),
                  icon: const Icon(Icons.directions_outlined),
                  label: const Text('الاتجاهات'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
