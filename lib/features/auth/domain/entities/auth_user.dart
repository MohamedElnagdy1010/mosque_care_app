class AuthUser {
  const AuthUser({
    required this.email,
    required this.nicename,
    required this.displayName,
    this.id,
    this.roles = const [],
    this.roleLabel = '',
    this.phone = '',
    this.profileUrl = '',
  });

  final int? id;
  final String email;
  final String nicename;
  final String displayName;
  final List<String> roles;
  final String roleLabel;
  final String phone;
  final String profileUrl;

  bool get isAdmin => roles.contains('administrator');

  bool get isSupervisor => roles.contains('mosque_supervisor');

  String get fullName {
    if (displayName.trim().isNotEmpty) {
      return displayName;
    }

    if (nicename.trim().isNotEmpty) {
      return nicename;
    }

    return email;
  }
}
