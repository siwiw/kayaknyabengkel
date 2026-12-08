import 'package:flutter/material.dart';

import '../../../shared/widgets/brand_logo.dart';
import '../../../shared/widgets/soft_background.dart';

/// Layar pembuka: tampil sebentar selagi sesi tersimpan diperiksa.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SoftBackground(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BrandLogo(stacked: true, iconSize: 48),
                SizedBox(height: 32),
                CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}