import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/error_message.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/option_chip.dart';
import '../../../shared/widgets/slot_chip.dart';
import '../domain/booking.dart';
import 'booking_providers.dart';

/// Layar 3: Booking servis. Data dari repository (sementara: mock).
class NewBookingScreen extends ConsumerStatefulWidget {
  const NewBookingScreen({super.key});

  @override
  ConsumerState<NewBookingScreen> createState() => _NewBookingScreenState();
}

class _NewBookingScreenState extends ConsumerState<NewBookingScreen> {
  final _dateController = TextEditingController();
  final _noteController = TextEditingController();
  final _dateFormat = DateFormat('EEEE, d MMM yyyy', 'id_ID');

  int? _vehicleId;
  int? _serviceId;
  DateTime? _date;
  int? _slotId;

  @override
  void dispose() {
    _dateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 60)),
    );
    if (picked == null) return;
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day);
      _slotId = null; // slot bergantung pada tanggal
      _dateController.text = _dateFormat.format(picked);
    });
  }

  void _submit(int vehicleId, int serviceId) {
    final note = _noteController.text.trim();
    ref.read(createBookingProvider.notifier).submit(
          vehicleId: vehicleId,
          serviceTypeId: serviceId,
          slotId: _slotId!,
          customerNote: note.isEmpty ? null : note,
        );
  }

  void _onError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(errorMessage(error))));

    // Slot penuh (409): kosongkan pilihan dan muat ulang daftar slot.
    if (error is AppException && error.type == ErrorType.conflict) {
      setState(() => _slotId = null);
      ref.invalidate(slotsProvider);
    }
  }

  Future<void> _onCreated(Booking booking) async {
    if (!mounted) return;
    final slot = booking.slot;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Booking berhasil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.code,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              '${booking.serviceType?.name ?? '-'} • '
              '${booking.vehicle?.displayName ?? '-'}',
            ),
            if (slot != null)
              Text('${_dateFormat.format(slot.slotDate)} • ${slot.startLabel}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
    ref.read(createBookingProvider.notifier).reset();
    if (mounted) context.pop();
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      );

  Widget _buildSlots(int? serviceId) {
    final date = _date;
    if (date == null) {
      return const Text(
        'Pilih tanggal dulu untuk melihat slot.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    if (serviceId == null) return const SizedBox.shrink();

    return ref.watch(slotsProvider((date: date, serviceId: serviceId))).when<Widget>(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => ErrorView(
            message: errorMessage(e),
            onRetry: () => ref.invalidate(slotsProvider),
          ),
          data: (slots) {
            if (slots.isEmpty) {
              return const Text(
                'Tidak ada slot pada tanggal ini.',
                style: TextStyle(color: AppColors.textMuted),
              );
            }
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final s in slots)
                  SlotChip(
                    time: s.startLabel,
                    remaining: s.remainingUnits,
                    selected: _slotId == s.id,
                    onTap: () => setState(() => _slotId = s.id),
                  ),
              ],
            );
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Booking?>>(createBookingProvider, (previous, next) {
      if (next.isLoading) return;
      final error = next.error;
      if (error != null) {
        _onError(error);
        return;
      }
      final booking = next.asData?.value;
      if (booking != null) _onCreated(booking);
    });

    final submitting = ref.watch(createBookingProvider).isLoading;

    int? vehicleId;
    int? serviceId;

    final vehicleSection = ref.watch(vehiclesProvider).when<Widget>(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => ErrorView(
            message: errorMessage(e),
            onRetry: () => ref.invalidate(vehiclesProvider),
          ),
          data: (list) {
            if (list.isEmpty) {
              return const Text(
                'Belum ada kendaraan. Tambahkan kendaraan terlebih dahulu.',
                style: TextStyle(color: AppColors.textMuted),
              );
            }
            vehicleId =
                list.any((v) => v.id == _vehicleId) ? _vehicleId : list.first.id;
            return DropdownButtonFormField<int>(
              initialValue: vehicleId,
              items: [
                for (final v in list)
                  DropdownMenuItem(value: v.id, child: Text(v.displayName)),
              ],
              onChanged: (v) => setState(() => _vehicleId = v),
            );
          },
        );

    final serviceSection = ref.watch(servicesProvider).when<Widget>(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => ErrorView(
            message: errorMessage(e),
            onRetry: () => ref.invalidate(servicesProvider),
          ),
          data: (list) {
            if (list.isEmpty) {
              return const Text(
                'Katalog servis kosong.',
                style: TextStyle(color: AppColors.textMuted),
              );
            }
            serviceId =
                list.any((s) => s.id == _serviceId) ? _serviceId : list.first.id;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final s in list)
                  OptionChip(
                    label: s.name,
                    selected: serviceId == s.id,
                    onTap: () => setState(() {
                      _serviceId = s.id;
                      _slotId = null;
                    }),
                  ),
              ],
            );
          },
        );

    final ready = vehicleId != null &&
        serviceId != null &&
        _date != null &&
        _slotId != null &&
        !submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Servis')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          _label('Kendaraan'),
          vehicleSection,
          const SizedBox(height: 20),
          _label('Jenis Servis'),
          serviceSection,
          const SizedBox(height: 20),
          _label('Tanggal'),
          TextField(
            controller: _dateController,
            readOnly: true,
            onTap: _pickDate,
            decoration: const InputDecoration(
              hintText: 'Pilih tanggal',
              suffixIcon: Icon(Icons.calendar_today_outlined),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Slot Tersedia',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          _buildSlots(serviceId),
          const SizedBox(height: 20),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration:
                const InputDecoration(hintText: 'Catatan keluhan (opsional)'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: ready ? () => _submit(vehicleId!, serviceId!) : null,
            child: submitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Konfirmasi Booking'),
          ),
        ),
      ),
    );
  }
}