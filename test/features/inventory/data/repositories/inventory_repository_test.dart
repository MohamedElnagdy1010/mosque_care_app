import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/core/network/api_client.dart';
import 'package:mosque_care_app/core/storage/token_storage.dart';

import 'package:mosque_care_app/features/inventory/data/models/inventory_submission_model.dart';
import 'package:mosque_care_app/features/inventory/data/repositories/inventory_repository.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_draft.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_item_draft.dart';

class FakeTokenStorage extends TokenStorage {
  FakeTokenStorage(this.token);

  final String? token;

  @override
  Future<String?> readToken() async => token;
}

InventorySubmissionModel validSubmission() {
  return InventorySubmissionModel(
    draft: InventoryDraft(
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
        ),
      ],
    ),
    photoIds: [
      [301, 302],
    ],
  );
}

void main() {
  const sampleRecord = {
    'id': '501',
    'mosque_id': '1486',
    'mosque_name': 'مسجد الاختبار',
    'item_title': 'مصابيح',
    'qty_total': 10,
    'qty_damaged': '2',
    'photo': {'url': 'https://example.test/inventory.jpg'},
    'notes': 'تم توثيق الإضاءة',
    'submission_id': '',
    'created_at': '2026-12-02T10:00:00Z',
  };

  test('lists the authenticated account inventory for a mosque', () async {
    final client = ApiClient(FakeTokenStorage('test-token'));
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, 'khadim/v1/inventory');
          expect(options.headers['Authorization'], 'Bearer test-token');
          expect(options.queryParameters, {
            'lang': 'ar',
            'page': 2,
            'per_page': 20,
            'mosque_id': 1486,
          });
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'items': [sampleRecord],
                'page': 2,
                'total': 21,
              },
            ),
          );
        },
      ),
    );

    final page = await InventoryRepository(client)
        .getMyInventory(page: 2, mosqueId: 1486);

    expect(page.page, 2);
    expect(page.hasNext, isFalse);
    expect(page.items.single.id, 501);
    expect(page.items.single.healthyQuantity, 8);
    expect(page.items.single.submissionId, isNull);
  });

  test('reads authenticated inventory details', () async {
    final client = ApiClient(FakeTokenStorage('test-token'));
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, 'khadim/v1/inventory/501');
          expect(options.headers['Authorization'], 'Bearer test-token');
          expect(options.queryParameters, {'lang': 'ar'});
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: sampleRecord,
            ),
          );
        },
      ),
    );

    final record = await InventoryRepository(client).getInventoryDetails(501);

    expect(record.mosqueName, 'مسجد الاختبار');
    expect(record.notes, 'تم توثيق الإضاءة');
    expect(record.photoUrls, ['https://example.test/inventory.jpg']);
    expect(record.createdAt, DateTime.utc(2026, 12, 2, 10));
  });

  test(
    'reads all gallery images in order without duplicating the legacy photo',
    () async {
      final client = ApiClient(FakeTokenStorage('test-token'));
      const first = 'https://example.test/inventory.jpg';
      const second = 'https://example.test/inventory-2.jpg';
      client.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                ...sampleRecord,
                'photo_ids': [301, 302],
                'photos': [
                  {'id': 301, 'url': first},
                  {'id': 302, 'url': second},
                ],
              },
            ),
          ),
        ),
      );

      final record = await InventoryRepository(client).getInventoryDetails(501);

      expect(record.photoUrls, [first, second]);
    },
  );

  test('rejects a mismatched inventory detail record', () async {
    final client = ApiClient(FakeTokenStorage('test-token'));
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: sampleRecord,
          ),
        ),
      ),
    );

    await expectLater(
      InventoryRepository(client).getInventoryDetails(502),
      throwsA(isA<FormatException>()),
    );
  });

  test('protects the inventory history and detail endpoints', () async {
    final client = ApiClient(FakeTokenStorage(null));
    final repository = InventoryRepository(client);

    await expectLater(
      repository.getMyInventory(),
      throwsA(isA<DioException>()),
    );
    await expectLater(
      repository.getInventoryDetails(501),
      throwsA(isA<DioException>()),
    );
  });

  test('submits authenticated independent inventory', () async {
    final client = ApiClient(FakeTokenStorage('test-token'));

    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'POST');
          expect(options.path, 'khadim/v1/inventory');

          expect(options.headers['Authorization'], 'Bearer test-token');

          expect(options.queryParameters['lang'], 'ar');

          final body = options.data as Map<String, dynamic>;

          expect(body['mosque_id'], 1486);
          expect(body.containsKey('needs'), isFalse);

          final item = (body['inventory'] as List).single;

          expect(item['photo_ids'], [301, 302]);
          expect(item['qty_total'], 10);
          expect(item['qty_damaged'], 2);

          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 201,
              data: {
                'inventory_ids': [501],
              },
            ),
          );
        },
      ),
    );

    final repository = InventoryRepository(client);

    final result = await repository.submitInventory(validSubmission());

    expect(result.inventoryIds, [501]);
  });

  test('rejects unauthenticated inventory submission', () async {
    final client = ApiClient(FakeTokenStorage(null));

    final repository = InventoryRepository(client);

    await expectLater(
      repository.submitInventory(validSubmission()),
      throwsA(isA<DioException>()),
    );
  });

  test('rejects invalid submission response', () async {
    final client = ApiClient(FakeTokenStorage('test-token'));

    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 201,
              data: {
                'inventory_ids': [0],
              },
            ),
          );
        },
      ),
    );

    final repository = InventoryRepository(client);

    await expectLater(
      repository.submitInventory(validSubmission()),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects mismatched inventory response count', () async {
    final client = ApiClient(FakeTokenStorage('test-token'));

    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 201,
              data: {
                'inventory_ids': [501, 502],
              },
            ),
          );
        },
      ),
    );

    final repository = InventoryRepository(client);

    await expectLater(
      repository.submitInventory(validSubmission()),
      throwsA(isA<FormatException>()),
    );
  });
}
