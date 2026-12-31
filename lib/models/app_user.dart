enum UserRole { admin, customer, warehouseStaff }

enum AccountStatus { active, disabled }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.status = AccountStatus.active,
    this.registrationDate,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final AccountStatus status;
  final DateTime? registrationDate;
}
