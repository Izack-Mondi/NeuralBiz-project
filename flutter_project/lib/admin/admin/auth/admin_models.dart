enum AdminRole {
  admin('Administrator'),
  superAdmin('Super administrator');

  const AdminRole(this.label);

  final String label;
}

class AdminUser {
  const AdminUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String id;
  final String email;
  final String displayName;
  final AdminRole role;

  bool get hasAdminAccess => true;
}

class AdminLoginPayload {
  const AdminLoginPayload({required this.accessToken, required this.admin});

  final String accessToken;
  final AdminUser admin;
}
