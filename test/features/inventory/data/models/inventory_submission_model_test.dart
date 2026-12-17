import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/features/inventory/data/models/inventory_submission_model.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_draft.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_item_draft.dart';

InventoryDraft validDraft() {
  return InventoryDraft(
    mosqueId: 1486,
    supervisorName: 'محمد أحمد',
    supervisorPhone: '0501234567',
    items: [
      const InventoryItemDraft().copyWith(
        categoryKey: 'maintenance_hvac',
        categoryName: 'التكييف',
        itemKey: 'airConditioning',
        title: 'مكيف',
        qtyTotal: 10,
        qtyDamaged: 2,
        notes: 'يحتاج إلى صيانة',
      ),
    ],
  );
}

void main() {
  group('InventorySubmissionModel', () {
    test('builds independent inventory payload', () {
      final model = InventorySubmissionModel(
        draft: validDraft(),
        photoIds: [
          [123, 124, 123],
        ],
      );

      final json = model.toJson();

      expect(json['mosque_id'], 1486);
      expect(json['supervisor_name'], 'محمد أحمد');
      expect(json['supervisor_phone'], '0501234567');

      expect(json.containsKey('needs'), isFalse);
      expect(json.containsKey('submission_id'), isFalse);

      final item = (json['inventory'] as List).single;

      expect(item['item_title'], 'مكيف');
      expect(item['qty_total'], 10);
      expect(item['qty_damaged'], 2);
      expect(item['photo_ids'], [123, 124]);
      expect(item.containsKey('photo'), isFalse);
      expect(item['notes'], 'يحتاج إلى صيانة');
    });

    test('supports inventory without photos', () {
      final model = InventorySubmissionModel(
        draft: validDraft(),
        photoIds: [[]],
      );

      final json = model.toJson();

      expect((json['inventory'] as List).single['photo_ids'], isEmpty);
    });

    test('rejects mismatched photo IDs', () {
      final model = InventorySubmissionModel(draft: validDraft(), photoIds: []);

      expect(model.toJson, throwsA(isA<FormatException>()));
    });

    test('rejects negative photo IDs', () {
      final model = InventorySubmissionModel(
        draft: validDraft(),
        photoIds: [
          [-1],
        ],
      );

      expect(model.toJson, throwsA(isA<FormatException>()));
    });
  });

  group('InventorySubmissionResult', () {
    test('parses inventory IDs', () {
      final result = InventorySubmissionResult.fromJson({
        'inventory_ids': [101, 102],
      });

      expect(result.inventoryIds, [101, 102]);
      expect(result.count, 2);
    });

    test('parses string IDs', () {
      final result = InventorySubmissionResult.fromJson({
        'inventory_ids': ['101', '102'],
      });

      expect(result.inventoryIds, [101, 102]);
    });

    test('rejects missing inventory IDs', () {
      expect(
        () => InventorySubmissionResult.fromJson({}),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects empty inventory IDs', () {
      expect(
        () => InventorySubmissionResult.fromJson({'inventory_ids': []}),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects invalid inventory IDs', () {
      expect(
        () => InventorySubmissionResult.fromJson({
          'inventory_ids': [0],
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects duplicate inventory IDs', () {
      expect(
        () => InventorySubmissionResult.fromJson({
          'inventory_ids': [101, 101],
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
