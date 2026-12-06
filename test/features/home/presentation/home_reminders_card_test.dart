import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/features/home/presentation/widgets/home_reminders.dart';
import 'package:mosque_care_app/features/home/presentation/widgets/home_reminders_card.dart';

Widget _screen(Widget content, {bool reduceMotion = false}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: reduceMotion,
      textScaler: const TextScaler.linear(1.5),
    ),
    child: Directionality(textDirection: TextDirection.rtl, child: child!),
  ),
  home: Scaffold(body: content),
);

void main() {
  testWidgets('rotates only when the reminder card is visible and playing', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _screen(
        SingleChildScrollView(
          controller: controller,
          child: const Column(
            children: [
              SizedBox(height: 1000),
              HomeRemindersCard(),
              SizedBox(height: 600),
            ],
          ),
        ),
      ),
    );

    final first = homeReminders.first;
    await tester.pump(first.readingTime + const Duration(seconds: 1));
    expect(find.text(first.text), findsOneWidget);
    controller.jumpTo(960);
    await tester.pump();
    await tester.pump(first.readingTime);
    await tester.pumpAndSettle();
    expect(find.text(homeReminders[1].text), findsOneWidget);

    await tester.tap(find.byTooltip('إيقاف التذكيرات'));
    await tester.pump(
      homeReminders[1].readingTime + const Duration(seconds: 1),
    );
    expect(find.text(homeReminders[1].text), findsOneWidget);
    await tester.tap(find.byTooltip('التذكير السابق'));
    await tester.pumpAndSettle();
    expect(find.text(first.text), findsOneWidget);
  });

  testWidgets(
    'supports manual navigation with larger text and reduced motion',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        _screen(
          const SingleChildScrollView(child: HomeRemindersCard()),
          reduceMotion: true,
        ),
      );

      expect(find.byTooltip('إيقاف التذكيرات'), findsNothing);
      await tester.pump(
        homeReminders.first.readingTime + const Duration(seconds: 1),
      );
      expect(find.text(homeReminders.first.text), findsOneWidget);
      final card = find.byType(HomeRemindersCard);
      final initialHeight = tester.getSize(card).height;
      for (final reminder in homeReminders.skip(1)) {
        await tester.tap(find.byTooltip('التذكير التالي'));
        await tester.pumpAndSettle();
        expect(find.text(reminder.text), findsOneWidget);
        expect(tester.getSize(card).height, initialHeight);
      }
      expect(tester.takeException(), isNull);
    },
  );
}
