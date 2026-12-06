import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

import '../../../mosques/domain/entities/mosque.dart';
import '../../domain/entities/new_mosque_draft.dart';

class RequestMosqueSelector extends StatelessWidget {
  const RequestMosqueSelector({
    super.key,
    required this.selectedMosque,
    required this.newMosque,
    required this.onChooseExisting,
    required this.onAddNew,
  });

  final Mosque? selectedMosque;
  final NewMosqueDraft? newMosque;

  final VoidCallback onChooseExisting;
  final VoidCallback onAddNew;

  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;

  @override
  Widget build(BuildContext context) {
    final name = newMosque?.name ?? selectedMosque?.name;

    final district = newMosque?.district ?? selectedMosque?.neighborhood;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KhademColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'المسجد المطلوب خدمته',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: _ink,
            ),
          ),

          const SizedBox(height: 12),

          if (name != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: KhademColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.mosque_outlined, color: _gold),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (district != null && district.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(district),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    newMosque != null
                        ? 'مسجد جديد — يتطلب اعتماد الإدارة'
                        : 'مسجد مسجل',
                    style: const TextStyle(fontSize: 12, color: _ink),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onChooseExisting,
              icon: const Icon(Icons.search),
              label: Text(
                selectedMosque != null
                    ? 'تغيير المسجد المسجل'
                    : 'اختيار مسجد مسجل',
              ),
            ),
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onAddNew,
              icon: Icon(
                newMosque != null
                    ? Icons.edit_outlined
                    : Icons.add_circle_outline,
              ),
              label: Text(
                newMosque != null
                    ? 'تعديل بيانات المسجد الجديد'
                    : 'إضافة مسجد جديد',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _ink,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
