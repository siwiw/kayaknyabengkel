import 'package:intl/intl.dart';

import 'service_history.dart';
import 'vehicle.dart';

enum ReminderLevel { none, ok, soon, overdue }

/// Pengingat servis berkala satu kendaraan, dihitung dari riwayat terbaru
/// yang punya jadwal berikutnya dan kilometer kendaraan saat ini.
class ServiceReminder {
  const ServiceReminder({
    required this.vehicle,
    this.lastService,
    this.daysLeft,
    this.kmLeft,
  });

  final Vehicle vehicle;

  /// Riwayat yang menjadi dasar jadwal berikutnya.
  final ServiceHistory? lastService;

  /// Sisa hari sampai jadwal. Negatif = sudah lewat.
  final int? daysLeft;

  /// Sisa kilometer sampai jadwal. Negatif = sudah lewat.
  final int? kmLeft;

  bool get hasSchedule => daysLeft != null || kmLeft != null;

  bool get isOverdue => (daysLeft ?? 0) < 0 || (kmLeft ?? 0) < 0;

  ReminderLevel get level {
    if (!hasSchedule) return ReminderLevel.none;
    if (isOverdue) return ReminderLevel.overdue;
    final days = daysLeft;
    final km = kmLeft;
    final soon = (days != null && days <= 7) || (km != null && km <= 500);
    return soon ? ReminderLevel.soon : ReminderLevel.ok;
  }

  /// Makin kecil makin mendesak. Perkiraan: 50 km setara 1 hari.
  int get urgency {
    const none = 1000000;
    final days = daysLeft ?? none;
    final km = kmLeft;
    final byKm = km == null ? none : km ~/ 50;
    return days < byKm ? days : byKm;
  }

  /// Contoh: "Ganti Oli dalam 5 hari / 2.000 km lagi".
  String get message {
    if (!hasSchedule) return 'Belum ada jadwal servis berikutnya.';

    final name = lastService?.serviceType?.name ?? 'Servis berkala';
    final fmt = NumberFormat.decimalPattern('id_ID');
    final parts = <String>[];

    final d = daysLeft;
    if (d != null) {
      if (d > 0) {
        parts.add('dalam $d hari');
      } else if (d == 0) {
        parts.add('hari ini');
      } else {
        parts.add('terlambat ${-d} hari');
      }
    }

    final k = kmLeft;
    if (k != null) {
      parts.add(k >= 0
          ? '${fmt.format(k)} km lagi'
          : 'terlambat ${fmt.format(-k)} km');
    }

    return '$name ${parts.join(' / ')}';
  }
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Menyusun pengingat dari riwayat servis. [history] boleh urutan apa saja.
ServiceReminder buildReminder(
  Vehicle vehicle,
  List<ServiceHistory> history, {
  DateTime? now,
}) {
  final today = _dateOnly(now ?? DateTime.now());

  // Riwayat terbaru (tanggal servis paling baru) yang punya jadwal berikutnya.
  final sorted = [...history]..sort((a, b) {
      final da = a.serviceDate;
      final db = b.serviceDate;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return db.compareTo(da);
    });

  ServiceHistory? last;
  for (final h in sorted) {
    if (h.nextDueDate != null || h.nextDueKm != null) {
      last = h;
      break;
    }
  }
  if (last == null) return ServiceReminder(vehicle: vehicle);

  final dueDate = last.nextDueDate;
  final dueKm = last.nextDueKm;
  final currentKm = vehicle.currentKm;

  return ServiceReminder(
    vehicle: vehicle,
    lastService: last,
    daysLeft:
        dueDate == null ? null : _dateOnly(dueDate).difference(today).inDays,
    kmLeft: (dueKm == null || currentKm == null) ? null : dueKm - currentKm,
  );
}