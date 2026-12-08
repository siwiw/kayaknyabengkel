import 'slot.dart';

abstract class SlotRepository {
  /// E08
  Future<List<Slot>> getSlots({required DateTime date, required int serviceId});
}