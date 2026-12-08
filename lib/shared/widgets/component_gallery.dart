import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'info_card.dart';
import 'slot_chip.dart';
import 'status_timeline.dart';

/// Layar SEMENTARA untuk melihat komponen. Dihapus di Tahap 6.
class ComponentGallery extends StatefulWidget {
  const ComponentGallery({super.key});

  @override
  State<ComponentGallery> createState() => _ComponentGalleryState();
}

class _ComponentGalleryState extends State<ComponentGallery> {
  int _selected = 1;

  static const _slots = [
    ('09.00', 2),
    ('10.00', 1),
    ('11.00', 0),
    ('13.00', 3),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Galeri Komponen')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Halo, Budi!', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          InfoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Booking Aktif',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text('BK-20261112-003'),
                const Text(
                  'Ganti oli - Hari ini 10.00',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    minimumSize: const Size(0, 36),
                  ),
                  child: const Text('Dikerjakan →'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Slot Tersedia',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _slots.length; i++)
                SlotChip(
                  time: _slots[i].$1,
                  remaining: _slots[i].$2,
                  selected: _selected == i,
                  onTap: () => setState(() => _selected = i),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const TextField(
            decoration: InputDecoration(hintText: 'Catatan keluhan (opsional)'),
          ),
          const SizedBox(height: 20),
          const Text(
            'Status Pengerjaan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          const StatusTimeline(
            steps: [
              TimelineStep('Dibooking', TimelineState.done,
                  time: '12 Nov • 09.15'),
              TimelineStep('Diterima', TimelineState.done,
                  time: '12 Nov • 09.55'),
              TimelineStep('Dikerjakan', TimelineState.current,
                  time: '12 Nov • 10.20'),
              TimelineStep('Selesai', TimelineState.pending),
              TimelineStep('Diambil', TimelineState.pending),
            ],
          ),
          FilledButton(
            onPressed: () {},
            child: const Text('+ Booking Servis Baru'),
          ),
          const SizedBox(height: 12),
          const FilledButton(
            onPressed: null,
            child: Text('Batalkan Booking (nonaktif)'),
          ),
        ],
      ),
    );
  }
}