import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../domain/slot.dart';

/// Tanggal yang sedang dibuka di layar Kelola Slot. Awalnya hari ini.
class SlotDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void setDate(DateTime d) => state = DateTime(d.year, d.month, d.day);
}

final adminSlotDateProvider =
    NotifierProvider<SlotDateNotifier, DateTime>(SlotDateNotifier.new);

/// Slot pada tanggal yang dipilih (E08 untuk admin).
final adminSlotsProvider = FutureProvider.autoDispose<List<Slot>>((ref) {
  final date = ref.watch(adminSlotDateProvider);
  return ref.watch(slotAdminRepositoryProvider).getSlots(date);
});

/// Status tambah slot (E09) dan ubah kapasitas (E10).
/// null = belum ada, data = slot tersimpan, error = AppException.
class SlotActionNotifier extends AsyncNotifier<Slot?> {
  @override
  Future<Slot?> build() async => null;

  Future<void> addSlot({
    required DateTime date,
    required String startTime,
    required int capacityUnits,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<Slot?>(
      () => ref.read(slotAdminRepositoryProvider).createSlot(
            date: date,
            startTime: startTime,
            capacityUnits: capacityUnits,
          ),
    );
    ref.invalidate(adminSlotsProvider);
  }

  Future<void> changeCapacity(int id, int capacityUnits) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard<Slot?>(
      () => ref
          .read(slotAdminRepositoryProvider)
          .updateCapacity(id, capacityUnits),
    );
    ref.invalidate(adminSlotsProvider);
  }

  void reset() => state = const AsyncData(null);
}

final slotActionProvider =
    AsyncNotifierProvider<SlotActionNotifier, Slot?>(SlotActionNotifier.new);