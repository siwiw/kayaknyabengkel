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

enum _TaskFilter { action, working, done, all }

/// Tab Tugas mekanik: booking hari ini dan tombol status berikutnya (E13, E15).
/// Tugas yang perlu tindakan tampil lebih dulu, dan yang terlambat dimulai
/// diberi penanda merah.
class MechanicTasksScreen extends ConsumerStatefulWidget {
  const MechanicTasksScreen({super.key});

  @override
  ConsumerState<MechanicTasksScreen> createState() =>
      _MechanicTasksScreenState();
}

class _MechanicTasksScreenState extends ConsumerState<MechanicTasksScreen> {
  _TaskFilter _filter = _TaskFilter.action;

  /// Booking yang sedang ditangani mekanik: bukan baru dibooking,
  /// bukan dibatalkan, dan bukan yang sudah diambil.
  static bool _isTask(Booking b) =>
      b.status != BookingStatus.dibooking &&
      b.status != BookingStatus.dibatalkan &&
      b.status != BookingStatus.diambil;

  /// Perlu tindakan = punya tombol untuk mekanik.
  static bool _needsAction(Booking b) =>
      b.status.nextFor(UserRole.mekanik).isNotEmpty;

  /// Jam slot sudah lewat tetapi pengerjaan belum dimulai.
  static bool _isLate(Booking b) {
    if (b.status != BookingStatus.diterima) return false;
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

  static String _actionLabel(BookingStatus s) => switch (s) {
        BookingStatus.diperiksa => 'Mulai Periksa',
        BookingStatus.menungguPersetujuan => 'Minta Persetujuan',
        BookingStatus.dikerjakan => 'Mulai Dikerjakan',
        BookingStatus.selesai => 'Tandai Selesai',
        _ => 'Ubah ke ${s.label}',
      };

  static String _summary(List<Booking> tasks) {
    int n(BookingStatus s) => tasks.where((b) => b.status == s).length;

    final parts = <String>[
      if (n(BookingStatus.diterima) > 0)
        '${n(BookingStatus.diterima)} perlu diperiksa',
      if (n(BookingStatus.diperiksa) > 0)
        '${n(BookingStatus.diperiksa)} diperiksa',
      if (n(BookingStatus.menungguPersetujuan) > 0)
        '${n(BookingStatus.menungguPersetujuan)} menunggu persetujuan',
      if (n(BookingStatus.dikerjakan) > 0)
        '${n(BookingStatus.dikerjakan)} dikerjakan',
      if (n(BookingStatus.selesai) > 0) '${n(BookingStatus.selesai)} selesai',
    ];
    return parts.isEmpty ? 'Tidak ada tugas.' : parts.join(' • ');
  }

  Future<void> _change(Booking b, BookingStatus next) async {
    int? km; final note = next == BookingStatus.menungguPersetujuan ? await askWorkNote(context) : null; if (next == BookingStatus.menungguPersetujuan && note == null) return; if (!mounted) return;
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

  Widget _actions(Booking b, bool busy) {
    final options = b.status.nextFor(UserRole.mekanik);

    if (options.isEmpty) {
      if (b.status == BookingStatus.selesai) {
        return const Text(
          'Menunggu kendaraan diambil pelanggan.',
          style: TextStyle(color: AppColors.textMuted),
        );
      }
      return const SizedBox.shrink();
    }

    // Pilihan terakhir = jalur utama (misalnya "Mulai Dikerjakan" dari
    // status Diperiksa). Sisanya tampil sebagai tombol sekunder.
    final primary = options.last;
    final others = options.sublist(0, options.length - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: busy ? null : () => _change(b, primary),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          child: Text(_actionLabel(primary)),
        ),
        for (final o in others) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: busy ? null : () => _change(b, o),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(_actionLabel(o)),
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
    final late = _isLate(b);

    return InfoCard(
      onTap: () => context.push('/mekanik/booking/${b.id}'),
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
                  color: late ? AppColors.danger : AppColors.primaryDark,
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
              if (late)
                const StatusBadge(
                  label: 'Terlambat',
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
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Keluhan: $note',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 12),
          _actions(b, busy),
        ],
      ),
    );
  }

  Widget _filterChips(List<Booking> tasks, List<Booking> needs) {
    final working =
        tasks.where((b) => b.status == BookingStatus.dikerjakan).length;
    final done = tasks.where((b) => b.status == BookingStatus.selesai).length;

    Widget chip(_TaskFilter f, String label) => Padding(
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
          chip(_TaskFilter.action, 'Perlu Tindakan (${needs.length})'),
          chip(_TaskFilter.working, 'Dikerjakan ($working)'),
          chip(_TaskFilter.done, 'Selesai ($done)'),
          chip(_TaskFilter.all, 'Semua (${tasks.length})'),
        ],
      ),
    );
  }

  String _emptyText() => switch (_filter) {
        _TaskFilter.action => 'Semua tugas sudah ditangani.',
        _TaskFilter.working => 'Tidak ada tugas yang sedang dikerjakan.',
        _TaskFilter.done => 'Belum ada tugas yang selesai.',
        _TaskFilter.all => 'Tidak ada tugas hari ini.',
      };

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

    final async = ref.watch(staffTodayProvider);
    final busy = ref.watch(updateStatusProvider).isLoading;
    final todayText =
        DateFormat('EEEE, d MMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Tugas Hari Ini')),
      body: async.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorView(
              message: errorMessage(e),
              onRetry: () => ref.invalidate(staffTodayProvider),
            ),
          ),
        ),
        data: (all) {
          final tasks = all.where(_isTask).toList();
          final needs = tasks.where(_needsAction).toList()..sort(_byTime);
          final rest =
              tasks.where((b) => !_needsAction(b)).toList()..sort(_byTime);
          final lateCount = tasks.where(_isLate).length;

          final shown = switch (_filter) {
            _TaskFilter.action => needs,
            _TaskFilter.working => tasks
                .where((b) => b.status == BookingStatus.dikerjakan)
                .toList()
              ..sort(_byTime),
            _TaskFilter.done => tasks
                .where((b) => b.status == BookingStatus.selesai)
                .toList()
              ..sort(_byTime),
            _TaskFilter.all => [...needs, ...rest],
          };

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(staffTodayProvider);
              await ref.read(staffTodayProvider.future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Text(
                  todayText,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 4),
                Text(
                  '${tasks.length} tugas',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _summary(tasks),
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                if (lateCount > 0) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$lateCount tugas terlambat dimulai',
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                _filterChips(tasks, needs),
                const SizedBox(height: 14),
                if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Text(
                        _emptyText(),
                        style: const TextStyle(color: AppColors.textMuted),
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