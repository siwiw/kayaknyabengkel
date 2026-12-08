import 'package:flutter/material.dart';

/// Latar biru muda dengan hiasan roda gigi, seperti di desain Figma.
/// [showVehicles] menambah ikon mobil dan motor pudar di bawah (Login).
class SoftBackground extends StatelessWidget {
  const SoftBackground({
    super.key,
    required this.child,
    this.showVehicles = false,
  });

  final Widget child;
  final bool showVehicles;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDCE8FB), Colors.white],
          stops: [0, 0.5],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            top: -30,
            right: -30,
            child: Icon(Icons.settings, size: 150, color: Color(0xFFCADCF7)),
          ),
          const Positioned(
            top: 90,
            left: -45,
            child: Icon(Icons.settings, size: 110, color: Color(0xFFE1ECFC)),
          ),
          if (showVehicles) ...const [
            Positioned(
              bottom: 16,
              left: 12,
              child: Icon(
                Icons.directions_car_filled,
                size: 120,
                color: Color(0xFFE1ECFC),
              ),
            ),
            Positioned(
              bottom: 16,
              right: 24,
              child: Icon(
                Icons.two_wheeler,
                size: 96,
                color: Color(0xFFE1ECFC),
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}