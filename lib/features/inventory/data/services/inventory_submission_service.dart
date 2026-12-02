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

    // The current API payload supports one photo ID.
    // Prevent accidental data loss if the policy changes
    // before the API model is updated.
    if (photos.any((files) => files.length > 1)) {
      throw const FormatException(
        'صيغة الإرسال الحالية لا تدعم الصور المتعددة.',
      );
    }

    _isSubmitting = true;

    try {
      final photoIds = <int>[];

      for (final files in photos) {
        if (files.isEmpty) {
          photoIds.add(0);
          continue;
        }

        final photoId = await photoRepository.uploadPhoto(files.single);

        if (photoId <= 0) {
          throw const FormatException('لم يتم استلام معرّف صورة صالح.');
        }

        photoIds.add(photoId);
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
