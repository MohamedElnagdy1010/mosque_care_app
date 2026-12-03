import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/core/network/api_client.dart';
import 'package:mosque_care_app/core/network/api_endpoints.dart';
import 'package:mosque_care_app/core/storage/token_storage.dart';
import 'package:mosque_care_app/features/auth/domain/entities/auth_user.dart';
import 'package:mosque_care_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mosque_care_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mosque_care_app/features/inventory/data/repositories/inventory_repository.dart';
import 'package:mosque_care_app/features/inventory/data/services/inventory_submission_service.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_draft.dart';
import 'package:mosque_care_app/features/inventory/domain/entities/inventory_item_draft.dart';
import 'package:mosque_care_app/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:mosque_care_app/features/inventory/presentation/pages/inventory_review_screen.dart';
import 'package:mosque_care_app/features/mosques/domain/entities/mosque.dart';
import 'package:mosque_care_app/features/requests/data/repositories/request_photo_repository.dart';

class _TestTokenStorage extends TokenStorage {
  @override
  Future<String?> readToken() async => 'test-token';
}

class _TestAuthRepository extends Fake implements AuthRepository {
  @override
  Future<AuthUser?> restoreSession() async => const AuthUser(
    email: '',
    nicename: 'test-account',
    displayName: 'مشرف الاختبار',
  );
}

void main() {
  testWidgets('submits inventory and opens its record from history', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthCubit(_TestAuthRepository());
    addTearDown(auth.close);
    await auth.restoreSession();

    final client = ApiClient(_TestTokenStorage());
    const mosque = Mosque(
      id: '1486',
      name: 'مسجد الاختبار',
      neighborhood: 'الحي',
    );
    const item = InventoryItemDraft(
      categoryKey: 'electrical',
      categoryName: 'الكهرباء',
      itemKey: 'lights',
      title: 'مصابيح',
      qtyTotal: 10,
      qtyDamaged: 2,
      notes: 'توثيق الإضاءة',
    );
    final draft = InventoryDraft(
      mosqueId: 1486,
      supervisorName: 'مشرف الاختبار',
      supervisorPhone: '0500000000',
      items: const [item],
    );

    const record = {
      'id': 501,
      'mosque_id': 1486,
      'mosque_name': 'مسجد الاختبار',
      'item_title': 'مصابيح',
      'qty_total': 10,
      'qty_damaged': 2,
      'notes': 'توثيق الإضاءة',
    };
    final calls = <String>[];
    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.headers['Authorization'], 'Bearer test-token');
          final call = '${options.method} ${options.path}';
          calls.add(call);
          final (code, data) = switch (call) {
            'POST ${ApiEndpoints.inventory}' => (
              201,
              {
                'inventory_ids': [501],
              },
            ),
            'GET ${ApiEndpoints.inventory}' => (
              200,
              {
                'items': [record],
                'total': 1,
                'page': 1,
              },
            ),
            'GET ${ApiEndpoints.inventory}/501' => (200, record),
            _ => throw StateError('Unexpected request: $call'),
          };
          if (options.method == 'POST') {
            final payload = options.data as Map<String, dynamic>;
            final row = (payload['inventory'] as List).single;
            expect(row['photo_ids'], isEmpty);
            expect(row['notes'], item.notes);
          } else if (options.path == ApiEndpoints.inventory) {
            expect(options.queryParameters['mosque_id'], 1486);
          }
          handler.resolve(
            Response(requestOptions: options, statusCode: code, data: data),
          );
        },
      ),
    );

    final service = InventorySubmissionService(
      photoRepository: RequestPhotoRepository(client),
      inventoryRepository: InventoryRepository(client),
    );
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: client,
        child: BlocProvider.value(
          value: auth,
          child: MaterialApp(
            builder: (context, child) =>
                Directionality(textDirection: TextDirection.rtl, child: child!),
            home: InventoryReviewScreen(
              draft: draft,
              mosque: mosque,
              entries: [InventoryEntry(id: 1, item: item)],
              onConfirm: () => service.submit(draft: draft, itemPhotos: [[]]),
            ),
          ),
        ),
      ),
    );

    final submit = find.text('إرسال التوثيق');
    await tester.scrollUntilVisible(submit, 160);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('تم إرسال التوثيق بنجاح'), findsOneWidget);

    final history = find.text('عرض سجل توثيقاتي');
    await tester.scrollUntilVisible(history, 160);
    await tester.tap(history);
    await tester.pumpAndSettle();
    expect(find.text('سجل توثيقاتي'), findsOneWidget);

    await tester.tap(find.text('مصابيح'));
    await tester.pumpAndSettle();
    expect(find.text('توثيق رقم #501'), findsOneWidget);
    expect(find.text('السليم: 8'), findsOneWidget);
    expect(find.text(item.notes), findsOneWidget);
    expect(calls, [
      'POST ${ApiEndpoints.inventory}',
      'GET ${ApiEndpoints.inventory}',
      'GET ${ApiEndpoints.inventory}/501',
    ]);
  });
}
