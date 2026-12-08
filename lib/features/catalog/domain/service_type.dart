import '../../../core/network/json_utils.dart';

class ServiceType {
  const ServiceType({
    required this.id,
    required this.name,
    this.slotUnits = 1,
    this.durationMinutes,
    this.intervalDays,
    this.intervalKm,
    this.isActive = true,
  });

  final int id;
  final String name;

  /// Kebutuhan unit kuota slot.
  final int slotUnits;
  final int? durationMinutes;

  /// Interval servis berkala (dasar pengingat, KF-11).
  final int? intervalDays;
  final int? intervalKm;
  final bool isActive;

  factory ServiceType.fromJson(Map<String, dynamic> json) => ServiceType(
        id: asInt(json['id']),
        name: json['name'] as String,
        slotUnits: asIntOrNull(json['slot_units']) ?? 1,
        durationMinutes: asIntOrNull(json['duration_minutes']),
        intervalDays: asIntOrNull(json['interval_days']),
        intervalKm: asIntOrNull(json['interval_km']),
        isActive: json['is_active'] as bool? ?? true,
      );
}