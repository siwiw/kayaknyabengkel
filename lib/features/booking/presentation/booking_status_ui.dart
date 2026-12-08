import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/booking_status.dart';

/// Warna lencana per status.
extension BookingStatusUi on BookingStatus {
  Color get color => switch (this) {
        BookingStatus.dibooking => AppColors.primary,
        BookingStatus.diterima => AppColors.primary,
        BookingStatus.diperiksa => AppColors.primaryDark,
        BookingStatus.menungguPersetujuan => AppColors.warning,
        BookingStatus.dikerjakan => AppColors.primaryDark,
        BookingStatus.selesai => AppColors.success,
        BookingStatus.diambil => AppColors.textMuted,
        BookingStatus.dibatalkan => AppColors.danger,
      };
}

/// Meminta catatan tambahan pekerjaan. Wajib diisi, karena server menolak
/// perubahan ke "menunggu_persetujuan" tanpa catatan (E15).
/// Mengembalikan null bila dibatalkan.
Future<String?> askWorkNote(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => const _WorkNoteDialog(),
  );
}

class _WorkNoteDialog extends StatefulWidget {
  const _WorkNoteDialog();

  @override
  State<_WorkNoteDialog> createState() => _WorkNoteDialogState();
}

class _WorkNoteDialogState extends State<_WorkNoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text.trim();

    return AlertDialog(
      title: const Text('Minta persetujuan pelanggan'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tulis tambahan pekerjaan yang perlu disetujui pelanggan. '
            'Catatan wajib diisi.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 3,
            maxLength: 500,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Contoh: Kampas rem belakang perlu diganti',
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
          onPressed: text.isEmpty ? null : () => Navigator.of(context).pop(text),
          child: const Text('Kirim'),
        ),
      ],
    );
  }
}