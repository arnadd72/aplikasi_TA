import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/jaringan/jaringan.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../lahan/kartu_lahan.dart';
import '../lahan/lahan.dart';
import '../profil/profil.dart';
import '../sambutan/logo_sipadi.dart';
import 'data_beranda.dart';
import 'header_beranda.dart';
import 'kartu_cuaca.dart';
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
    final profil = ref.watch(profilProvider).value ?? const Profil();
    final teks = Theme.of(context).textTheme;

    final header = ConstrainedBox(
      key: const Key('header-beranda'),
      constraints: BoxConstraints(minHeight: (adaTile ? 350 : 270) + geser),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Foto turun 30 dp di belakang sudut bidang putih.
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: -30,
            child: HeaderBeranda(tinggi: double.infinity),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Bentuk.margin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 24 + geser),
                const SizedBox(
                  key: Key('logo-beranda'),
                  height: 38,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LogoSipadi(ukuran: 38),
                      SizedBox(width: 8),
                      WordmarkSipadi(tinggi: 34),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  key: const Key('baris-sapaan'),
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _Sapaan(
                              sapaan: sapaan(sekarang), nama: profil.nama, avatar: profil.avatar),
                        ),
                      ),
                      if (ref.watch(offlineProvider).value ?? false) const _ChipOffline(),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                KartuCuaca(key: const Key('kartu-cuaca'), cuaca: cuaca),
                if (cuaca case CuacaTersedia c) ...[
                  const SizedBox(height: 10),
                  _Tile(c: c, bertumpuk: tileBertumpuk),
                  const SizedBox(height: 6),
                ] else
                  const SizedBox(height: 14),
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
            Container(
              key: const Key('bidang-putih'),
              decoration: const BoxDecoration(
                color: Warna.permukaan,
                borderRadius: BorderRadius.vertical(top: Radius.circular(Bentuk.lembar)),
              ),
              padding: EdgeInsets.fromLTRB(
                  Bentuk.margin, 26, Bentuk.margin, mq.padding.bottom + 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text('Menu utama', style: teks.titleLarge!.copyWith(height: 1.26)),
                  ),
                  const SizedBox(height: 14),
                  const MenuUtama(),
                  const SizedBox(height: 22),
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

/// Avatar dan sapaan. Diketuk untuk membuka tab Profil.
class _Sapaan extends StatelessWidget {
  const _Sapaan({required this.sapaan, required this.nama, required this.avatar});

  final String sapaan;
  final String nama;
  final Avatar avatar;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        onTapHint: 'membuka profil',
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const Key('buka-profil'),
            customBorder: const StadiumBorder(),
            onTap: () => context.go(Rute.profil),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    key: const Key('avatar-beranda'),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Color(0x291B211D), blurRadius: 6, offset: Offset(0, 2)),
                        BoxShadow(color: Warna.permukaan, spreadRadius: 2),
                      ],
                    ),
                    child: AvatarPetani(avatar, ukuran: 44),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(sapaan,
                            style: const TextStyle(
                                fontSize: 13,
                                height: 1.26,
                                fontWeight: FontWeight.w500,
                                color: Warna.tinta)),
                        Text(nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 17,
                                height: 1.26,
                                fontWeight: FontWeight.w700,
                                color: Warna.tinta)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
        ),
      );
}

class _ChipOffline extends StatelessWidget {
  const _ChipOffline();

  @override
  Widget build(BuildContext context) => Container(
        key: const Key('chip-offline'),
        constraints: const BoxConstraints(minHeight: 28),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Warna.putihLayang,
          borderRadius: BorderRadius.circular(Bentuk.kecil),
          boxShadow: const [
            BoxShadow(color: Color(0x1A1B211D), blurRadius: 16, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Ikon.cloudOff, size: 18, color: Warna.tinta),
            const SizedBox(width: 6),
            Text('Offline', style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      );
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
        ikonAset: 'assets/gambar/fluent/payung.png',
        nilai: formatHujan(c.hujanMm));
    final angin = TileCuaca(
        key: const Key('tile-angin'),
        label: 'Angin',
        ikonAset: 'assets/gambar/fluent/angin.png',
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
    final isi = ref.watch(lahanProvider).when(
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
                  onPressed: () => ref.invalidate(lahanProvider),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
    return AnimatedSwitcher(
      duration: Gerak.crossfade(context),
      layoutBuilder: (kini, lama) =>
          Stack(alignment: Alignment.topCenter, children: [...lama, ?kini]),
      child: isi,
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
    return Semantics(
      label: 'Memuat lahan',
      child: const Column(
        children: [SkeletonLahan(), SizedBox(height: 12), SkeletonLahan()],
      ),
    );
  }
}
