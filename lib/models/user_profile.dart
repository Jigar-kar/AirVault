enum UserRole {
  admin('admin', 'Admin'),
  customer('customer', 'Customer'),
  warehouse('warehouse_staff', 'Warehouse Staff');

  const UserRole(this.key, this.label);
  final String key;
  final String label;
}

class UserProfile {
  const UserProfile(
    this.name,
    this.email,
    this.role, {
    this.status = "active",
    this.registeredAt,
  });
  final String status;
  final DateTime? registeredAt;
  final String name;
  final String email;
  final UserRole role;

  factory UserProfile.fromJson(Object? data) {
    if (data is Map) {
      final name = data['name'];
      final email = data['email'];
      final key = data['role'];
      final status = data['status'];
      final registeredAt = data['registeredAt'];
      if (name is String &&
          email is String &&
          key is String &&
          status is String &&
          registeredAt is DateTime &&
          name.trim().isNotEmpty &&
          email.trim().isNotEmpty &&
          status.trim().isNotEmpty) {
        for (final role in UserRole.values) {
          if (role.key == key) {
            return UserProfile(
              name.trim(),
              email.trim(),
              role,
              status: status,
              registeredAt: registeredAt,
            );
          }
        }
      }
    }
    throw const FormatException('Invalid account profile or role');
  }
}
