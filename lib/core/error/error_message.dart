import 'app_exception.dart';

/// Teks galat yang aman ditampilkan ke pengguna.
String errorMessage(Object error) =>
    error is AppException ? error.message : 'Terjadi kesalahan. Coba lagi.';