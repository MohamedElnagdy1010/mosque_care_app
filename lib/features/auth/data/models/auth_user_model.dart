import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.email,
    required super.nicename,
    required super.displayName,
    super.id,
    super.roles,
    super.roleLabel,
    super.phone,
    super.profileUrl,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    final data = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : json;

    String readString(List<String> keys) {
      for (final key in keys) {
        final value = data[key];

        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }

      return '';
    }

    final rawId = data['id'] ?? data['user_id'];

    final parsedId = int.tryParse(rawId?.toString() ?? '');

    final id = parsedId != null && parsedId > 0 ? parsedId : null;

    final email = readString(['email', 'user_email']);

    final nicename = readString([
      'nicename',
      'user_nicename',
      'username',
      'name',
    ]);

    final displayName = readString([
      'display_name',
      'displayName',
      'user_display_name',
      'name',
    ]);

    if (id == null &&
        email.isEmpty &&
        nicename.isEmpty &&
        displayName.isEmpty) {
      throw const FormatException('صيغة بيانات الحساب غير متوقعة.');
    }

    final rawRoles = data['roles'];

    final roles = rawRoles is List
        ? rawRoles
              .whereType<String>()
              .map((role) => role.trim())
              .where((role) => role.isNotEmpty)
              .toSet()
              .toList()
        : <String>[];

    return AuthUserModel(
      id: id,
      email: email,
      nicename: nicename,
      displayName: displayName,
      roles: List.unmodifiable(roles),
      roleLabel: readString(['role_label']),
      phone: readString(['phone', 'billing_phone']),
      profileUrl: readString(['profile_url']),
    );
  }
}
