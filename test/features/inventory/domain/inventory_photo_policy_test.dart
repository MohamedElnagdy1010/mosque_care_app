import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/features/inventory/domain/policies/inventory_photo_policy.dart';

void main() {
  group('InventoryPhotoPolicy', () {
    test('supports five photos locally', () {
      expect(InventoryPhotoPolicy.maxLocalPhotos, 5);
    });

    test('current API supports one photo', () {
      expect(InventoryPhotoPolicy.maxApiPhotos, 1);

      expect(InventoryPhotoPolicy.supportsMultiplePhotos, isFalse);
    });

    test('allows inventory without photos', () {
      expect(InventoryPhotoPolicy.validateForSubmission([0, 0, 0]), isNull);
    });

    test('allows one photo per item', () {
      expect(InventoryPhotoPolicy.validateForSubmission([1, 0, 1]), isNull);
    });

    test('rejects multiple photos for current API', () {
      expect(
        InventoryPhotoPolicy.validateForSubmission([1, 3]),
        contains('العنصر 2'),
      );
    });

    test('rejects more than five photos', () {
      expect(InventoryPhotoPolicy.validateForSubmission([6]), isNotNull);
    });

    test('rejects negative photo counts', () {
      expect(InventoryPhotoPolicy.validateForSubmission([-1]), isNotNull);
    });
  });
}
