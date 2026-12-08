import 'package:dio/dio.dart';

import 'app_exception.dart';

AppException mapDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return AppException(
        type: ErrorType.network,
        message: 'Koneksi bermasalah. Periksa internet Anda lalu coba lagi.',
      );
    default:
      break;
  }

  final status = e.response?.statusCode;
  final data = e.response?.data;
  final serverMessage = _readMessage(data);
  final fields = _readFieldErrors(data);

  switch (status) {
    case 401:
      return AppException(
        type: ErrorType.unauthorized,
        message: serverMessage ?? 'Sesi berakhir. Silakan login lagi.',
        statusCode: status,
      );
    case 403:
      return AppException(
        type: ErrorType.forbidden,
        message: serverMessage ?? 'Anda tidak punya akses.',
        statusCode: status,
      );
    case 404:
      return AppException(
        type: ErrorType.notFound,
        message: serverMessage ?? 'Data tidak ditemukan.',
        statusCode: status,
      );
    case 409:
      return AppException(
        type: ErrorType.conflict,
        message: serverMessage ?? 'Permintaan tidak dapat diproses.',
        statusCode: status,
      );
    case 422:
      return AppException(
        type: ErrorType.validation,
        message: serverMessage ?? 'Data yang dikirim tidak valid.',
        statusCode: status,
        fieldErrors: fields,
      );
    case 429:
      return AppException(
        type: ErrorType.tooManyRequests,
        message: serverMessage ??
            'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.',
        statusCode: status,
      );
  }

  if (status != null && status >= 500) {
    return AppException(
      type: ErrorType.server,
      message: 'Server sedang bermasalah. Coba lagi nanti.',
      statusCode: status,
    );
  }

  return AppException(
    type: ErrorType.unknown,
    message: 'Terjadi kesalahan. Coba lagi.',
    statusCode: status,
  );
}

/// Format galat server belum final. Fungsi ini menerima bentuk umum Laravel
/// ({"message": "...", "errors": {"field": ["..."]}}).
/// Sesuaikan setelah format disepakati dengan backend.
String? _readMessage(dynamic data) {
  if (data is Map) {
    final m = data['message'];
    if (m is String && m.isNotEmpty) return m;
  }
  return null;
}

Map<String, String> _readFieldErrors(dynamic data) {
  final result = <String, String>{};
  if (data is Map && data['errors'] is Map) {
    (data['errors'] as Map).forEach((key, value) {
      if (value is List && value.isNotEmpty) {
        result['$key'] = '${value.first}';
      } else if (value is String) {
        result['$key'] = value;
      }
    });
  }
  return result;
}