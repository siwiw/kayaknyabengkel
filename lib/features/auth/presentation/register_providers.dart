import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../domain/app_user.dart';
import '../domain/register_input.dart';

/// Status registrasi (E01).
/// null = belum ada, data = akun terbentuk, error = AppException.
class RegisterNotifier extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async => null;

  Future<void> submit(RegisterInput input) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<AppUser?>(
      () => ref.read(authRepositoryProvider).register(input),
    );
  }

  void reset() => state = const AsyncData(null);
}

final registerProvider =
    AsyncNotifierProvider<RegisterNotifier, AppUser?>(RegisterNotifier.new);