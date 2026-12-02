import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/features/requests/domain/entities/new_mosque_draft.dart';
import 'package:mosque_care_app/features/requests/presentation/widgets/new_mosque_form.dart';

void main() {
  const existingDraft = NewMosqueDraft(
    name: 'مسجد تجريبي',
    type: 'مسجد',
    district: 'طويق',
    latitude: 24.4686,
    longitude: 46.2736,
    imamName: 'إمام المسجد',
    imamPhone: '0501234567',
    muezzinName: 'مؤذن المسجد',
    muezzinPhone: '0551234567',
  );

  Future<void> pumpForm(
    WidgetTester tester, {
    NewMosqueDraft? initialDraft,
    required ValueChanged<NewMosqueDraft> onSave,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NewMosqueForm(initialDraft: initialDraft, onSave: onSave),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    final button = find.text('حفظ البيانات ومتابعة الطلب');

    await tester.scrollUntilVisible(
      button,
      250,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(button);
    await tester.pumpAndSettle();

    expect(
      button.hitTestable(),
      findsOneWidget,
      reason: 'Save button must be visible and tappable.',
    );

    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  group('NewMosqueForm', () {
    testWidgets('does not save an empty form', (tester) async {
      NewMosqueDraft? saved;

      await pumpForm(tester, onSave: (draft) => saved = draft);

      await tapSave(tester);

      expect(saved, isNull);
    });

    testWidgets('restores saved mosque information', (tester) async {
      await pumpForm(tester, initialDraft: existingDraft, onSave: (_) {});

      expect(
        find.widgetWithText(TextField, existingDraft.name),
        findsOneWidget,
      );

      expect(
        find.widgetWithText(TextField, existingDraft.district),
        findsOneWidget,
      );
    });

    testWidgets('preserves all mosque data when saving', (tester) async {
      NewMosqueDraft? saved;

      await pumpForm(
        tester,
        initialDraft: existingDraft,
        onSave: (draft) => saved = draft,
      );

      await tapSave(tester);

      expect(saved, isNotNull);
      expect(saved!.name, existingDraft.name);
      expect(saved!.type, existingDraft.type);
      expect(saved!.district, existingDraft.district);

      expect(saved!.latitude, existingDraft.latitude);
      expect(saved!.longitude, existingDraft.longitude);

      expect(saved!.imamName, existingDraft.imamName);
      expect(saved!.imamPhone, existingDraft.imamPhone);

      expect(saved!.muezzinName, existingDraft.muezzinName);

      expect(saved!.muezzinPhone, existingDraft.muezzinPhone);
    });

    testWidgets('allows editing a saved mosque name', (tester) async {
      NewMosqueDraft? saved;

      await pumpForm(
        tester,
        initialDraft: existingDraft,
        onSave: (draft) => saved = draft,
      );

      await tester.enterText(
        find.widgetWithText(TextField, existingDraft.name),
        'مسجد جديد بعد التعديل',
      );

      await tapSave(tester);

      expect(saved, isNotNull);

      expect(saved!.name, 'مسجد جديد بعد التعديل');

      expect(saved!.district, existingDraft.district);

      expect(saved!.latitude, existingDraft.latitude);
    });
  });
}
