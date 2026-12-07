import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/khadem_theme.dart';

import '../../../requests/data/models/service_catalog_model.dart';
import '../cubit/inventory_cubit.dart';
import 'inventory_item_card.dart';
import 'inventory_subservice_picker.dart';

class InventoryCategorySelector extends StatelessWidget {
  const InventoryCategorySelector({
    super.key,
    required this.entries,
    required this.categories,
    required this.selectionLimit,
  });

  final List<InventoryEntry> entries;
  final List<ServiceCatalogCategory> categories;
  final int selectionLimit;

  static const _brown = KhademColors.darkBrown;
  static const _maxPhotos = InventoryState.maxPhotosPerGroup;

  Future<bool> _confirmRemoval(BuildContext context, String action) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(action),
        content: const Text(
          'سيتم حذف بيانات البنود المستبعدة وصورها من هذا التوثيق.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  bool _hasDetails(InventoryEntry entry) {
    final item = entry.item;
    return entry.photos.isNotEmpty ||
        item.notes.isNotEmpty ||
        item.qtyTotal != 1 ||
        item.qtyDamaged != 0 ||
        (item.isOther && item.title.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InventoryCubit>();
    final groupId = entries.first.groupId;
    final category = categories
        .where((item) => item.key == entries.first.item.categoryKey)
        .firstOrNull;
    final selected = entries
        .where((entry) => entry.item.itemKey.isNotEmpty)
        .toList();
    final photoCount = entries.fold<int>(
      0,
      (sum, entry) => sum + entry.photos.length,
    );

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE8D9C3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'الخدمة الرئيسية',
                      filled: true,
                      fillColor: const Color(0xFFFFF9F0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        isDense: true,
                        value: category?.key,
                        hint: const Text(
                          'اختر الخدمة',
                          overflow: TextOverflow.ellipsis,
                        ),
                        items: [
                          for (final item in categories)
                            DropdownMenuItem(
                              value: item.key,
                              child: Text(
                                item.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (key) async {
                          if (key == null || key == category?.key) return;
                          if (entries.any(_hasDetails) &&
                              !await _confirmRemoval(
                                context,
                                'تغيير الخدمة الرئيسية؟',
                              )) {
                            return;
                          }
                          if (!context.mounted) return;
                          final item = categories.firstWhere(
                            (item) => item.key == key,
                          );
                          cubit.selectCategory(
                            groupId,
                            categoryKey: key,
                            categoryName: item.name,
                          );
                        },
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'حذف المجموعة',
                  icon: const Icon(Icons.delete_outline, color: _brown),
                  onPressed: () async {
                    if (entries.any(_hasDetails) &&
                        !await _confirmRemoval(
                          context,
                          'حذف مجموعة التوثيق؟',
                        )) {
                      return;
                    }
                    if (context.mounted) cubit.removeGroup(groupId);
                  },
                ),
              ],
            ),
            if (category != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.checklist),
                label: const Text('اختيار الخدمات الفرعية'),
                onPressed: () async {
                  FocusScope.of(context).unfocus();
                  final keys = await showModalBottomSheet<Set<String>>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    showDragHandle: true,
                    builder: (_) => InventorySubservicePicker(
                      category: category,
                      initialKeys: selected
                          .map((entry) => entry.item.itemKey)
                          .toSet(),
                      limit: selectionLimit,
                    ),
                  );
                  if (!context.mounted || keys == null) return;
                  if (selected.any(
                        (entry) =>
                            !keys.contains(entry.item.itemKey) &&
                            _hasDetails(entry),
                      ) &&
                      !await _confirmRemoval(
                        context,
                        'حذف البنود غير المحددة؟',
                      )) {
                    return;
                  }
                  if (!context.mounted) return;
                  cubit.selectGroupItems(groupId, {
                    for (final item in category.items)
                      if (keys.contains(item.key)) item.key: item.name,
                  });
                },
              ),
              if (selected.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Text(
                    'البنود المختارة ${selected.length} · صور المجموعة $photoCount من $_maxPhotos',
                    style: const TextStyle(color: _brown),
                  ),
                ),
                for (var index = 0; index < selected.length; index++)
                  InventoryItemCard(
                    key: ValueKey(selected[index].id),
                    entry: selected[index],
                    initiallyExpanded: index == 0,
                    remainingPhotos: _maxPhotos - photoCount,
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
