import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Chip pilihan biasa (tanpa angka kuota), misalnya jenis servis.
class OptionChip extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: const BorderSide(color: AppColors.primary),
    );

    return Material(
      color: selected ? AppColors.primaryDark : Colors.white,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.primaryDark,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}