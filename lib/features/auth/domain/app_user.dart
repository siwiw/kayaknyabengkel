import '../../../core/network/json_utils.dart';
import 'user_role.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    this.phone,
    this.email,
  });

  final int id;
  final String name;
  final UserRole role;
  final String? phone;
  final String? email;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String;
    return AppUser(
      id: asInt(json['id']),
      name: json['name'] as String,
      role: UserRole.values.firstWhere(
        (r) => r.name == roleName,
        orElse: () => throw FormatException('Peran tidak dikenal: $roleName'),
      ),
      phone: json['phone'] as String?,
      email: json['email'] as String?,
    );
  }

  /// Dipakai untuk menyimpan data pengguna di perangkat.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role.name,
        'phone': phone,
        'email': email,
      };
}