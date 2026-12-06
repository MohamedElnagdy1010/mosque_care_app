import '../../domain/entities/inventory_draft.dart';
import '../../domain/policies/inventory_photo_policy.dart';

class InventorySubmissionModel {
  InventorySubmissionModel({
    required this.draft,
    required List<List<int>> photoIds,
  }) : photoIds = List.unmodifiable(photoIds.map(List<int>.unmodifiable));

  final InventoryDraft draft;
  final List<List<int>> photoIds;

  Map<String, dynamic> toJson() {
    final error = draft.validate();

    if (error != null) {
      throw FormatException(error);
    }

    if (photoIds.length != draft.items.length) {
      throw const FormatException('عدد معرّفات الصور لا يطابق عدد الموجودات.');
    }

    final photoError = InventoryPhotoPolicy.validateForSubmission(
      photoIds.map((ids) => ids.length),
    );
    if (photoError != null) throw FormatException(photoError);

    if (photoIds.expand((ids) => ids).any((id) => id <= 0)) {
      throw const FormatException('يوجد معرّف صورة غير صالح.');
    }

    return {
      'mosque_id': draft.mosqueId,
      'supervisor_name': draft.supervisorName.trim(),
      'supervisor_phone': draft.supervisorPhone.trim(),
      'inventory': List.generate(draft.items.length, (index) {
        final item = draft.items[index];

        return {
          'item_title': item.title.trim(),
          'qty_total': item.qtyTotal,
          'qty_damaged': item.qtyDamaged,
          'photo_ids': photoIds[index].toSet().toList(),
          'notes': item.notes.trim(),
        };
      }),
    };
  }
}

class InventorySubmissionResult {
  InventorySubmissionResult({required List<int> inventoryIds})
    : inventoryIds = List.unmodifiable(inventoryIds);

  final List<int> inventoryIds;

  int get count => inventoryIds.length;

  factory InventorySubmissionResult.fromJson(Map<String, dynamic> json) {
    final rawIds = json['inventory_ids'];

    if (rawIds is! List || rawIds.isEmpty) {
      throw const FormatException('لم يتم استلام معرّفات التوثيق من الخادم.');
    }

    final ids = <int>[];

    for (final value in rawIds) {
      final int? id = value is int
          ? value
          : value is String
          ? int.tryParse(value)
          : null;

      if (id == null || id <= 0) {
        throw const FormatException(
          'استجابة الخادم تحتوي على معرّف توثيق غير صالح.',
        );
      }

      if (ids.contains(id)) {
        throw const FormatException('استجابة الخادم تحتوي على معرّفات مكررة.');
      }

      ids.add(id);
    }

    return InventorySubmissionResult(inventoryIds: ids);
  }
}
