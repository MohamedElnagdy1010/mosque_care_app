import 'package:image_picker/image_picker.dart';

import '../../../requests/data/repositories/request_photo_repository.dart';

import '../../domain/entities/inventory_draft.dart';
import '../../domain/policies/inventory_photo_policy.dart';

import '../models/inventory_submission_model.dart';
import '../repositories/inventory_repository.dart';

class InventorySubmissionService {
  InventorySubmissionService({
    required this.photoRepository,
    required this.inventoryRepository,
  });

  final RequestPhotoRepository photoRepository;
  final InventoryRepository inventoryRepository;

  bool _isSubmitting = false;

  bool get isSubmitting => _isSubmitting;

  Future<InventorySubmissionResult> submit({
    required InventoryDraft draft,
    required List<List<XFile>> itemPhotos,
  }) async {
    if (_isSubmitting) {
      throw StateError('جارٍ إرسال توثيق الموجودات بالفعل.');
    }

    final error = draft.validate();

    if (error != null) {
      throw FormatException(error);
    }

    final photos = itemPhotos
        .map((items) => List<XFile>.unmodifiable(items))
        .toList(growable: false);

    if (photos.length != draft.items.length) {
      throw const FormatException('الصور لا تطابق عناصر التوثيق.');
    }

    final photoError = InventoryPhotoPolicy.validateForSubmission(
      photos.map((files) => files.length),
    );

    if (photoError != null) {
      throw FormatException(photoError);
    }

    _isSubmitting = true;

    try {
      final photoIds = <List<int>>[];

      for (final files in photos) {
        final itemIds = <int>[];
        for (final file in files) {
          final photoId = await photoRepository.uploadPhoto(file);

          if (photoId <= 0) {
            throw const FormatException('لم يتم استلام معرّف صورة صالح.');
          }
          itemIds.add(photoId);
        }

        photoIds.add(itemIds);
      }

      final submission = InventorySubmissionModel(
        draft: draft,
        photoIds: photoIds,
      );

      return await inventoryRepository.submitInventory(submission);
    } finally {
      _isSubmitting = false;
    }
  }
}
