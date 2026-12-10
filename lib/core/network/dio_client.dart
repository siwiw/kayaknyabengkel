import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import '../error/error_mapper.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

/// Angkanya naik setiap kali sesi habis (401).
/// Akan dihubungkan ke logout otomatis saat fitur Auth dibuat.
class SessionExpiredNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void trigger() => state++;
}

final sessionExpiredProvider =
    NotifierProvider<SessionExpiredNotifier, int>(SessionExpiredNotifier.new);

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      contentType: 'application/json',
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      tokenStorage: ref.read(tokenStorageProvider),
      onUnauthorized: () =>
          ref.read(sessionExpiredProvider.notifier).trigger(),
    ),
  );

  return dio;
});

/// Pembungkus agar repository selalu menerima [AppException],
/// bukan DioException.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _run(() => _dio.get(path, queryParameters: query));

  Future<dynamic> post(String path, {Object? data}) =>
      _run(() => _dio.post(path, data: data));

  Future<dynamic> put(String path, {Object? data}) =>
      _run(() => _dio.put(path, data: data));

  Future<dynamic> patch(String path, {Object? data}) =>
      _run(() => _dio.patch(path, data: data));

  Future<dynamic> _run(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();

      print('REQUEST URL: ${response.requestOptions.uri}');
      print('RESPONSE DATA: ${response.data}');

return response.data;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});