import '../../../core/network/json_utils.dart';
import '../../catalog/domain/service_type.dart';

class ServiceHistory {
  const ServiceHistory({
    required this.id,
    this.bookingId,
    this.vehicleId,
    this.serviceTypeId,
    this.serviceType,
    this.serviceDate,
    this.odometerKm,
    this.notes,
    this.nextDueDate,
    this.nextDueKm,
  });

  final int id;
  final int? bookingId;
  final int? vehicleId;
  final int? serviceTypeId;

  /// Terisi hanya kalau server menyertakannya di respons.
  final ServiceType? serviceType;
  final DateTime? serviceDate;
  final int? odometerKm;
  final String? notes;

  /// Jadwal servis berikutnya (dasar pengingat, KF-11).
  final DateTime? nextDueDate;
  final int? nextDueKm;

  factory ServiceHistory.fromJson(Map<String, dynamic> json) {
    final st = json['service_type'];
    return ServiceHistory(
      id: asInt(json['id']),
      bookingId: asIntOrNull(json['booking_id']),
      vehicleId: asIntOrNull(json['vehicle_id']),
      serviceTypeId: asIntOrNull(json['service_type_id']),
      serviceType: st is Map<String, dynamic> ? ServiceType.fromJson(st) : null,
      serviceDate: asDateOrNull(json['service_date']),
      odometerKm: asIntOrNull(json['odometer_km']),
      notes: json['notes'] as String?,
      nextDueDate: asDateOrNull(json['next_due_date']),
      nextDueKm: asIntOrNull(json['next_due_km']),
    );
  }
}