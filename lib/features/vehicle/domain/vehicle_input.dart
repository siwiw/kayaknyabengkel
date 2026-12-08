/// Data isian form kendaraan, dikirim ke E05 (tambah) dan E06 (ubah).
class VehicleInput {
  const VehicleInput({
    required this.plateNumber,
    required this.type,
    required this.brandModel,
    this.year,
    this.currentKm,
  });

  final String plateNumber;

  /// 'motor' atau 'mobil'
  final String type;
  final String brandModel;
  final int? year;
  final int? currentKm;

  Map<String, dynamic> toJson() => {
        'plate_number': plateNumber,
        'type': type,
        'brand_model': brandModel,
        'year': year,
        'current_km': currentKm,
      };
}