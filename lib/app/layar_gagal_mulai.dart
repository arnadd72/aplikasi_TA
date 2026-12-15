import 'package:flutter/material.dart';

import '../core/tema/tema.dart';

/// Ditampilkan bila basis data lokal tidak bisa dibuka saat aplikasi mulai.
class LayarGagalMulai extends StatelessWidget {
  const LayarGagalMulai({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIPADI',
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      home: Builder(builder: (context) {
        final teks = Theme.of(context).textTheme;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'SIPADI tidak bisa membuka data di HP ini',
                      textAlign: TextAlign.center,
                      style: teks.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Pastikan penyimpanan HP tidak penuh, lalu tutup dan buka lagi aplikasi.',
                      textAlign: TextAlign.center,
                      style: teks.bodyLarge!.copyWith(color: Warna.tintaLembut),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
