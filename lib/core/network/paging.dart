import 'package:intl/intl.dart';

import 'dio_client.dart';
import 'json_utils.dart';

/// Tanggal untuk parameter query: YYYY-MM-DD.
String dateParam(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Mengambil SEMUA halaman dari endpoint berpagination (maks 100 per
/// halaman), supaya daftar tidak terpotong di halaman pertama.
Future<List<Map<String, dynamic>>> getAllPages(
  ApiClient api,
  String path, {
  Map<String, dynamic>? query,
  int perPage = 100,
}) async {
  final items = <Map<String, dynamic>>[];
  var page = 1;

  while (page <= 50) {
    final body = await api.get(
      path,
      query: {...?query, 'per_page': perPage, 'page': page},
    );

    for (final item in asJsonList(unwrapData(body))) {
      items.add(asJsonMap(item));
    }

    final meta = body is Map ? body['meta'] : null;
    final last = meta is Map ? (asIntOrNull(meta['last_page']) ?? 1) : 1;
    if (page >= last) break;
    page++;
  }

  return items;
}