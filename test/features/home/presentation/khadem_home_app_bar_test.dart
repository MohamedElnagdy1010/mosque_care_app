import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/features/home/presentation/widgets/home_app_bar.dart';

void main() {
  testWidgets('shows the name and account button on a narrow iPhone layout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    var openedProfile = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        ),
        home: Scaffold(
          drawer: const Drawer(),
          appBar: HomeAppbar(onProfilePressed: () => openedProfile = true),
        ),
      ),
    );
    expect(find.text('خادم'), findsOneWidget);
    await tester.tap(find.byTooltip('حسابي'));
    expect(openedProfile, isTrue);
    expect(tester.takeException(), isNull);
  });
}
