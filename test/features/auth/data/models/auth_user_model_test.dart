import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_care_app/features/auth/data/models/auth_user_model.dart';

void main() {
  group('AuthUserModel', () {
    test('parses current account data', () {
      final user = AuthUserModel.fromJson({
        'id': 3,
        'email': 'test@example.com',
        'name': 'مشرف تجريبي',
        'roles': ['mosque_supervisor'],
        'role_label': 'مشرف مسجد',
        'phone': '0500000000',
        'profile_url': 'https://example.com/profile',
      });

      expect(user.id, 3);
      expect(user.fullName, 'مشرف تجريبي');
      expect(user.email, 'test@example.com');
      expect(user.phone, '0500000000');
      expect(user.roleLabel, 'مشرف مسجد');
      expect(user.isSupervisor, isTrue);
      expect(user.isAdmin, isFalse);
      expect(user.profileUrl, 'https://example.com/profile');
    });

    test('supports nested user response', () {
      final user = AuthUserModel.fromJson({
        'user': {
          'id': '5',
          'display_name': 'Test User',
          'roles': ['administrator'],
        },
      });

      expect(user.id, 5);
      expect(user.displayName, 'Test User');
      expect(user.isAdmin, isTrue);
    });

    test('handles missing optional fields', () {
      final user = AuthUserModel.fromJson({'id': 3, 'name': 'Test User'});

      expect(user.phone, isEmpty);
      expect(user.email, isEmpty);
      expect(user.roles, isEmpty);
      expect(user.profileUrl, isEmpty);
    });

    test('removes invalid and duplicate roles', () {
      final user = AuthUserModel.fromJson({
        'id': 3,
        'roles': ['mosque_supervisor', 'mosque_supervisor', '', null, 123],
      });

      expect(user.roles, ['mosque_supervisor']);
    });

    test('rejects invalid account response', () {
      expect(
        () => AuthUserModel.fromJson({'success': true}),
        throwsFormatException,
      );
    });

    test('uses available identity as fallback name', () {
      final user = AuthUserModel.fromJson({'id': 3, 'username': 'test_user'});

      expect(user.fullName, 'test_user');
    });

    test('rejects empty identity and invalid id', () {
      expect(
        () => AuthUserModel.fromJson({
          'id': 0,
          'name': '',
          'roles': ['administrator'],
        }),
        throwsFormatException,
      );
    });
  });
}
