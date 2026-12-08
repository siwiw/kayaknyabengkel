import '../../../core/network/json_utils.dart';

class Slot {
  const Slot({
    required this.id,
    required this.slotDate,
    required this.startTime,
    required this.capacityUnits,
    required this.usedUnits,
    this.endTime,
  });

  final int id;
  final DateTime slotDate;

  /// Format dari server, misalnya "10:00:00".
  final String startTime;
  final String? endTime;

  /// Untuk pelanggan, server hanya mengirim sisa kuota. Model menyimpannya
  /// sebagai kapasitas dengan terpakai 0, supaya sisa tetap benar.
  /// Hanya layar admin yang memakai angka kapasitas dan terpakai.
  final int capacityUnits;
  final int usedUnits;

  /// Sisa kuota = capacity_units - used_units (Tabel 9).
  int get remainingUnits => capacityUnits - usedUnits;

  bool get isFull => remainingUnits <= 0;

  /// Contoh: "10.00"
  String get startLabel {
    final hhmm = startTime.length >= 5 ? startTime.substring(0, 5) : startTime;
    return hhmm.replaceAll(':', '.');
  }

  factory Slot.fromJson(Map<String, dynamic> json) {
    final remaining = asIntOrNull(json['remaining_units']);
    final capacity = asIntOrNull(json['capacity_units']);
    final used = asIntOrNull(json['used_units']);

    final int cap;
    final int usd;
    if (capacity != null) {
      // Admin: server mengirim kapasitas dan terpakai.
      cap = capacity;
      usd = used ?? (remaining == null ? 0 : capacity - remaining);
    } else {
      // Pelanggan: hanya sisa kuota.
      cap = remaining ?? 0;
      usd = 0;
    }

    return Slot(
      id: asInt(json['id']),
      slotDate: DateTime.parse(json['slot_date'] as String),
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String?,
      capacityUnits: cap,
      usedUnits: usd,
    );
  }
}