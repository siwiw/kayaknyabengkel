import 'app_user.dart';
import 'auth_session.dart';
import 'register_input.dart';

abstract class AuthRepository {
  /// E01. Melempar AppException validation (422) bila data tidak valid,
  /// atau nomor HP dan email sudah terdaftar.
  Future<AppUser> register(RegisterInput input);

/// E02. [identifier] = nomor HP atau email.
/// Melempar AppException invalidCredentials (401)
/// bila akun atau password salah, tooManyRequests (429)
/// bila terlalu banyak percobaan.
  Future<AuthSession> login({
    required String identifier,
    required String password,
  });

  /// E03. Mencabut token di server.
  Future<void> logout();
}