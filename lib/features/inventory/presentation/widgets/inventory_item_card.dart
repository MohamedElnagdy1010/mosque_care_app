import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/inventory_cubit.dart';
import 'inventory_photo_picker.dart';

class InventoryItemCard extends StatelessWidget {
  const InventoryItemCard({
    super.key,
    required this.entry,
    required this.initiallyExpanded,
    required this.remainingPhotos,
  });

  final InventoryEntry entry;
  final bool initiallyExpanded;
  final int remainingPhotos;

  static const _ink = KhademColors.ink;

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: KhademColors.tint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: KhademColors.evergreen),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InventoryCubit>();
    final item = entry.item;

    final validQuantity =
        item.qtyTotal >= 1 &&
        item.qtyDamaged >= 0 &&
        item.qtyDamaged <= item.qtyTotal;

    return ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      maintainState: true,
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 14),
      title: Text(
        item.title.isEmpty ? 'أخرى' : item.title,
        style: const TextStyle(color: _ink, fontWeight: FontWeight.bold),
      ),
      subtitle: Text('الصور المرفقة (${entry.photos.length})'),
      children: [
        if (item.isOther) ...[
          TextFormField(
            initialValue: item.title,
            decoration: _decoration('حدد اسم العنصر'),
            onChanged: (value) => cubit.updateItem(entry.id, title: value),
          ),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: item.qtyTotal.toString(),
                keyboardType: TextInputType.number,
                decoration: _decoration('الإجمالي'),
                onChanged: (value) => cubit.updateItem(
                  entry.id,
                  qtyTotal: int.tryParse(value) ?? -1,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                initialValue: item.qtyDamaged.toString(),
                keyboardType: TextInputType.number,
                decoration: _decoration('التالف'),
                onChanged: (value) => cubit.updateItem(
                  entry.id,
                  qtyDamaged: int.tryParse(value) ?? -1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: validQuantity
                ? const Color(0xFFEAF5ED)
                : const Color(0xFFFDECEC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            validQuantity
                ? 'العدد السليم: ${item.qtyHealthy}'
                : 'يرجى التأكد من صحة الأعداد',
            style: TextStyle(
              color: validQuantity ? const Color(0xFF27864A) : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextFormField(
          initialValue: item.notes,
          maxLines: 3,
          decoration: _decoration('ملاحظات'),
          onChanged: (value) => cubit.updateItem(entry.id, notes: value),
        ),
        const SizedBox(height: 14),
        InventoryPhotoPicker(entry: entry, remainingPhotos: remainingPhotos),
      ],
    );
  }
}
