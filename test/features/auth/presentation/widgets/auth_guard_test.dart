import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/features/auth/domain/entities/auth_user.dart';
import 'package:mosque_care_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mosque_care_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mosque_care_app/features/auth/presentation/widgets/auth_guard.dart';

import 'package:mosque_care_app/features/auth/presentation/pages/profile_screen.dart';
import 'package:mosque_care_app/features/requests/presentation/pages/service_request_screen.dart';
import 'package:mosque_care_app/features/requests/presentation/pages/my_requests_screen.dart';
import 'package:mosque_care_app/features/inventory/presentation/pages/inventory_screen.dart';

class FakeAuthRepository implements AuthRepository {
  static const user = AuthUser(
    email: 'test@example.com',
    nicename: 'test_user',
    displayName: 'Test User',
  );

  @override
  Future<AuthUser> login({
    required String username,
    required String password,
  }) async {
    return user;
  }

  @override
  Future<AuthUser?> restoreSession() async {
    return null;
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> forgotPassword({required String userLogin}) async {}
}

void main() {
  late AuthCubit cubit;

  setUp(() {
    cubit = AuthCubit(FakeAuthRepository());
  });

  tearDown(() async {
    await cubit.close();
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: cubit,
        child: MaterialApp(home: screen),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('AuthGuard', () {
    testWidgets('visitor cannot build protected content', (tester) async {
      var buildCount = 0;

      await pumpScreen(
        tester,
        AuthGuard(
          builder: (_) {
            buildCount++;

            return const Scaffold(body: Text('Protected Content'));
          },
        ),
      );

      expect(buildCount, 0);

      expect(find.text('Protected Content'), findsNothing);

      expect(find.text('هذه الخدمة تتطلب تسجيل الدخول'), findsOneWidget);
    });

    testWidgets('authenticated user can view protected content', (
      tester,
    ) async {
      await cubit.login(username: 'test_user', password: 'test_password');

      await pumpScreen(
        tester,
        AuthGuard(
          builder: (_) => const Scaffold(body: Text('Protected Content')),
        ),
      );

      expect(find.text('Protected Content'), findsOneWidget);
    });

    testWidgets('session expiry removes protected content', (tester) async {
      await cubit.login(username: 'test_user', password: 'test_password');

      await pumpScreen(
        tester,
        AuthGuard(
          builder: (_) => const Scaffold(body: Text('Protected Content')),
        ),
      );

      cubit.handleSessionExpired();

      await tester.pumpAndSettle();

      expect(find.text('Protected Content'), findsNothing);

      expect(find.text('هذه الخدمة تتطلب تسجيل الدخول'), findsOneWidget);
    });

    testWidgets('logout removes protected content', (tester) async {
      await cubit.login(username: 'test_user', password: 'test_password');

      await pumpScreen(
        tester,
        AuthGuard(
          builder: (_) => const Scaffold(body: Text('Protected Content')),
        ),
      );

      await cubit.logout();

      await tester.pumpAndSettle();

      expect(find.text('Protected Content'), findsNothing);
    });
  });

  group('Direct protected screen access', () {
    final screens = <String, Widget>{
      'Profile': const ProfileScreen(),
      'Service Request': const ServiceRequestScreen(),
      'My Requests': const MyRequestsScreen(),
      'Inventory': const InventoryScreen(),
    };

    for (final entry in screens.entries) {
      testWidgets('visitor cannot open ${entry.key} directly', (tester) async {
        await pumpScreen(tester, entry.value);

        expect(find.text('هذه الخدمة تتطلب تسجيل الدخول'), findsOneWidget);

        expect(tester.takeException(), isNull);
      });
    }
  });
}
