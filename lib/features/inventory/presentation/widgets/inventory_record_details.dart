import 'package:flutter/material.dart';

import '../../domain/entities/inventory_record.dart';
import 'inventory_photo_grid.dart';

class InventoryRecordDetails extends StatelessWidget {
  const InventoryRecordDetails({super.key, required this.record});

  final InventoryRecord record;

  @override
  Widget build(BuildContext context) {
    final createdAt = record.createdAt?.toLocal();
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(record.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          record.mosqueName.isEmpty
              ? 'مسجد رقم ${record.mosqueId}'
              : record.mosqueName,
        ),
        if (createdAt != null)
          Text(
            'التاريخ: ${MaterialLocalizations.of(context).formatCompactDate(createdAt)}',
          ),
        if (record.submissionId != null)
          Text('مرتبط بطلب خدمة رقم #${record.submissionId}'),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 20,
              runSpacing: 10,
              children: [
                Text('الإجمالي: ${record.totalQuantity}'),
                Text('السليم: ${record.healthyQuantity}'),
                Text('التالف: ${record.damagedQuantity}'),
              ],
            ),
          ),
        ),
        if (record.notes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('ملاحظات العنصر', style: theme.textTheme.titleMedium),
          Text(record.notes),
        ],
        if (record.photoUrls.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'صور التوثيق (${record.photoUrls.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          InventoryPhotoGrid.network(photoUrls: record.photoUrls),
        ],
      ],
    );
  }
}
