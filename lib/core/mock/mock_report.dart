import '../../features/booking/domain/booking_status.dart';
import '../../features/booking/domain/staff_repository.dart';
import '../../features/report/domain/daily_report.dart';
import '../../features/report/domain/report_repository.dart';

/// Rekap palsu yang dihitung dari data booking mock admin dan mekanik,
/// jadi selalu konsisten dengan tab Hari Ini. Dibuang saat repository API
/// siap, karena di backend asli server yang menghitungnya.
class MockReport implements ReportRepository {
  MockReport(this._staff);

  final StaffRepository _staff;

  @override
  Future<DailyReport> getDailyReport(DateTime date) async {
    final bookings = await _staff.getBookingsByDate(date);

    final byStatus = <BookingStatus, int>{};
    final byService = <String, int>{};

    for (final b in bookings) {
      byStatus[b.status] = (byStatus[b.status] ?? 0) + 1;
      final name = b.serviceType?.name ?? 'Lainnya';
      byService[name] = (byService[name] ?? 0) + 1;
    }

    final services = [
      for (final e in byService.entries) ServiceCount(e.key, e.value),
    ]..sort((a, b) => b.count.compareTo(a.count));

    return DailyReport(
      date: DateTime(date.year, date.month, date.day),
      total: bookings.length,
      byStatus: byStatus,
      byService: services,
    );
  }
}