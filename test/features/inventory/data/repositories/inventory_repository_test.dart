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
      supervisorRole: 'مشرف',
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
    photoIds: [301],
  );
}

void main() {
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

          expect(item['photo'], 301);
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
