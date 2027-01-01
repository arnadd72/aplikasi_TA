import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../../core/widget/kilau.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import '../beranda/header_beranda.dart';
import 'cuaca.dart';
import 'lembar_wilayah.dart';
import 'status_cuaca.dart';

/// S14 Cuaca: kondisi kini dan prakiraan tiga hari (PRD P10).
class LayarCuaca extends ConsumerStatefulWidget {
  const LayarCuaca({super.key});

  @override
  ConsumerState<LayarCuaca> createState() => _LayarCuacaState();
}

class _LayarCuacaState extends ConsumerState<LayarCuaca> {
  @override
  void initState() {
    super.initState();
    // Tidak boleh mengubah provider selagi layar dibangun.
    Future(() => mounted ? ref.read(cuacaProvider.notifier).segarkan() : null).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final geser = math.max(0.0, mq.padding.top - 24);
    final status = ref.watch(cuacaProvider);
    final isi = status.value;

    final (kartu, bawah) = switch (isi) {
      // Galat hanya terjadi bila SQLite rusak; petani tetap bisa memilih wilayah.
      null when status.hasError => (const _BelumAda(), null),
      null => (const _SkeletonKartu(), const _SkeletonPrakiraan()),
      TanpaWilayah() => (const _PilihDulu(), null),
      TidakTersedia() => (const _BelumAda(), null),
      AdaCuaca(:final wilayah, :final data) => (
          _KartuKini(wilayah: wilayah, kini: data.kini),
          _Prakiraan(data: data),
        ),
    };

    return Scaffold(
      key: const Key('layar-cuaca'),
      backgroundColor: Warna.permukaan,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: 326 + geser),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        bottom: -30,
                        child: HeaderBeranda(tinggi: double.infinity),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                            Bentuk.margin, 96 + geser, Bentuk.margin, 24),
                        child: AnimatedSwitcher(
                            duration: Gerak.crossfade(context), child: kartu),
                      ),
                    ],
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: EdgeInsets.fromLTRB(
                      Bentuk.margin, 22, Bentuk.margin, mq.padding.bottom + 24),
                  decoration: const BoxDecoration(
                    color: Warna.permukaan,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(Bentuk.lembar)),
                  ),
                  child: bawah,
                ),
              ],
            ),
          ),
          Positioned(
            top: mq.padding.top + 4,
            left: 14,
            child: TombolBulat(
              ikon: Ikon.arrowBack,
              label: 'Kembali',
              ketuk: () => Navigator.maybePop(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _Wadah extends StatelessWidget {
  const _Wadah({required this.anak});

  final Widget anak;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Warna.putihLayang,
          borderRadius: BorderRadius.all(Radius.circular(Bentuk.kartu)),
          boxShadow: [
            BoxShadow(color: Color(0x1A1B211D), blurRadius: 16, offset: Offset(0, 4)),
          ],
        ),
        child: anak,
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {this.ikon});

  final String label;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 28),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: Warna.kartuTegas, borderRadius: BorderRadius.circular(Bentuk.kecil)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (ikon case final i?) Icon(i, size: 18),
            Flexible(
                child: Text(label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium)),
          ],
        ),
      );
}

class _KartuKini extends StatelessWidget {
  const _KartuKini({required this.wilayah, required this.kini});

  final Wilayah wilayah;
  final KondisiKini? kini;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final pudar = teks.bodyMedium!.copyWith(color: Warna.tintaLembut);
    final tempat = _Chip(wilayah.dariGps ? '${wilayah.nama} · GPS' : wilayah.nama,
        ikon: wilayah.dariGps ? Ikon.myLocation : Ikon.locationOn);
    final k = kini;
    if (k == null) {
      return _Wadah(
        anak: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            tempat,
            Text('Kondisi sekarang belum tersedia', style: teks.titleMedium),
            Text('Perlu internet untuk memperbarui. Prakiraan di bawah masih berlaku.',
                style: pudar),
          ],
        ),
      );
    }
    return _Wadah(
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    tempat,
                    const SizedBox(height: 6),
                    Text(formatSuhu(k.suhuC),
                        style: const TextStyle(
                          fontSize: 44,
                          height: 1.26,
                          letterSpacing: -1,
                          fontWeight: FontWeight.w800,
                          color: Warna.tinta,
                          fontFeatures: [FontFeature.tabularFigures()],
                        )),
                    Text('${k.kondisi.nama} · terasa ${formatSuhu(k.terasaC)}', style: pudar),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Image.asset(k.kondisi.gambar,
                  width: 84, height: 84, cacheWidth: 252, excludeFromSemantics: true),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip('Lembap ${k.kelembapanPersen}%'),
              _Chip('Hujan ${formatHujan(k.hujanMm)}'),
              _Chip('Angin ${formatAngin(k.anginKmj)}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Prakiraan extends ConsumerWidget {
  const _Prakiraan({required this.data});

  final DataCuaca data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teks = Theme.of(context).textTheme;
    final kini = ref.watch(jamProvider)();
    final waktu = data.kini?.waktu ?? data.diambil!;
    // Waktu dari hari kemarin ditulis dengan tanggalnya supaya tidak menyesatkan.
    final jam = hariKe(waktu, kini) == 1
        ? formatJam(waktu)
        : '${formatTanggal(waktu)}, ${formatJam(waktu)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text('Prakiraan 3 hari', style: teks.titleLarge)),
        const SizedBox(height: 8),
        for (final (i, h) in data.hari.indexed) ...[
          if (i > 0) const Divider(height: 1, color: Warna.garis),
          _Baris(h, kini: kini),
        ],
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Diperbarui $jam',
                style: teks.labelSmall!.copyWith(color: Warna.tintaLembut)),
            TextButton(
              onPressed: () => tampilkanPilihWilayah(context),
              child: const Text('Ganti wilayah'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.h, {required this.kini});

  final HariPrakiraan h;
  final DateTime kini;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final tebal = teks.bodyMedium!.copyWith(fontWeight: FontWeight.w700);
    final maks = h.maksC.round(), min = h.minC.round();
    final hari = Text(formatNamaHari(h.tanggal, kini), style: tebal);
    final gambar = Image.asset(h.kondisi.gambar, width: 32, height: 32, cacheWidth: 96);
    final kondisi = Expanded(
      child: Text('${h.kondisi.nama} · ${h.peluangHujanPersen}%',
          style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
    );
    final suhu = Text('$maks° / $min°',
        style: tebal.copyWith(fontFeatures: const [FontFeature.tabularFigures()]));
    return Semantics(
      label: '${formatNamaHari(h.tanggal, kini)}, ${h.kondisi.nama}, '
          'peluang hujan ${h.peluangHujanPersen} persen, '
          'suhu $min sampai $maks derajat',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 8),
        // Empat kolom tidak muat sebaris pada teks besar.
        child: MediaQuery.textScalerOf(context).scale(1) > 1.3
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  hari,
                  Row(spacing: 12, children: [gambar, kondisi]),
                  suhu,
                ],
              )
            : Row(
                spacing: 8,
                children: [
                  SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(62), child: hari),
                  gambar,
                  kondisi,
                  suhu,
                ],
              ),
      ),
    );
  }
}

class _PilihDulu extends StatelessWidget {
  const _PilihDulu();

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return _Wadah(
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 12,
            children: [
              Image.asset('assets/gambar/fluent/cerah_berawan.png',
                  width: 56, height: 56, cacheWidth: 168, excludeFromSemantics: true),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cuaca di sawah Anda', style: teks.titleMedium),
                    Text('Pilih wilayahnya dulu. Perlu internet.',
                        style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () => tampilkanPilihWilayah(context),
            child: const Text('Pilih wilayah'),
          ),
        ],
      ),
    );
  }
}

class _BelumAda extends ConsumerStatefulWidget {
  const _BelumAda();

  @override
  ConsumerState<_BelumAda> createState() => _BelumAdaState();
}

class _BelumAdaState extends ConsumerState<_BelumAda> {
  bool _mencoba = false;

  Future<void> _cobaLagi() async {
    setState(() => _mencoba = true);
    await ref.read(cuacaProvider.notifier).segarkan(paksa: true);
    if (mounted) setState(() => _mencoba = false);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return _Wadah(
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              const Icon(Ikon.cloudOff, size: 28, color: Warna.tintaLembut),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cuaca belum tersedia', style: teks.titleMedium),
                    Text('Pemeriksaan daun tetap bisa dipakai.',
                        style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _mencoba ? null : _cobaLagi,
            child: Text(_mencoba ? 'Mencoba…' : 'Coba lagi'),
          ),
          TextButton(
            onPressed: () => tampilkanPilihWilayah(context),
            child: const Text('Ganti wilayah'),
          ),
        ],
      ),
    );
  }
}

class _SkeletonKartu extends StatelessWidget {
  const _SkeletonKartu();

  @override
  Widget build(BuildContext context) => Tertunda(
        tinggi: 190,
        anak: Semantics(
          label: 'Memuat cuaca',
          child: const Kilau(
            child: _Wadah(
              anak: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Balok(150, 28, radius: Bentuk.kecil),
                  SizedBox(height: 14),
                  Balok(96, 40),
                  SizedBox(height: 10),
                  Balok(160, 16),
                  SizedBox(height: 16),
                  Row(spacing: 8, children: [
                    Balok(80, 28, radius: Bentuk.kecil),
                    Balok(92, 28, radius: Bentuk.kecil),
                  ]),
                ],
              ),
            ),
          ),
        ),
      );
}

class _SkeletonPrakiraan extends StatelessWidget {
  const _SkeletonPrakiraan();

  @override
  Widget build(BuildContext context) => const Tertunda(
        tinggi: 200,
        anak: Kilau(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 22,
            children: [
              Balok(150, 20),
              Balok(double.infinity, 32),
              Balok(double.infinity, 32),
              Balok(double.infinity, 32),
            ],
          ),
        ),
      );
}
