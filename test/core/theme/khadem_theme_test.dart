import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:mosque_care_app/core/theme/khadem_theme.dart';
import 'package:mosque_care_app/features/home/presentation/widgets/home_bottom_nav_bar.dart';

void main() {
  test('brand controls use readable foreground and background pairs', () {
    final scheme = KhademTheme.light.colorScheme;

    double contrast(Color first, Color second) {
      final luminance = [first.computeLuminance(), second.computeLuminance()]
        ..sort();
      return (luminance.last + .05) / (luminance.first + .05);
    }

    expect(
      contrast(scheme.onPrimary, scheme.primary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(scheme.onTertiary, scheme.tertiary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(KhademColors.muted, KhademColors.background),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('bottom bar honors reduced motion and remains usable in RTL', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: KhademTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(1.5),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        ),
        home: Scaffold(
          bottomNavigationBar: HomeBottomNavBar(
            currentIndex: 0,
            onItemSelected: (index) => selected = index,
          ),
        ),
      ),
    );

    final indicators = tester.widgetList<AnimatedContainer>(
      find.descendant(
        of: find.byType(HomeBottomNavBar),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect(indicators, hasLength(5));
    expect(indicators.every((item) => item.duration == Duration.zero), isTrue);
    await tester.tap(find.text('تبرع'));
    expect(selected, 2);
    expect(tester.takeException(), isNull);
  });
}
