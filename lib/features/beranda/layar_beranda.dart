import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/format.dart';
import '../../core/tema/tema.dart';
import '../profil/profil.dart';
import '../sambutan/logo_sipadi.dart';
import 'data_beranda.dart';
import 'header_beranda.dart';
import 'kartu_cuaca.dart';
import 'kartu_lahan.dart';
import 'menu_utama.dart';

/// S01 Beranda. Jarak di bawah ini membuat posisi pada skala teks 1,0 sama
/// dengan tabel desain S01 (layar 360 × 760, status bar 24). Elemen memakai
/// tinggi minimum, sehingga pada teks besar isinya mengalir tanpa tumpang tindih.
class LayarBeranda extends ConsumerWidget {
  const LayarBeranda({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mq = MediaQuery.of(context);
    final geser = math.max(0.0, mq.padding.top - 24);
    final cuaca = ref.watch(cuacaBerandaProvider);
    final adaTile = cuaca is CuacaTersedia;
    final tileBertumpuk = mq.textScaler.scale(1) > 1.3;
    final sekarang = ref.watch(jamProvider)();
    final nama = ref.watch(profilProvider).value?.nama ?? namaBawaan;
    final teks = Theme.of(context).textTheme;

    final header = ConstrainedBox(
      key: const Key('header-beranda'),
      constraints: BoxConstraints(minHeight: (adaTile ? 360 : 280) + geser),
      child: Stack(
        children: [
          const Positioned.fill(child: HeaderBeranda(tinggi: double.infinity)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Bentuk.margin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 24 + geser),
                const SizedBox(
                  key: Key('logo-beranda'),
                  height: 30,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [LogoSipadi(ukuran: 30), SizedBox(width: 8), WordmarkSipadi()],
                  ),
                ),
                const SizedBox(height: 18),
                ConstrainedBox(
                  key: const Key('baris-sapaan'),
                  constraints: const BoxConstraints(minHeight: 46),
                  child: Row(
                    children: [
                      ClipOval(
                        child: Image.asset('assets/gambar/ref/avatar.png',
                            width: 44, height: 44, cacheWidth: 132, excludeFromSemantics: true),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(sapaan(sekarang),
                                style: const TextStyle(
                                    fontSize: 14,
                                    height: 20 / 14,
                                    fontWeight: FontWeight.w500,
                                    color: Warna.tintaLembut)),
                            Text(nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 17,
                                    height: 24 / 17,
                                    fontWeight: FontWeight.w700,
                                    color: Warna.tinta)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                KartuCuaca(key: const Key('kartu-cuaca'), cuaca: cuaca),
                if (cuaca case CuacaTersedia c) ...[
                  const SizedBox(height: 10),
                  _Tile(c: c, bertumpuk: tileBertumpuk),
                  const SizedBox(height: 16),
                ] else
                  const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      key: const Key('layar-beranda'),
      backgroundColor: Warna.permukaan,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Padding(
              padding: EdgeInsets.fromLTRB(
                  Bentuk.margin, 16, Bentuk.margin, mq.padding.bottom + 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Menu utama', style: teks.titleLarge),
                  const SizedBox(height: 6),
                  const MenuUtama(),
                  const SizedBox(height: 10),
                  _DaftarLahan(hariIni: sekarang),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.c, required this.bertumpuk});

  final CuacaTersedia c;
  final bool bertumpuk;

  @override
  Widget build(BuildContext context) {
    final hujan = TileCuaca(
        key: const Key('tile-hujan'),
        label: 'Curah hujan',
        ikonAset: 'assets/gambar/ref/tile-hujan.png',
        nilai: formatHujan(c.hujanMm));
    final angin = TileCuaca(
        key: const Key('tile-angin'),
        label: 'Angin',
        ikonAset: 'assets/gambar/ref/tile-angin.png',
        nilai: formatAngin(c.anginKmj));
    if (bertumpuk) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [hujan, const SizedBox(height: 8), angin],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Expanded(child: hujan), const SizedBox(width: 8), Expanded(child: angin)],
    );
  }
}

class _DaftarLahan extends ConsumerWidget {
  const _DaftarLahan({required this.hariIni});

  final DateTime hariIni;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(lahanBerandaProvider).when(
          data: (daftar) => daftar.isEmpty
              ? const KartuDaftarkanLahan()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < daftar.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      KartuLahan(key: Key('kartu-lahan-$i'), lahan: daftar[i], hariIni: hariIni),
                    ],
                  ],
                ),
          loading: () => const _SkeletonTertunda(),
          error: (_, _) => Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            decoration: BoxDecoration(
              color: Warna.kartu,
              borderRadius: BorderRadius.circular(Bentuk.kartu),
            ),
            child: Row(
              children: [
                const Expanded(child: Text('Lahan belum bisa dimuat.')),
                TextButton(
                  onPressed: () => ref.invalidate(lahanBerandaProvider),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
  }
}

/// Skeleton kartu lahan, hanya bila pemuatan lebih dari 300 ms (desain bagian 4).
class _SkeletonTertunda extends StatefulWidget {
  const _SkeletonTertunda();

  @override
  State<_SkeletonTertunda> createState() => _SkeletonTertundaState();
}

class _SkeletonTertundaState extends State<_SkeletonTertunda> {
  bool _tampil = false;
  late final Timer _timer =
      Timer(const Duration(milliseconds: 300), () => setState(() => _tampil = true));

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_tampil) return const SizedBox(height: 212);
    Widget kotak() => Container(
          height: 100,
          decoration: BoxDecoration(
            color: Warna.kartu,
            borderRadius: BorderRadius.circular(Bentuk.kartu),
          ),
        );
    return Semantics(
      label: 'Memuat lahan',
      child: Column(children: [kotak(), const SizedBox(height: 12), kotak()]),
    );
  }
}
