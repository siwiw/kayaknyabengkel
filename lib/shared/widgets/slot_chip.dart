import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Chip untuk memilih jam slot, jenis servis, dan sejenisnya.
/// [remaining] = sisa kuota; 0 berarti penuh (abu-abu, tidak bisa diklik).
class SlotChip extends StatelessWidget {
  const SlotChip({
    super.key,
    required this.time,
    required this.remaining,
    required this.selected,
    this.onTap,
  });

  final String time;
  final int remaining;
  final bool selected;
  final VoidCallback? onTap;

  bool get _full => remaining <= 0;

  @override
  Widget build(BuildContext context) {
    final label = _full ? '$time (Penuh)' : '$time ($remaining)';
    final isSelected = selected && !_full;
    final borderColor = _full ? AppColors.border : AppColors.primary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: borderColor),
    );

    return Material(
      color: isSelected ? AppColors.primaryDark : Colors.white,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: _full ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : (_full ? AppColors.textMuted : AppColors.primaryDark),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}