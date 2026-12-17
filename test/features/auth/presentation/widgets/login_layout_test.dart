import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/core/theme/khadem_theme.dart';
import 'package:mosque_care_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mosque_care_app/login_screen.dart';
import 'package:mosque_care_app/main.dart';
import 'package:mosque_care_app/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_guard_test.dart' show FakeAuthRepository;

void main() {
  testWidgets('Khadem applies Arabic Material localization', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RiwaqApp(preferences: preferences));

    final context = tester.element(find.byType(SplashScreen));
    expect(Localizations.localeOf(context), const Locale('ar'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'الإلغاء');
  });

  for (final size in [
    const Size(320, 568),
    const Size(568, 320),
    const Size(768, 1024),
    const Size(1024, 768),
  ]) {
    testWidgets('Login scrolls at $size with large Arabic text', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final auth = AuthCubit(FakeAuthRepository());
      addTearDown(auth.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: auth,
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: KhademTheme.light,
            home: const LoginScreen(),
          ),
        ),
      );

      final signIn = find.widgetWithText(FilledButton, 'تسجيل الدخول');
      await tester.ensureVisible(signIn);
      await tester.tap(signIn);
      await tester.pump();
      expect(
        find.text('من فضلك أدخل اسم المستخدم وكلمة المرور'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
