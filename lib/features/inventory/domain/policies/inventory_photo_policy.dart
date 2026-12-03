class InventoryPhotoPolicy {
  InventoryPhotoPolicy._();

  static const int maxPhotosPerItem = 10;

  static String? validateForSubmission(Iterable<int> photoCounts) {
    var index = 0;

    for (final count in photoCounts) {
      index++;

      if (count < 0) {
        return 'العنصر $index: عدد الصور غير صالح.';
      }

      if (count > maxPhotosPerItem) {
        return 'العنصر $index يحتوي على $count صور. '
            'الحد الأقصى $maxPhotosPerItem صور لكل عنصر.';
      }
    }

    return null;
  }
}
