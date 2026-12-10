import 'app_user.dart';

/// Hasil login yang berhasil (E02): token dan data pengguna.
class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AppUser user;

/// Membaca token dan data pengguna dari respons login E02.
  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        token: json['token'] as String,
        user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
      );
}