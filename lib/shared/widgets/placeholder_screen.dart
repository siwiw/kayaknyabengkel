import 'package:flutter/material.dart';

/// Layar sementara. Akan diganti layar asli di Tahap 6.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('Proyek siap. Layar menyusul.')),
    );
  }
}