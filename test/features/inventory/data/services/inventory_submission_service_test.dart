import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:mosque_care_app/features/inventory/data/models/inventory_submission_model.dart';
import 'package:mosque_care_app/features/inventory/data/repositories/inventory_repository.dart';
import 'package:mosque_care_app/features/inventory/data/services/inventory_submission_service.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_draft.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_item_draft.dart';
import 'package:mosque_care_app/features/requests/data/repositories/request_photo_repository.dart';

class FakePhotoRepository implements RequestPhotoRepository {
  FakePhotoRepository(this.upload);

  final Future<int> Function(XFile) upload;

  final uploadedPhotos = <XFile>[];

  @override
  Future<int> uploadPhoto(XFile photo) {
    uploadedPhotos.add(photo);
    return upload(photo);
  }
}

class FakeInventoryRepository extends Fake implements InventoryRepository {
  FakeInventoryRepository(this.submit);

  final Future<InventorySubmissionResult> Function(InventorySubmissionModel)
  submit;

  final submissions = <InventorySubmissionModel>[];

  @override
  Future<InventorySubmissionResult> submitInventory(
    InventorySubmissionModel submission,
  ) {
    submissions.add(submission);
    return submit(submission);
  }
}

InventoryDraft validDraft({int mosqueId = 1486}) {
  return InventoryDraft(
    mosqueId: mosqueId,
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
      ),
      const InventoryItemDraft().copyWith(
        categoryKey: 'maintenance_electrical',
        categoryName: 'الكهرباء',
        itemKey: 'bulb',
        title: 'مصباح',
        qtyTotal: 20,
        qtyDamaged: 5,
      ),
    ],
  );
}

void main() {
  late FakePhotoRepository photoRepository;
  late FakeInventoryRepository inventoryRepository;
  late InventorySubmissionService service;

  setUp(() {
    var nextPhotoId = 301;
    photoRepository = FakePhotoRepository((_) async => nextPhotoId++);

    inventoryRepository = FakeInventoryRepository(
      (_) async => InventorySubmissionResult(inventoryIds: [501, 502]),
    );

    service = InventorySubmissionService(
      photoRepository: photoRepository,
      inventoryRepository: inventoryRepository,
    );
  });

  test('uploads and associates photos correctly', () async {
    final result = await service.submit(
      draft: validDraft(),
      itemPhotos: [
        [XFile('/tmp/ac.jpg'), XFile('/tmp/ac2.jpg')],
        [XFile('/tmp/bulb.jpg')],
      ],
    );

    expect(result.inventoryIds, [501, 502]);
    expect(photoRepository.uploadedPhotos.length, 3);

    final submission = inventoryRepository.submissions.single;

    expect(submission.photoIds, [
      [301, 302],
      [303],
    ]);
    expect(submission.draft.totalQuantity, 30);
    expect(submission.draft.damagedQuantity, 7);
    expect(service.isSubmitting, isFalse);
  });

  test('submits inventory without photos', () async {
    await service.submit(draft: validDraft(), itemPhotos: [[], []]);

    expect(photoRepository.uploadedPhotos, isEmpty);

    expect(inventoryRepository.submissions.single.photoIds, [[], []]);
  });

  test('rejects more than ten photos before any upload', () async {
    await expectLater(
      service.submit(
        draft: validDraft(),
        itemPhotos: [
          [XFile('/tmp/ac.jpg')],
          List.generate(11, (index) => XFile('/tmp/bulb_$index.jpg')),
        ],
      ),
      throwsA(isA<FormatException>()),
    );

    expect(photoRepository.uploadedPhotos, isEmpty);
    expect(inventoryRepository.submissions, isEmpty);
    expect(service.isSubmitting, isFalse);
  });

  test('rejects invalid draft before uploading', () async {
    await expectLater(
      service.submit(
        draft: validDraft(mosqueId: 0),
        itemPhotos: [
          [XFile('/tmp/ac.jpg')],
          [],
        ],
      ),
      throwsA(isA<FormatException>()),
    );

    expect(photoRepository.uploadedPhotos, isEmpty);
    expect(inventoryRepository.submissions, isEmpty);
  });

  test('rejects mismatched item photos', () async {
    await expectLater(
      service.submit(draft: validDraft(), itemPhotos: []),
      throwsA(isA<FormatException>()),
    );

    expect(photoRepository.uploadedPhotos, isEmpty);
    expect(inventoryRepository.submissions, isEmpty);
  });

  test('stops submission when photo upload fails', () async {
    service = InventorySubmissionService(
      photoRepository: FakePhotoRepository(
        (_) async => throw StateError('Upload failed'),
      ),
      inventoryRepository: inventoryRepository,
    );

    await expectLater(
      service.submit(
        draft: validDraft(),
        itemPhotos: [
          [XFile('/tmp/ac.jpg')],
          [],
        ],
      ),
      throwsA(isA<StateError>()),
    );

    expect(inventoryRepository.submissions, isEmpty);
    expect(service.isSubmitting, isFalse);
  });

  test('resets submission state after API failure', () async {
    service = InventorySubmissionService(
      photoRepository: photoRepository,
      inventoryRepository: FakeInventoryRepository(
        (_) async => throw StateError('API failed'),
      ),
    );

    await expectLater(
      service.submit(draft: validDraft(), itemPhotos: [[], []]),
      throwsA(isA<StateError>()),
    );

    expect(service.isSubmitting, isFalse);
  });

  test('prevents concurrent submissions', () async {
    final completer = Completer<int>();

    service = InventorySubmissionService(
      photoRepository: FakePhotoRepository((_) => completer.future),
      inventoryRepository: inventoryRepository,
    );

    final firstSubmission = service.submit(
      draft: validDraft(),
      itemPhotos: [
        [XFile('/tmp/ac.jpg')],
        [],
      ],
    );

    expect(service.isSubmitting, isTrue);

    await expectLater(
      service.submit(draft: validDraft(), itemPhotos: [[], []]),
      throwsA(isA<StateError>()),
    );

    completer.complete(301);

    await firstSubmission;

    expect(inventoryRepository.submissions.length, 1);
    expect(service.isSubmitting, isFalse);
  });
}
