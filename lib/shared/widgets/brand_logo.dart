import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Logo KayaknyaBengkel (kunci inggris + roda gigi + nama).
/// [stacked] = nama dibuat dua baris (dipakai di layar Login).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.stacked = false, this.iconSize = 36});

  final bool stacked;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: iconSize,
          height: iconSize,
          child: Stack(
            children: [
              Icon(Icons.build, size: iconSize, color: Colors.black87),
              Positioned(
                right: 0,
                bottom: 0,
                child: Icon(
                  Icons.settings,
                  size: iconSize * 0.45,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          stacked ? 'Kayaknya\nBengkel' : 'KayaknyaBengkel',
          style: TextStyle(
            fontSize: stacked ? 24 : 20,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}