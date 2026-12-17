import 'inventory_item_draft.dart';

class InventoryDraft {
  InventoryDraft({
    required this.mosqueId,
    required this.supervisorName,
    required this.supervisorPhone,
    required List<InventoryItemDraft> items,
  }) : items = List.unmodifiable(items);

  static const maxItems = 30;

  final int mosqueId;
  final String supervisorName;
  final String supervisorPhone;
  final List<InventoryItemDraft> items;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.qtyTotal);

  int get damagedQuantity =>
      items.fold(0, (sum, item) => sum + item.qtyDamaged);

  int get healthyQuantity => totalQuantity - damagedQuantity;

  String? validate() {
    if (mosqueId <= 0) {
      return 'يرجى اختيار المسجد.';
    }

    if (supervisorName.trim().isEmpty) {
      return 'يرجى إدخال اسم المشرف.';
    }

    if (!RegExp(r'^05\d{8}$').hasMatch(supervisorPhone.trim())) {
      return 'يرجى إدخال رقم جوال سعودي صحيح.';
    }

    if (items.isEmpty || items.length > maxItems) {
      return 'يجب إضافة عنصر واحد إلى $maxItems عنصرًا.';
    }

    for (var i = 0; i < items.length; i++) {
      final error = items[i].validate();

      if (error != null) {
        return 'العنصر ${i + 1}: $error';
      }
    }

    return null;
  }
}
