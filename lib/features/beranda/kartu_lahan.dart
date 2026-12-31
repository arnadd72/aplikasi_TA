import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kilau.dart';
import 'data_beranda.dart';
import 'kartu_cuaca.dart' show KeteranganKecil;

/// Chip informasi setinggi 28 (desain bagian 4). Tidak bisa diketuk.
class ChipInfo extends StatelessWidget {
  const ChipInfo({super.key, required this.label, required this.warna});

  final String label;
  final WarnaPasangan warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      // Tinggi 28 = 5 + baris 18 + 5; tanpa alignment agar lebar mengikuti isi.
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warna.wadah,
        borderRadius: BorderRadius.circular(Bentuk.kecil),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelMedium!.copyWith(color: warna.teks),
      ),
    );
  }
}

const _hijau = (teks: Warna.diAtasWadahPrimer, wadah: Warna.wadahPrimer);
const _biru = (teks: Warna.diAtasWadahLangit, wadah: Warna.wadahLangit);

Widget _ilustrasiPadi(double w, double h) => Container(
      width: w,
      height: h,
      color: Warna.wadahPrimer,
      alignment: Alignment.center,
      child: Image.asset('assets/gambar/fluent/padi.png', width: 48, height: 48, cacheWidth: 144),
    );

/// Kartu lahan beranda: foto, nama, varietas, luas, umur tanaman (PRD P02).
class KartuLahan extends StatelessWidget {
  const KartuLahan({super.key, required this.lahan, required this.hariIni});

  final RingkasanLahan lahan;
  final DateTime hariIni;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final hari = lahan.tanggalTanam == null ? null : hariKe(lahan.tanggalTanam!, hariIni);
    return Container(
      constraints: const BoxConstraints(minHeight: 100),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(Bentuk.kartu),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: lahan.fotoAset == null
                ? _ilustrasiPadi(136, 76)
                : Image.asset(lahan.fotoAset!,
                    width: 136, height: 76, fit: BoxFit.cover, cacheWidth: 408,
                    errorBuilder: (_, _, _) => _ilustrasiPadi(136, 76)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(lahan.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: teks.titleMedium!.copyWith(height: 1.26)),
                if (lahan.varietas != null || lahan.luasM2 != null) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (lahan.varietas != null) ChipInfo(label: lahan.varietas!, warna: _hijau),
                      if (lahan.luasM2 != null) ChipInfo(label: formatLuas(lahan.luasM2!), warna: _biru),
                    ],
                  ),
                ],
                if (hari != null && hari >= 1) ...[
                  const SizedBox(height: 8),
                  KeteranganKecil('Hari ke-$hari'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bentuk [KartuLahan] selagi datanya dimuat (desain 7.4).
class SkeletonLahan extends StatelessWidget {
  const SkeletonLahan({super.key});

  @override
  Widget build(BuildContext context) => Kilau(
        child: Container(
          height: 100,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          color: Warna.kartu,
          child: const Row(
            children: [
              Balok(136, 76, radius: 10),
              SizedBox(width: 14),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Balok(86, 18),
                  SizedBox(height: 9),
                  Row(children: [
                    Balok(48, 28, radius: Bentuk.kecil),
                    SizedBox(width: 8),
                    Balok(74, 28, radius: Bentuk.kecil),
                  ]),
                  SizedBox(height: 10),
                  Balok(64, 13),
                ],
              ),
            ],
          ),
        ),
      );
}

/// Keadaan kosong lahan di beranda (desain S01 butir 4).
class KartuDaftarkanLahan extends StatelessWidget {
  const KartuDaftarkanLahan({super.key});

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('daftarkan-lahan'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Warna.kartu,
            borderRadius: BorderRadius.circular(Bentuk.kartu),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(6),
                decoration:
                    const BoxDecoration(color: Warna.wadahPrimer, shape: BoxShape.circle),
                child: Image.asset('assets/gambar/fluent/padi.png', excludeFromSemantics: true),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daftarkan sawah Anda',
                        style: teks.titleMedium!.copyWith(height: 1.26)),
                    const KeteranganKecil('Tidak wajib untuk memeriksa daun'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => context.go(Rute.lahan),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
          child: const Text('Tambah lahan'),
        ),
      ],
    );
  }
}
