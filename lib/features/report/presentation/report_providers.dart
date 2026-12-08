import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../booking/presentation/staff_providers.dart';
import '../domain/daily_report.dart';

/// Tanggal rekap yang sedang dibuka. Awalnya hari ini.
class ReportDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void setDate(DateTime d) => state = DateTime(d.year, d.month, d.day);
}

final reportDateProvider =
    NotifierProvider<ReportDateNotifier, DateTime>(ReportDateNotifier.new);

/// Rekap pada tanggal yang dipilih (E17).
final dailyReportProvider = FutureProvider.autoDispose<DailyReport>((ref) {
  final date = ref.watch(reportDateProvider);

  // Hitung ulang otomatis saat data booking berubah (misalnya admin
  // mengubah status di tab Hari Ini).
  ref.watch(staffTodayProvider);

  return ref.watch(reportRepositoryProvider).getDailyReport(date);
});