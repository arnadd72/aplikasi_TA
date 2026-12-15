import 'package:flutter/material.dart';

/// Pengganti sementara untuk layar yang dibangun di rencana berikutnya.
class LayarSegera extends StatelessWidget {
  const LayarSegera({super.key, required this.judul});

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Bagian ini sedang dibuat.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
