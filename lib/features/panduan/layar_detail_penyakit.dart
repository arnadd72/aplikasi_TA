import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../deteksi/kelas_daun.dart';
import 'isi_panduan.dart';
import 'layar_info_penyakit.dart';
import 'panduan.dart';

/// S16: susunannya sama dengan hasil pemeriksaan, tanpa skor dan tombol simpan.
class LayarDetailPenyakit extends ConsumerWidget {
  const LayarDetailPenyakit(this.kelas, {super.key});

  final KelasDaun kelas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teks = Theme.of(context).textTheme;
    return switch (ref.watch(semuaPanduanProvider)) {
      AsyncData(value: final semua) => _isi(teks, semua.firstWhere((p) => p.kelas == kelas)),
      AsyncError() => Scaffold(appBar: AppBar(), body: const PanduanGagal()),
      _ => const Scaffold(),
    };
  }

  Widget _isi(TextTheme teks, Panduan p) {
    final kecil = teks.labelSmall!.copyWith(color: Warna.tintaLembut);
    return KerangkaFoto(
      // shortcut: satu gambar per kondisi, jadikan PageView saat admin bisa menambah gambar.
      foto: AssetImage(p.gambar.first),
      labelFoto: 'Contoh foto ${kelas.nama}',
      tagHero: tagGambar(kelas),
      judul: kelas.nama,
      anak: [
        Semantics(
            header: true, child: Text(kelas.nama, style: teks.headlineSmall!.copyWith(fontSize: 26))),
        const SizedBox(height: 4),
        Text('Panduan diperbarui ${formatTanggal(p.terbit)}', style: kecil),
        if (p.catatan case final s?) ...[
          const SizedBox(height: 12),
          Pita(ikon: Ikon.info, teks: s, warna: WarnaKondisi.info),
        ],
        IsiPanduan(p, gejalaDulu: true),
        const SizedBox(height: 16),
        Text('Foto: ${p.kreditGambar}', style: kecil),
      ],
    );
  }
}
