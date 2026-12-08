import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/domain/app_user.dart';

/// Menyimpan data pengguna yang sedang login di penyimpanan aman perangkat,
/// supaya sesi bisa dipulihkan saat aplikasi dibuka lagi.
class UserStorage {
  UserStorage(this._storage);

  final FlutterSecureStorage _storage;
  static const _key = 'auth_user';

  Future<AppUser?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(AppUser user) =>
      _storage.write(key: _key, value: jsonEncode(user.toJson()));

  Future<void> clear() => _storage.delete(key: _key);
}

final userStorageProvider = Provider<UserStorage>((ref) {
  return UserStorage(const FlutterSecureStorage());
});