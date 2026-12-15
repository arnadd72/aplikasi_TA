import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/tema/tema.dart';
import 'data_beranda.dart';

const _putihKartu = Color(0xDBFFFFFF); // putih 86%
const _radiusCuaca = BorderRadius.all(Radius.circular(14));
const _bayangan = [BoxShadow(color: Color(0x0F1B211D), blurRadius: 10, offset: Offset(0, 2))];

/// Tinggi minimum kartu (desain S01): 122 dengan data, 130 tanpa lokasi.
double tinggiKartuCuaca(CuacaBeranda c) => c is CuacaTanpaLokasi ? 130 : 122;

class _Wadah extends StatelessWidget {
  const _Wadah({required this.anak, this.tinggi, this.ketuk});

  final Widget anak;
  final double? tinggi;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _putihKartu,
      borderRadius: _radiusCuaca,
      child: InkWell(
        borderRadius: _radiusCuaca,
        onTap: ketuk,
        child: DecoratedBox(
          decoration: const BoxDecoration(borderRadius: _radiusCuaca, boxShadow: _bayangan),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: tinggi ?? 0, minWidth: double.infinity),
            child: anak,
          ),
        ),
      ),
    );
  }
}

/// Chip abu tanpa garis di kartu cuaca. Informasi saja, tidak bisa diketuk.
class ChipAbu extends StatelessWidget {
  const ChipAbu({super.key, required this.label, required this.ikon, this.besar = false});

  final String label;
  final IconData ikon;
  final bool besar;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: besar ? 28 : 26),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: Warna.abuChip,
        borderRadius: BorderRadius.circular(Bentuk.kecil),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: besar ? 18 : 16, color: besar ? Warna.tinta : Warna.tintaLembut),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: besar ? 13.5 : 11.5,
                height: besar ? 18 / 13.5 : 16 / 11.5,
                fontWeight: FontWeight.w600,
                color: besar ? Warna.tinta : Warna.tintaLembut,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu cuaca beranda dengan tiga keadaan (desain S01 butir 1).
class KartuCuaca extends StatelessWidget {
  const KartuCuaca({super.key, required this.cuaca});

  final CuacaBeranda cuaca;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    // Di atas 130% atribusi pindah ke alur agar tidak menimpa chip lokasi (S01).
    final teksBesar = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    const atribusi = Text(
      'WeatherAPI.com',
      style: TextStyle(fontSize: 10, height: 1.2, color: Warna.tintaLembut),
    );
    void buka() => context.push(Rute.cuaca);
    return switch (cuaca) {
      CuacaTersedia c => _Wadah(
          tinggi: tinggiKartuCuaca(c),
          ketuk: buka,
          anak: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 84, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ChipAbu(label: c.lokasi, ikon: Symbols.location_on_rounded, besar: true),
                    const SizedBox(height: 3),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          formatSuhu(c.suhuC),
                          style: const TextStyle(
                            fontSize: 31,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            color: Warna.tinta,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '| ${formatTanggal(c.tanggal)}',
                          style: teks.labelMedium!.copyWith(color: Warna.tintaLembut),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        ChipAbu(label: c.kondisi, ikon: Symbols.cloud_rounded),
                        ChipAbu(
                          label: 'Kelembapan ${c.kelembapanPersen}%',
                          ikon: Symbols.water_drop_rounded,
                        ),
                      ],
                    ),
                    if (teksBesar) ...[const SizedBox(height: 6), atribusi],
                  ],
                ),
              ),
              if (!teksBesar) const Positioned(right: 14, top: 9, child: atribusi),
              Positioned(
                right: 12,
                top: 28,
                child: ExcludeSemantics(
                  child: Image.asset(c.ikonAset, width: 72, height: 72, cacheWidth: 216),
                ),
              ),
            ],
          ),
        ),
      CuacaTanpaLokasi() => _Wadah(
          tinggi: tinggiKartuCuaca(cuaca),
          anak: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Lihat cuaca di sawah Anda', style: teks.titleMedium),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: buka,
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                        child: const Text('Pilih wilayah'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ExcludeSemantics(
                  child: Image.asset('assets/gambar/fluent/cerah_berawan.png',
                      width: 64, height: 64, cacheWidth: 192),
                ),
              ],
            ),
          ),
        ),
      CuacaBelumTersedia() => _Wadah(
          ketuk: buka,
          anak: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Symbols.cloud_off_rounded, color: Warna.tintaLembut),
                const SizedBox(width: 8),
                Expanded(child: Text('Cuaca belum tersedia', style: teks.bodyMedium)),
              ],
            ),
          ),
        ),
    };
  }
}

/// Tile curah hujan atau angin di bawah kartu cuaca.
class TileCuaca extends StatelessWidget {
  const TileCuaca({super.key, required this.label, required this.ikonAset, required this.nilai});

  final String label;
  final String ikonAset;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label $nilai',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 86),
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
        decoration: const BoxDecoration(
          color: _putihKartu,
          borderRadius: _radiusCuaca,
          boxShadow: _bayangan,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                ClipOval(child: Image.asset(ikonAset, width: 22, height: 22, cacheWidth: 66)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 18 / 13.5,
                      fontWeight: FontWeight.w600,
                      color: Warna.tinta,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              nilai,
              style: const TextStyle(
                fontSize: 25,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: Warna.tinta,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
