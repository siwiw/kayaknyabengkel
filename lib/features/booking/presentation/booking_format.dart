import 'package:intl/intl.dart';

import '../../../shared/widgets/status_timeline.dart';
import '../../slot/domain/slot.dart';
import '../domain/booking.dart';
import '../domain/booking_status.dart';

/// Contoh: "Hari ini 10.00" atau "12 Nov 2026 • 10.00".
String bookingWhenLabel(Slot? slot) {
  if (slot == null) return '-';
  final now = DateTime.now();
  final d = slot.slotDate;
  final isToday = d.year == now.year && d.month == now.month && d.day == now.day;
  if (isToday) return 'Hari ini ${slot.startLabel}';
  return '${DateFormat('d MMM yyyy', 'id_ID').format(d)} • ${slot.startLabel}';
}

/// Menyusun langkah linimasa dari status dan riwayat status booking.
List<TimelineStep> buildTimelineSteps(Booking booking) {
  final fmt = DateFormat('d MMM • HH.mm', 'id_ID');
  final logs = booking.statusLogs;

  String? timeOf(BookingStatus s) {
    for (final log in logs) {
      if (log.status == s && log.createdAt != null) {
        return fmt.format(log.createdAt!.toLocal());
      }
    }
    return null;
  }

  // Dibatalkan: tampilkan apa adanya sampai pembatalan.
  if (booking.status == BookingStatus.dibatalkan) {
    if (logs.isEmpty) {
      return const [TimelineStep('Dibatalkan', TimelineState.current)];
    }
    return [
      for (var i = 0; i < logs.length; i++)
        TimelineStep(
          logs[i].status.label,
          i == logs.length - 1 ? TimelineState.current : TimelineState.done,
          time: logs[i].createdAt == null
              ? null
              : fmt.format(logs[i].createdAt!.toLocal()),
        ),
    ];
  }

  // "Menunggu persetujuan" hanya tampil kalau memang pernah dilalui.
  final showWaiting =
      booking.status == BookingStatus.menungguPersetujuan ||
          logs.any((l) => l.status == BookingStatus.menungguPersetujuan);

  final order = [
    BookingStatus.dibooking,
    BookingStatus.diterima,
    BookingStatus.diperiksa,
    if (showWaiting) BookingStatus.menungguPersetujuan,
    BookingStatus.dikerjakan,
    BookingStatus.selesai,
    BookingStatus.diambil,
  ];
  final current = order.indexOf(booking.status);

  return [
    for (var i = 0; i < order.length; i++)
      TimelineStep(
        order[i].label,
        i < current
            ? TimelineState.done
            : (i == current ? TimelineState.current : TimelineState.pending),
        time: timeOf(order[i]),
      ),
  ];
}