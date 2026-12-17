import '../../../home/presentation/models/user_role.dart';

class MosquePermissions {
  const MosquePermissions._();

  static bool canViewOperationalDetails(UserRole role) {
    return true;
  }

  static bool canViewNeedDetails(UserRole role) {
    return role == UserRole.authenticatedUser;
  }

  static bool canViewMosque({
    required UserRole role,
    required String mosqueId,
    String? assignedMosqueId,
  }) {
    return true;
  }
}
