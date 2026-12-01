import 'package:flutter_test/flutter_test.dart';

import 'package:mosque_care_app/features/home/presentation/models/user_role.dart';
import 'package:mosque_care_app/features/mosques/presentation/models/mosque_permissions.dart';

void main() {
  group('Mosque Permissions', () {
    test('visitor can view public mosque information', () {
      expect(
        MosquePermissions.canViewMosque(role: UserRole.visitor, mosqueId: '1'),
        isTrue,
      );
    });

    test('authenticated user can view mosque information', () {
      expect(
        MosquePermissions.canViewMosque(
          role: UserRole.authenticatedUser,
          mosqueId: '1',
        ),
        isTrue,
      );
    });

    test('visitor can view public operational summary', () {
      expect(
        MosquePermissions.canViewOperationalDetails(UserRole.visitor),
        isTrue,
      );
    });

    test('authenticated user can view operational summary', () {
      expect(
        MosquePermissions.canViewOperationalDetails(UserRole.authenticatedUser),
        isTrue,
      );
    });

    test('visitor cannot view detailed mosque needs', () {
      expect(MosquePermissions.canViewNeedDetails(UserRole.visitor), isFalse);
    });

    test('authenticated user can view detailed mosque needs', () {
      expect(
        MosquePermissions.canViewNeedDetails(UserRole.authenticatedUser),
        isTrue,
      );
    });
  });
}
