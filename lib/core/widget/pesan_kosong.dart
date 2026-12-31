import 'package:flutter/material.dart';

import '../tema/tema.dart';

/// Keadaan kosong atau gagal: satu kalimat dan paling banyak satu tombol.
class PesanKosong extends StatelessWidget {
  const PesanKosong({super.key, this.gambar, required this.judul, this.isi, this.tombol});

  final String? gambar;
  final String judul;
  final String? isi;
  final Widget? tombol;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return ListView(
      padding: EdgeInsets.fromLTRB(28, 96, 28, MediaQuery.paddingOf(context).bottom + 24),
      children: [
        if (gambar case final g?) ...[
          Image.asset(g, height: 64, excludeFromSemantics: true),
          const SizedBox(height: 12),
        ],
        Text(judul, textAlign: TextAlign.center, style: teks.titleLarge),
        if (isi case final s?) ...[
          const SizedBox(height: 6),
          Text(s,
              textAlign: TextAlign.center,
              style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
        ],
        if (tombol case final t?) ...[const SizedBox(height: 18), t],
      ],
    );
  }
}
