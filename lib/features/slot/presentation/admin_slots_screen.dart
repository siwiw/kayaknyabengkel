import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/info_card.dart';
import '../../../shared/widgets/status_badge.dart';
import '../domain/slot.dart';
import 'admin_slot_providers.dart';

const int _maxCapacity = 20;

/// Tab Slot admin (A2): daftar slot per tanggal, tambah slot, dan ubah
/// kapasitas (E08, E09, E10).
class AdminSlotsScreen extends ConsumerWidget {
  const AdminSlotsScreen({super.key});

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  Future<void> _pickDate(WidgetRef ref, BuildContext context, DateTime current) async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(today) ? today : current,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
    );
    if (picked != null) {
      ref.read(adminSlotDateProvider.notifier).setDate(picked);
    }
  }

  Future<void> _editCapacity(BuildContext context, WidgetRef ref, Slot s) async {
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => _CapacityDialog(
        title: 'Ubah kapasitas ${s.startLabel}',
        initial: s.capacityUnits,
        min: s.usedUnits < 1 ? 1 : s.usedUnits,
        note: s.usedUnits > 0
            ? 'Minimal ${s.usedUnits}, sesuai kuota yang sudah terpakai.'
            : null,
      ),
    );
    if (result == null || result == s.capacityUnits) return;
    await ref.read(slotActionProvider.notifier).changeCapacity(s.id, result);
  }

  Future<void> _addSlot(BuildContext context, WidgetRef ref, DateTime date) async {
    final result = await showDialog<({TimeOfDay time, int capacity})>(
      context: context,
      builder: (ctx) => const _AddSlotDialog(),
    );
    if (result == null) return;

    final hh = result.time.hour.toString().padLeft(2, '0');
    final mm = result.time.minute.toString().padLeft(2, '0');
    await ref.read(slotActionProvider.notifier).addSlot(
          date: date,
          startTime: '$hh:$mm:00',
          capacityUnits: result.capacity,
        );
  }

  Widget _dateBar(BuildContext context, WidgetRef ref, DateTime date) {
    final today = _today();
    final canGoBack = date.isAfter(today);
    final canGoForward =
        date.isBefore(today.add(const Duration(days: 90)));
    final notifier = ref.read(adminSlotDateProvider.notifier);
    final label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(date);

    return Row(
      children: [
        IconButton(
          tooltip: 'Hari sebelumnya',
          onPressed: canGoBack
              ? () => notifier
                  .setDate(DateTime(date.year, date.month, date.day - 1))
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickDate(ref, context, date),
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(label),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Hari berikutnya',
          onPressed: canGoForward
              ? () => notifier
                  .setDate(DateTime(date.year, date.month, date.day + 1))
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _slotCard(BuildContext context, WidgetRef ref, Slot s, bool busy) {
    final used = s.usedUnits;
    final cap = s.capacityUnits;
    final ratio = cap == 0 ? 0.0 : (used / cap).clamp(0.0, 1.0);
    final color = s.isFull
        ? AppColors.danger
        : (ratio >= 0.75 ? AppColors.warning : AppColors.success);

    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                s.startLabel,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 12),
              StatusBadge(
                label: s.isFull ? 'Penuh' : 'Sisa ${s.remainingUnits}',
                color: color,
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Ubah kapasitas',
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.primaryDark,
                ),
                onPressed: busy ? null : () => _editCapacity(context, ref, s),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              color: color,
              backgroundColor: AppColors.tint,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Terpakai $used dari $cap unit',
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<Slot?>>(slotActionProvider, (previous, next) {
      if (next.isLoading) return;
      final messenger = ScaffoldMessenger.of(context);
      final error = next.error;
      if (error != null) {
        messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
        ref.read(slotActionProvider.notifier).reset();
      } else if (next.value != null) {
        messenger.showSnackBar(const SnackBar(content: Text('Slot disimpan.')));
        ref.read(slotActionProvider.notifier).reset();
      }
    });

    final date = ref.watch(adminSlotDateProvider);
    final async = ref.watch(adminSlotsProvider);
    final busy = ref.watch(slotActionProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Slot')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: busy ? null : () => _addSlot(context, ref, date),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Slot'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: _dateBar(context, ref, date),
          ),
          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ErrorView(
                    message: errorMessage(e),
                    onRetry: () => ref.invalidate(adminSlotsProvider),
                  ),
                ),
              ),
              data: (slots) {
                final totalCap =
                    slots.fold<int>(0, (sum, s) => sum + s.capacityUnits);
                final totalUsed =
                    slots.fold<int>(0, (sum, s) => sum + s.usedUnits);

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(adminSlotsProvider);
                    await ref.read(adminSlotsProvider.future);
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                    children: [
                      Text(
                        slots.isEmpty
                            ? '0 slot'
                            : '${slots.length} slot • kapasitas $totalCap unit • terpakai $totalUsed unit',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (slots.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: Text(
                              'Belum ada slot pada tanggal ini.\nTekan Tambah Slot untuk membuatnya.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          ),
                        )
                      else
                        for (final s in slots) ...[
                          _slotCard(context, ref, s, busy),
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

/// Tombol − dan + untuk memilih jumlah kapasitas.
class _CapacityStepper extends StatelessWidget {
  const _CapacityStepper({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 72,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
        ),
        IconButton.filledTonal(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Dialog ubah kapasitas satu slot.
class _CapacityDialog extends StatefulWidget {
  const _CapacityDialog({
    required this.title,
    required this.initial,
    required this.min,
    this.note,
  });

  final String title;
  final int initial;
  final int min;
  final String? note;

  @override
  State<_CapacityDialog> createState() => _CapacityDialogState();
}

class _CapacityDialogState extends State<_CapacityDialog> {
  late int _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kapasitas (unit kuota per slot)'),
          const SizedBox(height: 12),
          _CapacityStepper(
            value: _value,
            min: widget.min,
            max: _maxCapacity,
            onChanged: (v) => setState(() => _value = v),
          ),
          if (widget.note != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.note!,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_value),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

/// Dialog tambah slot: pilih jam mulai dan kapasitas.
class _AddSlotDialog extends StatefulWidget {
  const _AddSlotDialog();

  @override
  State<_AddSlotDialog> createState() => _AddSlotDialogState();
}

class _AddSlotDialogState extends State<_AddSlotDialog> {
  TimeOfDay? _time;
  int _capacity = 3;

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() => _time = picked);
  }

  String _label(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final time = _time;

    return AlertDialog(
      title: const Text('Tambah slot'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Jam mulai'),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickTime,
            icon: const Icon(Icons.access_time),
            label: Text(time == null ? 'Pilih jam' : _label(time)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Kapasitas (unit kuota)'),
          const SizedBox(height: 8),
          _CapacityStepper(
            value: _capacity,
            min: 1,
            max: _maxCapacity,
            onChanged: (v) => setState(() => _capacity = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: time == null
              ? null
              : () => Navigator.of(context)
                  .pop((time: time, capacity: _capacity)),
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}