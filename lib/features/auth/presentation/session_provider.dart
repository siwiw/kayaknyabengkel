import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/storage/user_storage.dart';
import '../domain/app_user.dart';
import '../domain/user_role.dart';

enum SessionStatus { restoring, signedOut, signedIn }

/// Keadaan sesi: sedang memeriksa sesi tersimpan, belum login, atau sudah login.
class SessionState {
  const SessionState._(this.status, this.user);

  const SessionState.restoring() : this._(SessionStatus.restoring, null);
  const SessionState.signedOut() : this._(SessionStatus.signedOut, null);
  const SessionState.signedIn(AppUser user)
      : this._(SessionStatus.signedIn, user);

  final SessionStatus status;
  final AppUser? user;

  UserRole? get role => user?.role;
}

class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    // Saat sesi habis (401), token sudah dihapus interceptor. Keluar otomatis.
    ref.listen<int>(sessionExpiredProvider, (previous, next) {
      _clearLocal();
      state = const SessionState.signedOut();
    });

    // Periksa sesi tersimpan setelah build selesai.
    Future<void>.microtask(_restore);
    return const SessionState.restoring();
  }

  Future<void> _clearLocal() async {
    try {
      await ref.read(tokenStorageProvider).clear();
      await ref.read(userStorageProvider).clear();
    } catch (_) {
      // Penyimpanan tidak bisa dihapus: abaikan, sesi di memori tetap berakhir.
    }
  }

  Future<void> _restore() async {
    try {
      final token = await ref.read(tokenStorageProvider).read();
      final user = await ref.read(userStorageProvider).read();
      if (token != null && token.isNotEmpty && user != null) {
        state = SessionState.signedIn(user);
        return;
      }
    } catch (_) {
      // Penyimpanan rusak atau tidak terbaca: anggap belum login.
    }
    await _clearLocal();
    state = const SessionState.signedOut();
  }

  /// Login (E02). Melempar AppException bila gagal. Layar Login yang
  /// menampilkan pesannya.
  Future<void> signIn({
    required String identifier,
    required String password,
  }) async {
    final session = await ref
        .read(authRepositoryProvider)
        .login(identifier: identifier, password: password);

    await ref.read(tokenStorageProvider).save(session.token);
    await ref.read(userStorageProvider).save(session.user);
    state = SessionState.signedIn(session.user);
  }

  /// Keluar (E03). Kegagalan di server tidak menahan keluar di perangkat.
  Future<void> signOut() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {
      // Tetap keluar secara lokal.
    }
    await _clearLocal();
    state = const SessionState.signedOut();
  }
}

final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);