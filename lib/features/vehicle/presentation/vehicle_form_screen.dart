import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/error_message.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/option_chip.dart';
import '../../booking/presentation/booking_providers.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_input.dart';
import 'vehicle_providers.dart';

/// Form tambah (E05) dan ubah (E06) kendaraan.
/// [vehicleId] kosong = tambah baru.
class VehicleFormScreen extends ConsumerWidget {
  const VehicleFormScreen({super.key, this.vehicleId});

  final int? vehicleId;

  Widget _plain(String title, Widget body) =>
      Scaffold(appBar: AppBar(title: Text(title)), body: body);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = vehicleId;
    if (id == null) return const _VehicleForm(title: 'Tambah Kendaraan');

    const title = 'Ubah Kendaraan';
    final async = ref.watch(vehiclesProvider);

    // Memakai data sebelumnya selama dimuat ulang, supaya form tidak
    // hilang tepat setelah menyimpan.
    final list = async.value;
    if (list != null) {
      final matches = list.where((v) => v.id == id);
      if (matches.isEmpty) {
        return _plain(title, const Center(child: Text('Kendaraan tidak ditemukan.')));
      }
      return _VehicleForm(title: title, vehicle: matches.first);
    }

    if (async.hasError) {
      return _plain(
        title,
        Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ErrorView(
              message: errorMessage(async.error!),
              onRetry: () => ref.invalidate(vehiclesProvider),
            ),
          ),
        ),
      );
    }
    return _plain(title, const Center(child: CircularProgressIndicator()));
  }
}

class _VehicleForm extends ConsumerStatefulWidget {
  const _VehicleForm({required this.title, this.vehicle});

  final String title;
  final Vehicle? vehicle;

  @override
  ConsumerState<_VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends ConsumerState<_VehicleForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _brand;
  late final TextEditingController _plate;
  late final TextEditingController _year;
  late final TextEditingController _km;
  late String _type;

  /// Galat per kolom dari server (422), contoh: {'plate_number': '...'}.
  Map<String, String> _serverErrors = {};

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _type = v?.type == 'mobil' ? 'mobil' : 'motor';
    _brand = TextEditingController(text: v?.brandModel ?? '');
    _plate = TextEditingController(text: v?.plateNumber ?? '');
    _year = TextEditingController(text: v?.year?.toString() ?? '');
    _km = TextEditingController(text: v?.currentKm?.toString() ?? '');
  }

  @override
  void dispose() {
    _brand.dispose();
    _plate.dispose();
    _year.dispose();
    _km.dispose();
    super.dispose();
  }

  void _clearServerErrors() {
    if (_serverErrors.isNotEmpty) setState(() => _serverErrors = {});
  }

  Future<void> _save() async {
    _clearServerErrors();
    if (!_formKey.currentState!.validate()) return; if (_km.text.trim().isEmpty) { setState(() => _serverErrors = {'current_km': 'Kilometer wajib diisi'}); return; }

    final input = VehicleInput(
      plateNumber: _plate.text.trim(),
      type: _type,
      brandModel: _brand.text.trim(),
      year: int.tryParse(_year.text.trim()),
      currentKm: int.tryParse(_km.text.trim()),
    );

    final notifier = ref.read(saveVehicleProvider.notifier);
    await notifier.save(input, id: widget.vehicle?.id);
    if (!mounted) return;

    final error = ref.read(saveVehicleProvider).error;
    final messenger = ScaffoldMessenger.of(context);
    notifier.reset();

    if (error != null) {
      if (error is AppException) {
        setState(() => _serverErrors = error.fieldErrors);
      }
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(error))));
      return;
    }

    messenger.showSnackBar(const SnackBar(content: Text('Kendaraan disimpan.')));
    context.pop();
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final saving = ref.watch(saveVehicleProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            _label('Jenis kendaraan'),
            Wrap(
              spacing: 10,
              children: [
                OptionChip(
                  label: 'Motor',
                  selected: _type == 'motor',
                  onTap: () => setState(() => _type = 'motor'),
                ),
                OptionChip(
                  label: 'Mobil',
                  selected: _type == 'mobil',
                  onTap: () => setState(() => _type = 'mobil'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _label('Merek dan model'),
            TextFormField(
              controller: _brand,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _clearServerErrors(),
              decoration: InputDecoration(
                hintText: 'Contoh: Honda Beat',
                errorText: _serverErrors['brand_model'],
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Merek dan model wajib diisi'
                  : null,
            ),
            const SizedBox(height: 20),
            _label('Nomor polisi'),
            TextFormField(
              controller: _plate,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _clearServerErrors(),
              decoration: InputDecoration(
                hintText: 'Contoh: AA 1234 IQ',
                errorText: _serverErrors['plate_number'],
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nomor polisi wajib diisi'
                  : null,
            ),
            const SizedBox(height: 20),
            _label('Tahun'),
            TextFormField(
              controller: _year,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => _clearServerErrors(),
              decoration: InputDecoration(
                hintText: 'Contoh: 2021',
                errorText: _serverErrors['year'],
              ),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) return 'Tahun wajib diisi';
                final year = int.tryParse(text);
                if (year == null ||
                    year < 1980 ||
                    year > DateTime.now().year + 1) {
                  return 'Tahun tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _label('Kilometer saat ini'),
            TextFormField(
              controller: _km,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => _clearServerErrors(),
              decoration: InputDecoration(
                hintText: 'Contoh: 18000',
                errorText: _serverErrors['current_km'],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: saving ? null : _save,
            child: saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Simpan'),
          ),
        ),
      ),
    );
  }
}