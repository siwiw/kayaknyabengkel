import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Memuat ulang provider ini secara berkala selama masih dipakai layar,
/// supaya perubahan dari perangkat lain ikut tampil. Berhenti otomatis
/// saat layar ditutup. Untuk yang benar-benar instan dibutuhkan push (FCM).
void autoRefresh(Ref ref, {Duration every = const Duration(seconds: 30)}) {
  final timer = Timer.periodic(every, (_) => ref.invalidateSelf());
  ref.onDispose(timer.cancel);
}