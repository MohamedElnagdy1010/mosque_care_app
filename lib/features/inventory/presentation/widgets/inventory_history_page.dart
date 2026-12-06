import 'package:flutter/material.dart';

import '../../domain/entities/inventory_page.dart';
import '../pages/inventory_details_screen.dart';

class InventoryHistoryPage extends StatelessWidget {
  const InventoryHistoryPage({
    super.key,
    required this.page,
    required this.onPageSelected,
    required this.onRefresh,
  });

  final InventoryPage page;
  final ValueChanged<int> onPageSelected;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (page.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                page.page == 1
                    ? 'لا توجد توثيقات مطابقة.'
                    : 'لا توجد توثيقات في هذه الصفحة.',
                textAlign: TextAlign.center,
              ),
            )
          else ...[
            Text('إجمالي السجلات: ${page.total}'),
            const SizedBox(height: 8),
          ],
          for (final record in page.items)
            Card(
              child: ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(record.title),
                subtitle: Text(
                  '${record.mosqueName.isEmpty ? 'مسجد رقم ${record.mosqueId}' : record.mosqueName}\n'
                  'الإجمالي ${record.totalQuantity} · التالف ${record.damagedQuantity}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => InventoryDetailsScreen(id: record.id),
                  ),
                ),
              ),
            ),
          if (page.page > 1 || page.hasNext)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: page.page > 1
                        ? () => onPageSelected(page.page - 1)
                        : null,
                    child: const Text('السابق'),
                  ),
                  Text('صفحة ${page.page}'),
                  OutlinedButton(
                    onPressed: page.hasNext
                        ? () => onPageSelected(page.page + 1)
                        : null,
                    child: const Text('التالي'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
