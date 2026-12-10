import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/info_card.dart';
import '../../../shared/widgets/option_chip.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/domain/user_role.dart';
import '../domain/booking.dart';
import '../domain/booking_status.dart';
import 'booking_status_ui.dart';
import 'staff_providers.dart';

enum _AdminFilter { action, working, history, all }

/// Menu Booking admin (L6): booking pada tanggal yang dipilih, dengan tombol
/// Terima, Batalkan, dan semua transisi status (E13, E14, E15).
class AdminTodayScreen extends ConsumerStatefulWidget {
  const AdminTodayScreen({super.key});

  @override
  ConsumerState<AdminTodayScreen> createState() => _AdminTodayScreenState();
}

class _AdminTodayScreenState extends ConsumerState<AdminTodayScreen> {
  _AdminFilter _filter = _AdminFilter.action;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// Yang hanya admin boleh tangani: menerima booking, konfirmasi tambahan
  /// pekerjaan ke pelanggan, dan menyerahkan kendaraan.
  static bool _needsAction(Booking b) =>
      b.status == BookingStatus.dibooking ||
      b.status == BookingStatus.menungguPersetujuan ||
      b.status == BookingStatus.selesai;

  static bool _isWorking(Booking b) =>
      b.status == BookingStatus.diterima ||
      b.status == BookingStatus.diperiksa ||
      b.status == BookingStatus.dikerjakan;

  static bool _isHistory(Booking b) =>
      b.status == BookingStatus.diambil || b.status == BookingStatus.dibatalkan;

  /// Jam slot sudah lewat tetapi booking belum diterima.
  static bool _isPastSchedule(Booking b) {
    if (b.status != BookingStatus.dibooking) return false;
    final slot = b.slot;
    if (slot == null) return false;
    final p = slot.startTime.split(':');
    final start = DateTime(
      slot.slotDate.year,
      slot.slotDate.month,
      slot.slotDate.day,
      int.parse(p[0]),
      int.parse(p[1]),
    );
    return DateTime.now().isAfter(start);
  }

  static int _byTime(Booking a, Booking b) =>
      (a.slot?.startTime ?? '').compareTo(b.slot?.startTime ?? '');

  static String _actionLabel(BookingStatus current, BookingStatus target) {
    if (target == BookingStatus.dikerjakan &&
        current == BookingStatus.menungguPersetujuan) {
      return 'Pelanggan Setuju, Mulai Dikerjakan';
    }
    return switch (target) {
      BookingStatus.diterima => 'Terima Booking',
      BookingStatus.diperiksa => 'Mulai Periksa',
      BookingStatus.menungguPersetujuan => 'Minta Persetujuan',
      BookingStatus.dikerjakan => 'Mulai Dikerjakan',
      BookingStatus.selesai => 'Tandai Selesai',
      BookingStatus.diambil => 'Tandai Diambil',
      _ => 'Ubah ke ${target.label}',
    };
  }

  static String _summary(List<Booking> all) {
    int n(bool Function(Booking) test) => all.where(test).length;

    final baru = n((b) => b.status == BookingStatus.dibooking);
    final menunggu = n((b) => b.status == BookingStatus.menungguPersetujuan);
    final diproses = n(_isWorking);
    final siap = n((b) => b.status == BookingStatus.selesai);
    final riwayat = n(_isHistory);

    final parts = <String>[
      if (baru > 0) '$baru baru',
      if (menunggu > 0) '$menunggu menunggu persetujuan',
      if (diproses > 0) '$diproses diproses',
      if (siap > 0) '$siap siap diambil',
      if (riwayat > 0) '$riwayat riwayat',
    ];
    return parts.isEmpty ? 'Belum ada booking.' : parts.join(' • ');
  }

  Future<void> _pickDate(DateTime current) async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) {
      ref.read(staffDateProvider.notifier).setDate(picked);
    }
  }

  Future<void> _change(Booking b, BookingStatus next) async {
    String? note;
    if (next == BookingStatus.menungguPersetujuan) {
      note = await askWorkNote(context);
      if (note == null) return; // dibatalkan
      if (!mounted) return;
    }

    int? km;
    if (next == BookingStatus.selesai) {
      final result = await showDialog<({int? km})>(
        context: context,
        builder: (ctx) => _FinishDialog(initialKm: b.vehicle?.currentKm),
      );
      if (result == null) return; // dibatalkan
      km = result.km;
    }
    if (!mounted) return;

    await ref
        .read(updateStatusProvider.notifier)
        .changeStatus(b.id, next, odometerKm: km, note: note);
  }

  Future<void> _cancel(Booking b) async {
    final result = await showDialog<({String? reason})>(
      context: context,
      builder: (ctx) => const _CancelDialog(),
    );
    if (result == null) return; // tidak jadi
    if (!mounted) return;
    await ref
        .read(updateStatusProvider.notifier)
        .cancelBooking(b.id, reason: result.reason);
  }

  Widget _dateBar(DateTime date) {
    final today = _today();
    final first = today.subtract(const Duration(days: 365));
    final last = today.add(const Duration(days: 365));
    final notifier = ref.read(staffDateProvider.notifier);
    final label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(date);

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Hari sebelumnya',
              onPressed: date.isAfter(first)
                  ? () => notifier
                      .setDate(DateTime(date.year, date.month, date.day - 1))
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickDate(date),
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(label),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Hari berikutnya',
              onPressed: date.isBefore(last)
                  ? () => notifier
                      .setDate(DateTime(date.year, date.month, date.day + 1))
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        if (date != today)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => notifier.setDate(today),
              child: const Text('Kembali ke hari ini'),
            ),
          ),
      ],
    );
  }

  Widget _actions(Booking b, bool busy) {
    final options = b.status.nextFor(UserRole.admin);
    final canCancel = b.status == BookingStatus.dibooking;
    if (options.isEmpty && !canCancel) return const SizedBox.shrink();

    // Pilihan terakhir = jalur utama. Sisanya tombol sekunder.
    final primary = options.isEmpty ? null : options.last;
    final others = options.length > 1
        ? options.sublist(0, options.length - 1)
        : const <BookingStatus>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (primary != null)
          FilledButton(
            onPressed: busy ? null : () => _change(b, primary),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            child: Text(_actionLabel(b.status, primary)),
          ),
        for (final o in others) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: busy ? null : () => _change(b, o),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(_actionLabel(b.status, o)),
          ),
        ],
        if (canCancel) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: busy ? null : () => _cancel(b),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
            ),
            child: const Text('Batalkan Booking'),
          ),
        ],
      ],
    );
  }

  Widget _card(Booking b, bool busy) {
    final vehicle = b.vehicle;
    final title = vehicle?.brandModel ?? vehicle?.plateNumber ?? 'Kendaraan';
    final plate = vehicle?.plateNumber ?? '-';
    final note = b.customerNote;
    final past = _isPastSchedule(b);
    final customer = b.customerName;
    final phone = b.customerPhone;

    return InfoCard(
      onTap: () => context.push('/admin/booking/${b.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                b.slot?.startLabel ?? '-',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: past ? AppColors.danger : AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  b.code,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              StatusBadge(label: b.status.label, color: b.status.color),
              if (past)
                const StatusBadge(
                  label: 'Lewat jadwal',
                  color: AppColors.danger,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          Text('$plate • ${b.serviceType?.name ?? 'Servis'}'),
          if (customer != null) ...[
            const SizedBox(height: 4),
            Text(
              phone == null || phone.isEmpty
                  ? 'Pelanggan: $customer'
                  : 'Pelanggan: $customer • $phone',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Keluhan: $note',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
          if (b.status == BookingStatus.menungguPersetujuan) ...[
            const SizedBox(height: 8),
            const Text(
              'Hubungi pelanggan untuk konfirmasi tambahan pekerjaan.',
              style: TextStyle(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 12),
          _actions(b, busy),
        ],
      ),
    );
  }

  Widget _filterChips(List<Booking> all) {
    final needs = all.where(_needsAction).length;
    final working = all.where(_isWorking).length;
    final history = all.where(_isHistory).length;

    Widget chip(_AdminFilter f, String label) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: OptionChip(
            label: label,
            selected: _filter == f,
            onTap: () => setState(() => _filter = f),
          ),
        );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip(_AdminFilter.action, 'Perlu Tindakan ($needs)'),
          chip(_AdminFilter.working, 'Diproses ($working)'),
          chip(_AdminFilter.history, 'Riwayat ($history)'),
          chip(_AdminFilter.all, 'Semua (${all.length})'),
        ],
      ),
    );
  }

  String _emptyText(bool noBookingAtAll) {
    if (noBookingAtAll) return 'Belum ada booking pada tanggal ini.';
    return switch (_filter) {
      _AdminFilter.action => 'Semua booking pada tanggal ini sudah ditangani.',
      _AdminFilter.working => 'Tidak ada booking yang sedang diproses.',
      _AdminFilter.history => 'Belum ada riwayat pada tanggal ini.',
      _AdminFilter.all => 'Belum ada booking pada tanggal ini.',
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Booking?>>(updateStatusProvider, (previous, next) {
      if (next.isLoading) return;
      final messenger = ScaffoldMessenger.of(context);
      final error = next.error;
      if (error != null) {
        messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
        ref.read(updateStatusProvider.notifier).reset();
      } else if (next.value != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Status diperbarui: ${next.value!.status.label}'),
          ),
        );
        ref.read(updateStatusProvider.notifier).reset();
      }
    });

    final date = ref.watch(staffDateProvider);
    final async = ref.watch(adminBookingsProvider(date));
    final busy = ref.watch(updateStatusProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Booking')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: _dateBar(date),
          ),
          Expanded(
            child: async.when(
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ErrorView(
                    message: errorMessage(e),
                    onRetry: () => ref.invalidate(adminBookingsProvider(date)),
                  ),
                ),
              ),
              data: (all) {
                final needs = all.where(_needsAction).toList()..sort(_byTime);
                final working = all.where(_isWorking).toList()..sort(_byTime);
                final history = all.where(_isHistory).toList()..sort(_byTime);
                final pastCount = all.where(_isPastSchedule).length;

                final shown = switch (_filter) {
                  _AdminFilter.action => needs,
                  _AdminFilter.working => working,
                  _AdminFilter.history => history,
                  _AdminFilter.all => [...needs, ...working, ...history],
                };

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(adminBookingsProvider(date));
                    await ref.read(adminBookingsProvider(date).future);
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      Text(
                        '${all.length} booking',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _summary(all),
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                      if (pastCount > 0) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              size: 18,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '$pastCount booking lewat jadwal belum diterima',
                                style: const TextStyle(
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      _filterChips(all),
                      const SizedBox(height: 14),
                      if (shown.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: Text(
                              _emptyText(all.isEmpty),
                              textAlign: TextAlign.center,
                              style:
                                  const TextStyle(color: AppColors.textMuted),
                            ),
                          ),
                        )
                      else
                        for (final b in shown) ...[
                          _card(b, busy),
                          const SizedBox(height: 12),
                        ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog kilometer saat menandai servis selesai (opsional).
class _FinishDialog extends StatefulWidget {
  const _FinishDialog({this.initialKm});

  final int? initialKm;

  @override
  State<_FinishDialog> createState() => _FinishDialogState();
}

class _FinishDialogState extends State<_FinishDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialKm?.toString() ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tandai selesai'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kilometer saat ini (opsional). Dipakai untuk jadwal servis berikutnya.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              hintText: 'Contoh: 18500',
              suffixText: 'km',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context)
              .pop((km: int.tryParse(_controller.text.trim()))),
          child: const Text('Selesai'),
        ),
      ],
    );
  }
}

/// Dialog konfirmasi pembatalan dengan alasan (opsional).
class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Batalkan booking?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Slot akan dibuka kembali untuk pelanggan lain.'),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 2,
            maxLength: 255,
            decoration: const InputDecoration(
              hintText: 'Alasan (opsional)',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tidak'),
        ),
        TextButton(
          onPressed: () {
            final text = _controller.text.trim();
            Navigator.of(context).pop((reason: text.isEmpty ? null : text));
          },
          child: const Text(
            'Ya, batalkan',
            style: TextStyle(color: AppColors.danger),
          ),
        ),
      ],
    );
  }
}