import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

class MosqueLastVisitCard extends StatelessWidget {
  const MosqueLastVisitCard({
    super.key,
    this.visitDate,
    this.serviceType,
    this.visitStatus,
  });

  final String? visitDate;
  final String? serviceType;
  final String? visitStatus;

  @override
  Widget build(BuildContext context) {
    final hasVisit = visitDate != null && visitDate!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KhademColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_month_outlined, color: KhademColors.primary),
              SizedBox(width: 8),
              Text(
                'آخر زيارة للمسجد',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: KhademColors.ink,
                ),
              ),
            ],
          ),
          const Divider(height: 28),

          if (!hasVisit)
            const Text(
              'لا توجد زيارات مسجلة حتى الآن',
              style: TextStyle(color: KhademColors.muted, fontSize: 14),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _VisitInfo(label: 'تاريخ الزيارة', value: visitDate!),
                ),
                Expanded(
                  child: _VisitInfo(
                    label: 'نوع الخدمة',
                    value: serviceType ?? 'غير محدد',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _VisitInfo(label: 'حالة الزيارة', value: visitStatus ?? 'غير محدد'),
          ],
        ],
      ),
    );
  }
}

class _VisitInfo extends StatelessWidget {
  const _VisitInfo({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: KhademColors.muted),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: KhademColors.ink,
          ),
        ),
      ],
    );
  }
}
