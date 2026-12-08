enum ErrorType {
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  tooManyRequests,
  network,
  server,
  unknown,
}

class AppException implements Exception {
  AppException({
    required this.type,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final ErrorType type;
  final String message;
  final int? statusCode;

  /// Galat per kolom dari 422, contoh: {'plate_number': 'Sudah dipakai'}
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}