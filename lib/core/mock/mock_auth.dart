import '../../features/auth/domain/app_user.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/auth_session.dart';
import '../../features/auth/domain/register_input.dart';
import '../../features/auth/domain/user_role.dart';
import '../error/app_exception.dart';

class _Account {
  _Account(this.user, this.password);

  final AppUser user;
  final String password;
}

/// Autentikasi palsu untuk pengembangan. Menyimpan akun di memori.
/// Dibuang saat repository API sudah siap.
class MockAuth implements AuthRepository {
  static const _latency = Duration(milliseconds: 500);
  static const _maxFailures = 5;

  final List<_Account> _accounts = [
    _Account(
      const AppUser(
        id: 7,
        name: 'Budi',
        role: UserRole.pelanggan,
        phone: '081234567890',
        email: 'budi@contoh.com',
      ),
      'rahasia123',
    ),
    _Account(
      const AppUser(
        id: 1,
        name: 'Admin Bengkel',
        role: UserRole.admin,
        phone: '081200000001',
        email: 'admin@kayaknya.test',
      ),
      'rahasia123',
    ),
    _Account(
      const AppUser(
        id: 2,
        name: 'Joko',
        role: UserRole.mekanik,
        phone: '081200000002',
        email: 'mekanik@kayaknya.test',
      ),
      'rahasia123',
    ),
  ];

  int _nextId = 100;

  /// Waktu percobaan login yang gagal (untuk meniru batas 5 kali per menit).
  final List<DateTime> _failures = [];

  /// Bentuk baku nomor HP: 08xxxxxxxxxx (+62 dan 62 diubah ke 0).
  static String normalizePhone(String raw) {
    var d = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (d.startsWith('+62')) {
      d = '0${d.substring(3)}';
    } else if (d.startsWith('62')) {
      d = '0${d.substring(2)}';
    }
    return d;
  }

  static bool _validPhone(String normalized) =>
      RegExp(r'^08[0-9]{8,12}$').hasMatch(normalized);

  static bool _validEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

  _Account? _find(String identifier) {
    final id = identifier.trim();

    if (id.contains('@')) {
      final email = id.toLowerCase();
      for (final a in _accounts) {
        if (a.user.email == email) return a;
      }
      return null;
    }

    final phone = normalizePhone(id);
    for (final a in _accounts) {
      if (a.user.phone == phone) return a;
    }
    return null;
  }

  @override
  Future<AppUser> register(RegisterInput input) async {
    await Future<void>.delayed(_latency);

    final errors = <String, String>{};

    final name = input.name.trim();
    if (name.isEmpty) errors['name'] = 'Nama wajib diisi';

    final phone = normalizePhone(input.phone);
    if (phone.isEmpty) {
      errors['phone'] = 'Nomor HP wajib diisi';
    } else if (!_validPhone(phone)) {
      errors['phone'] = 'Nomor HP tidak valid';
    } else if (_accounts.any((a) => a.user.phone == phone)) {
      errors['phone'] = 'Nomor HP sudah terdaftar';
    }

    final email = input.email?.trim().toLowerCase();
    if (email != null && email.isNotEmpty) {
      if (!_validEmail(email)) {
        errors['email'] = 'Email tidak valid';
      } else if (_accounts.any((a) => a.user.email == email)) {
        errors['email'] = 'Email sudah terdaftar';
      }
    }

    if (input.password.length < 8) {
      errors['password'] = 'Password minimal 8 karakter';
    }

    if (errors.isNotEmpty) {
      throw AppException(
        type: ErrorType.validation,
        message: errors.values.first,
        statusCode: 422,
        fieldErrors: errors,
      );
    }

    final user = AppUser(
      id: _nextId++,
      name: name,
      role: UserRole.pelanggan,
      phone: phone,
      email: (email == null || email.isEmpty) ? null : email,
    );
    _accounts.add(_Account(user, input.password));
    return user;
  }

  @override
  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);

    // Meniru throttle server: 5 kali gagal dalam semenit, lalu 429.
    final now = DateTime.now();
    _failures.removeWhere((t) => now.difference(t) > const Duration(minutes: 1));
    if (_failures.length >= _maxFailures) {
      throw AppException(
        type: ErrorType.tooManyRequests,
        message: 'Terlalu banyak percobaan login. Coba lagi dalam satu menit.',
        statusCode: 429,
      );
    }

    final account = _find(identifier);
    if (account == null || account.password != password) {
      _failures.add(now);
      // Pesan sengaja umum agar tidak membocorkan nomor HP atau email
      // yang terdaftar (Bagian 5.1).
      throw AppException(
        type: ErrorType.unauthorized,
        message: 'Nomor HP/email atau password salah',
        statusCode: 401,
      );
    }

    _failures.clear();
    return AuthSession(
      token: 'mock-token-${account.user.id}-${now.millisecondsSinceEpoch}',
      user: account.user,
    );
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(_latency);
  }
}