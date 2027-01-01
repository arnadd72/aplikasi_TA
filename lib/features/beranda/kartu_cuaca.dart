import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kilau.dart';
import 'data_beranda.dart';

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
    return Semantics(
      button: ketuk != null,
      child: Material(
        color: Warna.putihKartu,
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
      ),
    );
  }
}

/// Chip putih bergaris di kartu cuaca. Informasi saja, tidak bisa diketuk.
class ChipCuaca extends StatelessWidget {
  const ChipCuaca({super.key, required this.label, required this.ikon, this.besar = false});

  final String label;
  final IconData ikon;
  final bool besar;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: besar ? 28 : 26),
      padding: EdgeInsets.symmetric(horizontal: besar ? 10 : 8),
      decoration: BoxDecoration(
        color: Warna.putihChip,
        border: Border.all(color: Warna.garis),
        borderRadius: BorderRadius.circular(Bentuk.kecil),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: besar ? 18 : 16, color: besar ? Warna.tinta : Warna.tintaLembut),
          SizedBox(width: besar ? 6 : 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: besar ? 13.5 : 12,
                height: 1.26,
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
    // Pada teks besar semua isi dijauhkan dari gambar cuaca di kanan.
    final teksBesar = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    void buka() => context.push(Rute.cuaca);
    return switch (cuaca) {
      CuacaTersedia c => _Wadah(
          tinggi: tinggiKartuCuaca(c),
          ketuk: buka,
          anak: Stack(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(14, 12, teksBesar ? 88 : 14, teksBesar ? 12 : 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: teksBesar ? 0 : 74),
                      child: ChipCuaca(
                          label: c.lokasi, ikon: Ikon.locationOn, besar: true),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          formatSuhu(c.suhuC),
                          style: const TextStyle(
                            fontSize: 31,
                            height: 1.1,
                            letterSpacing: -0.5,
                            fontWeight: FontWeight.w800,
                            color: Warna.tinta,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '|\u00A0 ${formatTanggal(c.tanggal)}',
                          style: teks.labelMedium!.copyWith(
                              fontWeight: FontWeight.w400, color: Warna.tintaLembut),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        ChipCuaca(label: c.kondisi, ikon: Ikon.cloud),
                        ChipCuaca(
                          label: 'Kelembapan ${c.kelembapanPersen}%',
                          ikon: Ikon.humidityMid,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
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
      CuacaMemuat() => Tertunda(
          tinggi: tinggiKartuCuaca(cuaca),
          anak: Semantics(
            label: 'Memuat cuaca',
            child: Kilau(
              radius: 14,
              child: _Wadah(
                tinggi: tinggiKartuCuaca(cuaca),
                anak: const Padding(
                  padding: EdgeInsets.fromLTRB(14, 12, 14, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [Balok(120, 26), Balok(150, 24), Balok(180, 22)],
                  ),
                ),
              ),
            ),
          ),
        ),
      CuacaTanpaLokasi() => _Wadah(
          tinggi: tinggiKartuCuaca(cuaca),
          anak: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ExcludeSemantics(
                      child: Image.asset('assets/gambar/fluent/cerah_berawan.png',
                          width: 56, height: 56, cacheWidth: 168),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Lihat cuaca di sawah Anda',
                              style: teks.titleMedium!.copyWith(height: 1.26)),
                          const KeteranganKecil('Perlu internet dan lokasi'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Tampak 44 dp seperti mockup, area sentuhnya tetap 48 dp.
                OutlinedButton(
                  onPressed: buka,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  child: const Text('Pilih wilayah'),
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
                const Icon(Ikon.cloudOff, color: Warna.tintaLembut),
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
          color: Warna.putihKartu,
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
                      height: 1.26,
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
                height: 1.26,
                letterSpacing: -0.3,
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

/// Baris keterangan 13 sp di bawah judul kartu.
class KeteranganKecil extends StatelessWidget {
  const KeteranganKecil(this.isi, {super.key});

  final String isi;

  @override
  Widget build(BuildContext context) => Text(
        isi,
        style: const TextStyle(fontSize: 13, height: 1.26, color: Warna.tintaLembut),
      );
}
