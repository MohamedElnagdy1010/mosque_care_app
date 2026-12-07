import 'package:flutter/material.dart';

import '../../../../core/theme/khadem_theme.dart';

import '../../data/models/inventory_submission_model.dart';

class InventorySubmissionSuccess extends StatelessWidget {
  const InventorySubmissionSuccess({
    super.key,
    required this.result,
    required this.onViewHistory,
    required this.onDone,
  });

  final InventorySubmissionResult result;
  final VoidCallback onViewHistory;
  final VoidCallback onDone;

  static const _brown = KhademColors.darkBrown;
  static const _green = Color(0xFF27864A);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 35),
          const CircleAvatar(
            radius: 48,
            backgroundColor: Color(0xFFEAF5ED),
            child: Icon(Icons.check_circle_outline, color: _green, size: 64),
          ),
          const SizedBox(height: 24),
          const Text(
            'تم إرسال التوثيق بنجاح',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _brown,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'تم استلام ${result.count} من عناصر التوثيق.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE8D9C3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'أرقام التوثيقات',
                  style: TextStyle(
                    color: _brown,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final id in result.inventoryIds)
                      Chip(label: Text('#$id')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: onViewHistory,
            icon: const Icon(Icons.history),
            label: const Text('عرض سجل توثيقاتي'),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: onDone,
            icon: const Icon(Icons.check),
            label: const Text('إنهاء التوثيق'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _brown,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }
}
