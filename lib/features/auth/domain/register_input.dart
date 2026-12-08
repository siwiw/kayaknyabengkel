/// Mengubah nomor HP ke bentuk 08xxxxxxxxxx (+62 dan 62 diubah ke 0).
/// Server hanya menerima bentuk 08...
String toLocalPhone(String raw) {
  var d = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  if (d.startsWith('+62')) {
    d = '0${d.substring(3)}';
  } else if (d.startsWith('62')) {
    d = '0${d.substring(2)}';
  }
  return d;
}

/// Data isian registrasi pelanggan, dikirim ke E01.
class RegisterInput {
  const RegisterInput({
    required this.name,
    required this.phone,
    required this.password,
    this.email,
  });

  final String name;
  final String phone;
  final String? email;
  final String password;

  Map<String, dynamic> toJson() {
    final mail = email?.trim();
    return {
      'name': name.trim(),
      'phone': toLocalPhone(phone),
      if (mail != null && mail.isNotEmpty) 'email': mail,
      'password': password,
    };
  }
}