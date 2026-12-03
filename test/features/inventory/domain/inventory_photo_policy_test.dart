import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/features/inventory/domain/policies/inventory_photo_policy.dart';

void main() {
  group('InventoryPhotoPolicy', () {
    test('allows inventory without photos', () {
      expect(InventoryPhotoPolicy.validateForSubmission([0, 0, 0]), isNull);
    });

    test('allows up to ten photos per item', () {
      expect(InventoryPhotoPolicy.validateForSubmission([1, 0, 10]), isNull);
    });

    test('rejects more than ten photos per item', () {
      expect(
        InventoryPhotoPolicy.validateForSubmission([1, 11]),
        contains('العنصر 2'),
      );
    });

    test('rejects negative photo counts', () {
      expect(InventoryPhotoPolicy.validateForSubmission([-1]), isNotNull);
    });
  });
}
