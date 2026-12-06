import 'package:flutter/material.dart';

import '../../../requests/data/models/service_catalog_model.dart';
import '../cubit/inventory_cubit.dart';

class InventorySubservicePicker extends StatefulWidget {
  const InventorySubservicePicker({
    super.key,
    required this.category,
    required this.initialKeys,
    required this.limit,
  });

  final ServiceCatalogCategory category;
  final Set<String> initialKeys;
  final int limit;

  @override
  State<InventorySubservicePicker> createState() =>
      _InventorySubservicePickerState();
}

class _InventorySubservicePickerState extends State<InventorySubservicePicker> {
  late final Set<String> _selected = {...widget.initialKeys};
  bool _showLimit = false;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: .82,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.category.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              'اختر الخدمات الفرعية (${_selected.length} من ${widget.limit})',
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: widget.category.items.length,
                itemBuilder: (context, index) {
                  final item = widget.category.items[index];
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.name),
                    value: _selected.contains(item.key),
                    onChanged: (checked) => setState(() {
                      _showLimit =
                          checked == true && _selected.length >= widget.limit;
                      if (_showLimit) return;
                      if (checked == true) {
                        _selected.add(item.key);
                      } else {
                        _selected.remove(item.key);
                      }
                    }),
                  );
                },
              ),
            ),
            if (_showLimit)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    widget.limit < InventoryState.maxItemsPerGroup
                        ? 'وصلت للعدد المتاح في التوثيق الحالي.'
                        : 'الحد ${widget.limit} خدمات فرعية و${InventoryState.maxPhotosPerGroup} صور للمجموعة. يمكنك إضافة مجموعة من نفس الخدمة لباقي البنود.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            FilledButton(
              onPressed: () => Navigator.pop(context, _selected),
              child: const Text('تأكيد الاختيار'),
            ),
          ],
        ),
      ),
    );
  }
}
