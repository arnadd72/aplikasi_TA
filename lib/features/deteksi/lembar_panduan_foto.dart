import 'package:flutter/material.dart';

import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';

const _langkah = [
  ('Pilih satu daun saja', 'Pegang pangkalnya agar tidak goyang tertiup angin.'),
  ('Tunjukkan bercaknya', 'Letakkan bagian yang sakit di tengah bingkai.'),
  ('Cari cahaya terang', 'Jangan sampai bayangan tangan menutupi daun.'),
];

/// S03: cara mengambil foto daun.
Future<void> tampilkanPanduanFoto(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (lembar) {
        final teks = Theme.of(lembar).textTheme;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Bentuk.margin, 0, Bentuk.margin, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Pegangan(),
                Semantics(
                  header: true,
                  child: Text('Cara mengambil foto daun', style: teks.titleLarge),
                ),
                const SizedBox(height: 14),
                for (final (i, (judul, isi)) in _langkah.indexed)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Warna.kartu, borderRadius: BorderRadius.circular(Bentuk.kartu)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: Warna.wadahPrimer,
                          child: Text('${i + 1}',
                              textScaler: TextScaler.noScaling,
                              style: teks.labelLarge!
                                  .copyWith(fontSize: 14, color: Warna.diAtasWadahPrimer)),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(judul, style: teks.titleMedium),
                              Text(isi,
                                  style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                FilledButton(
                    onPressed: () => Navigator.pop(lembar), child: const Text('Mengerti')),
              ],
            ),
          ),
        );
      },
    );
