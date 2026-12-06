import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/features/requests/domain/entities/new_mosque_draft.dart';
import 'package:mosque_care_app/features/requests/presentation/widgets/request_mosque_selector.dart';

void main() {
  const draft = NewMosqueDraft(
    name: 'مسجد تجريبي',
    type: 'مسجد',
    district: 'طويق',
  );

  Future<void> pumpSelector(
    WidgetTester tester, {
    NewMosqueDraft? newMosque,
    VoidCallback? onChooseExisting,
    VoidCallback? onAddNew,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RequestMosqueSelector(
            selectedMosque: null,
            newMosque: newMosque,
            onChooseExisting: onChooseExisting ?? () {},
            onAddNew: onAddNew ?? () {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('RequestMosqueSelector', () {
    testWidgets('shows both mosque selection options', (tester) async {
      await pumpSelector(tester);

      expect(find.text('اختيار مسجد مسجل'), findsOneWidget);

      expect(find.text('إضافة مسجد جديد'), findsOneWidget);
    });

    testWidgets('calls existing mosque selection callback', (tester) async {
      var calls = 0;

      await pumpSelector(tester, onChooseExisting: () => calls++);

      await tester.tap(find.text('اختيار مسجد مسجل'));

      await tester.pumpAndSettle();

      expect(calls, 1);
    });

    testWidgets('calls new mosque callback', (tester) async {
      var calls = 0;

      await pumpSelector(tester, onAddNew: () => calls++);

      await tester.tap(find.text('إضافة مسجد جديد'));

      await tester.pumpAndSettle();

      expect(calls, 1);
    });

    testWidgets('displays saved mosque information', (tester) async {
      await pumpSelector(tester, newMosque: draft);

      expect(find.text('مسجد تجريبي'), findsOneWidget);

      expect(find.textContaining('طويق'), findsWidgets);

      expect(find.text('مسجد جديد — يتطلب اعتماد الإدارة'), findsOneWidget);
    });

    testWidgets('allows editing saved mosque information', (tester) async {
      var calls = 0;

      await pumpSelector(tester, newMosque: draft, onAddNew: () => calls++);

      await tester.tap(find.text('تعديل بيانات المسجد الجديد'));

      await tester.pumpAndSettle();

      expect(calls, 1);
    });
  });
}
