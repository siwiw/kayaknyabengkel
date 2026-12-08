/// Pembaca JSON yang tahan terhadap angka yang dikirim sebagai teks.
int asInt(dynamic v) => v is num ? v.toInt() : int.parse('$v');

int? asIntOrNull(dynamic v) => v == null ? null : asInt(v);

DateTime? asDateOrNull(dynamic v) => v == null ? null : DateTime.tryParse('$v');

/// Banyak API Laravel membungkus isi respons dalam {"data": ...}.
/// Fungsi ini menerima kedua bentuk: dibungkus atau langsung.
dynamic unwrapData(dynamic body) {
  if (body is Map && body.containsKey('data')) return body['data'];
  return body;
}

Map<String, dynamic> asJsonMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  throw const FormatException('Respons server bukan objek JSON');
}

List<dynamic> asJsonList(dynamic v) {
  if (v is List) return v;
  throw const FormatException('Respons server bukan daftar');
}