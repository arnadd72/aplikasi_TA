import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/tema/tema.dart';
import 'data_beranda.dart';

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
      padding: const EdgeInsets.all(12),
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
                    style: teks.titleMedium!.copyWith(height: 22 / 17)),
                if (lahan.varietas != null || lahan.luasM2 != null) ...[
                  const SizedBox(height: 4),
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
                  const SizedBox(height: 4),
                  Text('Hari ke-$hari',
                      style: teks.bodyMedium!.copyWith(
                          fontSize: 13, height: 18 / 13, color: Warna.tintaLembut)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Keadaan kosong lahan di beranda (desain S01 butir 4).
class KartuDaftarkanLahan extends StatelessWidget {
  const KartuDaftarkanLahan({super.key});

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(Bentuk.kartu),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Image.asset('assets/gambar/fluent/padi.png',
                    width: 48, height: 48, cacheWidth: 144),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text('Daftarkan sawah Anda', style: teks.titleMedium)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Catat lahan agar hasil pemeriksaan bisa dikelompokkan.',
              style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.go(Rute.lahan),
              child: const Text('Tambah lahan'),
            ),
          ),
        ],
      ),
    );
  }
}
