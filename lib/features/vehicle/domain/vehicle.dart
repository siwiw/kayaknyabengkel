import '../../../core/network/json_utils.dart';

class Vehicle {
  const Vehicle({
    required this.id,
    required this.plateNumber,
    this.userId,
    this.type,
    this.brandModel,
    this.year,
    this.currentKm,
  });

  final int id;
  final String plateNumber;
  final int? userId;
  final String? type;
  final String? brandModel;
  final int? year;
  final int? currentKm;

  /// Contoh: "Honda Beat - AA 1234 IQ"
  String get displayName =>
      brandModel == null ? plateNumber : '$brandModel - $plateNumber';

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        id: asInt(json['id']),
        plateNumber: json['plate_number'] as String,
        userId: asIntOrNull(json['user_id']),
        type: json['type'] as String?,
        brandModel: json['brand_model'] as String?,
        year: asIntOrNull(json['year']),
        currentKm: asIntOrNull(json['current_km']),
      );

  /// Isi request untuk E05 (tambah) dan E06 (ubah).
  Map<String, dynamic> toRequestJson() => {
        'plate_number': plateNumber,
        'type': type,
        'brand_model': brandModel,
        'year': year,
        'current_km': currentKm,
      };
}