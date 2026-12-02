class InventoryPhotoPolicy {
  InventoryPhotoPolicy._();

  // Maximum number supported by the application.
  static const int maxLocalPhotos = 5;

  // Maximum number currently supported by the API.
  static const int maxApiPhotos = 1;

  static bool get supportsMultiplePhotos => maxApiPhotos > 1;

  static String? validateForSubmission(Iterable<int> photoCounts) {
    var index = 0;

    for (final count in photoCounts) {
      index++;

      if (count < 0 || count > maxLocalPhotos) {
        return 'العنصر $index: عدد الصور غير صالح.';
      }

      if (count > maxApiPhotos) {
        return 'العنصر $index يحتوي على $count صور. '
            'يدعم الخادم حاليًا صورة واحدة لكل عنصر. '
            'يرجى العودة للتعديل.';
      }
    }

    return null;
  }
}
