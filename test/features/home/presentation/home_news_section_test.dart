import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/features/home/presentation/widgets/association_logo.dart';
import 'package:mosque_care_app/features/home/presentation/widgets/home_news_section.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundles a high-resolution association logo', () async {
    final data = await rootBundle.load(AssociationLogo.asset);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final codec = await ui.instantiateImageCodec(bytes);
    addTearDown(codec.dispose);

    final frame = await codec.getNextFrame();
    addTearDown(frame.image.dispose);
    expect(frame.image.width, greaterThanOrEqualTo(1000));
  });

  testWidgets('keeps the news card readable in a narrow RTL layout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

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
        home: const Scaffold(body: HomeNewsSection()),
      ),
    );

    expect(find.text('أخبار الجمعية'), findsOneWidget);
    final logo = tester.widget<Image>(find.byType(Image));
    expect((logo.image as AssetImage).assetName, AssociationLogo.asset);
    expect(logo.fit, BoxFit.contain);
    expect(tester.takeException(), isNull);
  });
}
