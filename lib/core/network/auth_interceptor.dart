import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

/// Menempelkan token ke setiap request.
/// Saat 401 dari endpoint selain login, token dihapus dan
/// [onUnauthorized] dipanggil (dipakai untuk auto-logout).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.tokenStorage,
    required this.onUnauthorized,
  });

  final TokenStorage tokenStorage;
  final void Function() onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenStorage.read();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Accept'] = 'application/json';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isLogin = err.requestOptions.path.contains('/auth/login');
    if (err.response?.statusCode == 401 && !isLogin) {
      await tokenStorage.clear();
      onUnauthorized();
    }
    handler.next(err);
  }
}