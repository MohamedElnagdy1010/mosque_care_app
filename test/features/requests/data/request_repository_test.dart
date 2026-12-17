import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/core/network/api_client.dart';
import 'package:mosque_care_app/core/storage/token_storage.dart';
import 'package:mosque_care_app/features/requests/data/repositories/request_repository.dart';
import 'package:mosque_care_app/features/requests/domain/entities/request_draft.dart';

class FakeTokenStorage extends TokenStorage {
  FakeTokenStorage(this.token);

  final String? token;

  @override
  Future<String?> readToken() async => token;
}

void main() {
  RequestDraft validDraft() {
    return const RequestDraft(
      supervisorName: 'محمد أحمد',
      supervisorPhone: '0501234567',
      supervisorRole: 'مشرف',
      mosqueId: 1486,
      needs: [
        RequestNeedDraft(
          catalogCategory: 'cleaning',
          itemKey: 'mosqueCleaning',
          priority: 'medium',
          notes: 'تنظيف المسجد',
        ),
      ],
    );
  }

  test('يرسل طلبًا صحيحًا ويعيد رقم الطلب', () async {
    final client = ApiClient(FakeTokenStorage('test-token'));

    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, 'khadim/v1/requests');
          expect(options.headers['Authorization'], 'Bearer test-token');

          final body = options.data as Map<String, dynamic>;

          expect(body['supervisor_name'], 'محمد أحمد');
          expect(body['mosque_id'], 1486);
          expect((body['needs'] as List).length, 1);
          expect(body['inventory'], isEmpty);

          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 201,
              data: {'id': 1508},
            ),
          );
        },
      ),
    );

    final repository = RequestRepository(client);

    final requestId = await repository.submitRequest(validDraft());

    expect(requestId, 1508);
  });

  test('يرفض طلبًا بدون احتياجات', () async {
    final client = ApiClient(FakeTokenStorage('test-token'));
    final repository = RequestRepository(client);

    const draft = RequestDraft(
      supervisorName: 'محمد أحمد',
      supervisorPhone: '0501234567',
      supervisorRole: 'مشرف',
      mosqueId: 1486,
      needs: [],
    );

    await expectLater(
      repository.submitRequest(draft),
      throwsA(isA<FormatException>()),
    );
  });

  test('يرفض استجابة لا تحتوي على رقم طلب صالح', () async {
    final client = ApiClient(FakeTokenStorage('test-token'));

    client.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(requestOptions: options, statusCode: 201, data: {'id': 0}),
          );
        },
      ),
    );

    final repository = RequestRepository(client);

    await expectLater(
      repository.submitRequest(validDraft()),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'reads the signed-in account’s latest requests for a single mosque',
    () async {
      final client = ApiClient(FakeTokenStorage('test-token'));
      final pagesRead = <int>[];
      Map<String, dynamic> request(int id, int mosque) => {
        'id': id,
        'mosque_id': mosque,
        'title': 'Request $id',
        'status': 'under_review',
        'created_at':
            '2026-12-0$id'
            'T10:00:00',
      };
      client.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.headers['Authorization'], 'Bearer test-token');
            final page = options.queryParameters['page'] as int;
            pagesRead.add(page);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'items': page == 1
                      ? [request(3, 1486), request(7, 700), request(2, 1486)]
                      : [request(8, 1486), request(3, 1486), request(1, 1486)],
                  'page': page,
                  'total': 25,
                },
              ),
            );
          },
        ),
      );

      final requests = await RequestRepository(client)
          .getRecentRequestsForMosque(1486);
      expect(pagesRead, [1, 2]);
      expect(requests.map((request) => request.id), [8, 3, 2]);
    },
  );

  test('يمنع إرسال الطلب بدون تسجيل دخول', () async {
    final client = ApiClient(FakeTokenStorage(null));
    final repository = RequestRepository(client);

    await expectLater(
      repository.submitRequest(validDraft()),
      throwsA(isA<DioException>()),
    );
  });
}
