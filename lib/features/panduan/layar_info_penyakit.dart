import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../deteksi/kelas_daun.dart';
import 'panduan.dart';

/// Tag `Hero` gambar referensi, dari kartu S15 ke kepala S16.
String tagGambar(KelasDaun k) => 'panduan-${k.id}';

/// S15: empat kondisi daun, bisa dibaca tanpa memeriksa daun.
class LayarInfoPenyakit extends ConsumerWidget {
  const LayarInfoPenyakit({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teks = Theme.of(context).textTheme;
    final satuKolom = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Kembali',
          icon: const Icon(Ikon.arrowBack),
        ),
        title: const Text('Info penyakit'),
        titleSpacing: 0,
      ),
      body: switch (ref.watch(semuaPanduanProvider)) {
        AsyncData(value: final semua) => ListView(
            padding: const EdgeInsets.fromLTRB(Bentuk.margin, 4, Bentuk.margin, 32),
            children: [
              Text('Kenali cirinya dan baca cara menanganinya. Tidak perlu memotret daun.',
                  style: teks.bodyMedium),
              const SizedBox(height: 16),
              if (satuKolom)
                for (final p in semua)
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: _Kartu(p))
              else
                for (var i = 0; i < semua.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          for (final p in semua.skip(i).take(2)) Expanded(child: _Kartu(p)),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 4),
              Text(
                'Panduan diperbarui ${formatTanggal(semua.map((p) => p.terbit).reduce((a, b) => a.isAfter(b) ? a : b))}',
                style: teks.labelSmall!.copyWith(color: Warna.tintaLembut),
              ),
            ],
          ),
        AsyncError() => const PanduanGagal(),
        _ => const SizedBox(),
      },
    );
  }
}

class PanduanGagal extends StatelessWidget {
  const PanduanGagal({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Panduan tidak bisa dibuka. Tutup aplikasi lalu buka lagi.',
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
        ),
      );
}

class _Kartu extends ConsumerWidget {
  const _Kartu(this.panduan);

  final Panduan panduan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teks = Theme.of(context).textTheme;
    final k = panduan.kelas;
    return Material(
      color: Warna.kartu,
      borderRadius: BorderRadius.circular(Bentuk.kartu),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('${Rute.penyakit}/${k.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 112,
              child: HeroMode(
                enabled: !MediaQuery.disableAnimationsOf(context),
                child: Hero(
                  tag: tagGambar(k),
                  child: Image(
                    image: ref.watch(gambarPanduanProvider)(panduan.sampul),
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => const ColoredBox(color: Warna.kartuTegas),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(k.nama, style: teks.titleMedium),
                  Text(panduan.ciri,
                      style: teks.bodyMedium!
                          .copyWith(fontSize: 13, height: 1.4, color: Warna.tintaLembut)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
