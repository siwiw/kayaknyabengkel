import 'app_user.dart';

/// Hasil login yang berhasil (E02): token dan data pengguna.
class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AppUser user;

  /// Bentuk JSON ini tebakan terbaik dari dokumen ("token login dan data
  /// pengguna"). Sesuaikan setelah ada contoh respons E02 yang asli.
  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        token: json['token'] as String,
        user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
      );
}