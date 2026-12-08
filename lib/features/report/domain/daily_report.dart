import '../../../core/network/json_utils.dart';
import '../../booking/domain/booking_status.dart';

/// Jumlah booking untuk satu jenis servis.
class ServiceCount {
  const ServiceCount(this.name, this.count);

  final String name;
  final int count;
}

/// Rekap servis satu hari (KF-12, E17).
class DailyReport {
  const DailyReport({
    required this.date,
    required this.total,
    required this.byStatus,
    required this.byService,
    this.completedServices,
    this.cancelledCount,
    this.slotCapacity,
    this.slotUsed,
    this.utilizationPercent,
  });

  final DateTime date;
  final int total;
  final Map<BookingStatus, int> byStatus;

  /// Urut dari yang terbanyak.
  final List<ServiceCount> byService;

  /// Dari server (completed_services dan cancelled). Kalau kosong, dihitung
  /// dari [byStatus].
  final int? completedServices;
  final int? cancelledCount;

  /// Pemakaian slot (slots.capacity_units, used_units, utilization_percent).
  final int? slotCapacity;
  final int? slotUsed;
  final double? utilizationPercent;

  int countOf(BookingStatus s) => byStatus[s] ?? 0;

  /// Servis yang sudah selesai dikerjakan (termasuk yang sudah diambil).
  int get completed =>
      completedServices ??
      (countOf(BookingStatus.selesai) + countOf(BookingStatus.diambil));

  int get cancelled => cancelledCount ?? countOf(BookingStatus.dibatalkan);

  factory DailyReport.fromJson(Map<String, dynamic> json) {
    final status = <BookingStatus, int>{};
    final rawStatus = json['by_status'];
    if (rawStatus is Map) {
      rawStatus.forEach((key, value) {
        status[BookingStatus.fromApi('$key')] = asInt(value);
      });
    }

    final services = <ServiceCount>[];
    final rawServices = json['by_service'];
    if (rawServices is List) {
      for (final item in rawServices) {
        if (item is Map) {
          services.add(
            ServiceCount('${item['name']}', asInt(item['total'] ?? item['count'] ?? 0)),
          );
        }
      }
    }
    services.sort((a, b) => b.count.compareTo(a.count));

    final slots = json['slots'];
    final slotMap = slots is Map ? slots : null;
    final util = slotMap?['utilization_percent'];

    return DailyReport(
      date: DateTime.parse(json['date'] as String),
      total: asInt(json['total_bookings'] ?? json['total'] ?? 0),
      byStatus: status,
      byService: services,
      completedServices: asIntOrNull(json['completed_services']),
      cancelledCount: asIntOrNull(json['cancelled']),
      slotCapacity: slotMap == null ? null : asIntOrNull(slotMap['capacity_units']),
      slotUsed: slotMap == null ? null : asIntOrNull(slotMap['used_units']),
      utilizationPercent: util is num ? util.toDouble() : null,
    );
  }
}