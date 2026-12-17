import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/core/network/api_client.dart';
import 'package:mosque_care_app/core/network/api_endpoints.dart';
import 'package:mosque_care_app/core/storage/token_storage.dart';
import 'package:mosque_care_app/features/home/presentation/widgets/impact_detailed_stats_section.dart';

void main() {
  testWidgets('charts every API page and refreshes the current counts', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 620);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final requestedPages = <int>[];
    var refreshed = false;
    var failLastPage = false;
    final api = ApiClient(TokenStorage());
    api.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, ApiEndpoints.needs);
          final page = options.queryParameters['page'] as int;
          requestedPages.add(page);
          if (page == 2 && failLastPage) {
            handler.reject(DioException(requestOptions: options));
            return;
          }
          final items = switch (page) {
            1 => [
              _need(1, 'maintenance', 'electrical', 'under_review'),
              _need(2, 'cleaning', '', 'in_progress'),
            ],
            _ => [
              _need(1, 'maintenance', 'electrical', 'under_review'),
              _need(
                3,
                'maintenance',
                'electrical',
                refreshed ? 'in_progress' : 'completed',
              ),
              _need(4, 'future-category', '', 'future-status'),
            ],
          };
          handler.resolve(
            Response(
              requestOptions: options,
              data: {'page': page, 'total_pages': 2, 'items': items},
            ),
          );
        },
      ),
    );

    await tester.pumpWidget(
      RepositoryProvider<ApiClient>.value(
        value: api,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.25)),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            ),
          ),
          home: const Scaffold(
            body: SingleChildScrollView(child: ImpactDetailedStatsSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(requestedPages, [1, 2]);
    expect(find.text('4 احتياج منشور'), findsOneWidget);
    expect(find.text('مكتملة 1'), findsOneWidget);
    expect(find.text('تصنيفات أخرى'), findsOneWidget);
    expect(find.text('حالات أخرى 1'), findsOneWidget);

    failLastPage = true;
    await tester.tap(find.byTooltip('تحديث إحصائيات الاحتياجات'));
    await tester.pumpAndSettle();
    expect(
      find.text('تعذر التحديث. الأرقام المعروضة من آخر تحميل ناجح.'),
      findsOneWidget,
    );
    expect(find.text('4 احتياج منشور'), findsOneWidget);

    failLastPage = false;
    refreshed = true;
    await tester.tap(find.byTooltip('تحديث إحصائيات الاحتياجات'));
    await tester.pumpAndSettle();
    expect(find.text('مكتملة 0'), findsOneWidget);
    expect(find.text('قيد التنفيذ 2'), findsOneWidget);
    expect(requestedPages, [1, 2, 1, 2, 1, 2]);
    expect(tester.takeException(), isNull);
  });
}

Map<String, dynamic> _need(
  int id,
  String category,
  String group,
  String status,
) => {
  'id': id,
  'mosque_id': 10,
  'category': category,
  'group': group,
  'status': status,
};
