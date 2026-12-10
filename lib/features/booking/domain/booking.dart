import '../../../core/network/json_utils.dart';
import '../../catalog/domain/service_type.dart';
import '../../slot/domain/slot.dart';
import '../../vehicle/domain/vehicle.dart';
import 'booking_status.dart';
import 'booking_status_log.dart';

class Booking {
  const Booking({
    required this.id,
    required this.code,
    required this.status,
    this.userId,
    this.vehicleId,
    this.serviceTypeId,
    this.slotId,
    this.mechanicId,
    this.customerNote,
    this.odometerKm,
    this.cancelReason,
    this.createdAt,
    this.vehicle,
    this.serviceType,
    this.slot,
    this.statusLogs = const [],
    this.customerName,
    this.customerPhone,
    this.mechanicName,
  });

  final int id;

  /// Contoh: BK-20261112-003
  final String code;
  final BookingStatus status;
  final int? userId;
  final int? vehicleId;
  final int? serviceTypeId;
  final int? slotId;
  final int? mechanicId;
  final String? customerNote;
  final int? odometerKm;
  final String? cancelReason;
  final DateTime? createdAt;

  /// Objek terkait. Terisi hanya kalau server menyertakannya di respons.
  final Vehicle? vehicle;
  final ServiceType? serviceType;
  final Slot? slot;

  /// Riwayat perubahan status, dari lama ke baru. Server hanya mengirimnya
  /// pada GET /bookings/{id}.
  final List<BookingStatusLog> statusLogs;

  /// Hanya untuk admin dan mekanik. Nomor HP pelanggan hanya untuk admin.
  final String? customerName;
  final String? customerPhone;

  /// Null sampai ada mekanik yang menangani.
  final String? mechanicName;

  Booking copyWith({
    BookingStatus? status,
    String? cancelReason,
    Slot? slot,
    List<BookingStatusLog>? statusLogs,
  }) {
    return Booking(
      id: id,
      code: code,
      status: status ?? this.status,
      userId: userId,
      vehicleId: vehicleId,
      serviceTypeId: serviceTypeId,
      slotId: slotId,
      mechanicId: mechanicId,
      customerNote: customerNote,
      odometerKm: odometerKm,
      cancelReason: cancelReason ?? this.cancelReason,
      createdAt: createdAt,
      vehicle: vehicle,
      serviceType: serviceType,
      slot: slot ?? this.slot,
      statusLogs: statusLogs ?? this.statusLogs,
      customerName: customerName,
      customerPhone: customerPhone,
      mechanicName: mechanicName,
    );
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    final v = json['vehicle'];
    // Kontrak memakai kunci "service". "service_type" tetap diterima.
    final s = json['service'] ?? json['service_type'];
    final sl = json['slot'];
    final logs = json['status_logs'];
    final c = json['customer'];
    final m = json['mechanic'];

    final vehicle = v is Map ? Vehicle.fromJson(asJsonMap(v)) : null;
    final service = s is Map ? ServiceType.fromJson(asJsonMap(s)) : null;
    final slot = sl is Map ? Slot.fromJson(asJsonMap(sl)) : null;

    return Booking(
      id: asInt(json['id']),
      code: json['code'] as String,
      status: BookingStatus.fromApi(json['status'] as String),
      userId: asIntOrNull(json['user_id']) ??
          (c is Map ? asIntOrNull(c['id']) : null),
      vehicleId: asIntOrNull(json['vehicle_id']) ?? vehicle?.id,
      serviceTypeId: asIntOrNull(json['service_type_id']) ?? service?.id,
      slotId: asIntOrNull(json['slot_id']) ?? slot?.id,
      mechanicId: asIntOrNull(json['mechanic_id']) ??
          (m is Map ? asIntOrNull(m['id']) : null),
      customerNote: json['customer_note'] as String?,
      odometerKm: asIntOrNull(json['odometer_km']),
      cancelReason: json['cancel_reason'] as String?,
      createdAt: asDateOrNull(json['created_at']),
      vehicle: vehicle,
      serviceType: service,
      slot: slot,
      statusLogs: logs is List
          ? [
              for (final l in logs)
                if (l is Map) BookingStatusLog.fromJson(asJsonMap(l)),
            ]
          : const [],
      customerName: c is Map ? c['name'] as String? : null,
      customerPhone: c is Map ? c['phone'] as String? : null,
      mechanicName: m is Map ? m['name'] as String? : null,
    );
  }
}