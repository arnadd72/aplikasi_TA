import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../deteksi/pengenal.dart' show idModel;

/// Sama dengan `version` di pubspec.yaml; kesamaannya dijaga tes.
const versiAplikasi = '1.0.0';

const _sumber = [
  (
    'Foto',
    'Foto pembuka: RahmadHimawan Photography, Wikimedia Commons, CC BY-SA 4.0 (diolah). '
        'Foto sawah di Beranda: Polina Kocheva, Unsplash. '
        'Foto bercak cokelat: GarryMann (domain publik). '
        'Foto blas: USDA (domain publik). '
        'Foto hawar daun: Donald Groth, LSU AgCenter, Bugwood.org, CC BY 3.0 US (dipotong). '
        'Foto daun sehat: © 2009 Jee & Rani Nature Photography, Wikimedia Commons, '
        'CC BY-SA 4.0 (dipotong).'
  ),
  (
    'Ikon dan huruf',
    'Ikon 3D: Microsoft Fluent Emoji (MIT). Ikon: Google Material Symbols (Apache 2.0). '
        'Huruf: Plus Jakarta Sans (OFL).'
  ),
  ('Cuaca', 'WeatherAPI.com'),
];

/// Mendaftarkan lisensi aset ke halaman lisensi Flutter.
void daftarkanLisensi() => LicenseRegistry.addLicense(() async* {
      for (final (nama, aset) in const [
        ('Fluent Emoji', 'assets/gambar/fluent/LICENSE.txt'),
        ('Material Symbols', 'assets/fonts/IkonSipadi-LICENSE.txt'),
        ('Plus Jakarta Sans', 'assets/fonts/OFL.txt'),
      ]) {
        yield LicenseEntryWithLineBreaks([nama], await rootBundle.loadString(aset));
      }
      yield const LicenseEntryWithLineBreaks(['Foto'], '''
CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/
CC BY 3.0 US: https://creativecommons.org/licenses/by/3.0/us/

Foto pembuka: https://commons.wikimedia.org/wiki/File:Pemandangan_terasering_di_bawah_gunung_pagi_hari.jpg

Foto sawah di Beranda: https://unsplash.com/photos/y8AMHJMRdBA

Foto bercak cokelat: https://commons.wikimedia.org/wiki/File:Bipolaris_oryzae.jpg

Foto blas: https://commons.wikimedia.org/wiki/File:Rice_blast.jpg

Foto hawar daun: https://commons.wikimedia.org/wiki/File:Bacterial_blight_of_rice.jpeg

Foto daun sehat: https://commons.wikimedia.org/wiki/File:Oryza_sativa_at_Kadavoor.jpg''');
    });

/// S23 Tentang aplikasi. Lima ketukan pada versi membuka jalur admin; haknya
/// sendiri diperiksa server.
class LayarTentang extends StatefulWidget {
  const LayarTentang({super.key});

  @override
  State<LayarTentang> createState() => _LayarTentangState();
}

class _LayarTentangState extends State<LayarTentang> {
  int _ketukan = 0;

  void _ketuk() {
    final pesan = ScaffoldMessenger.of(context)..clearSnackBars();
    if (++_ketukan == 5) {
      _ketukan = 0;
      context.push(Rute.admin);
    } else if (_ketukan >= 3) {
      pesan.showSnackBar(SnackBar(
          content: Text('${5 - _ketukan} ketukan lagi'),
          duration: const Duration(seconds: 2)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final lembut = teks.bodyMedium!.copyWith(color: Warna.tintaLembut);
    Widget baris(String judul, String isi, VoidCallback tekan, {Widget? akhir}) => InkWell(
          onTap: tekan,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(judul, style: teks.labelLarge!.copyWith(fontWeight: FontWeight.w600)),
                      Text(isi, style: lembut),
                    ],
                  ),
                ),
                ?akhir,
              ],
            ),
          ),
        );

    return Scaffold(
      key: const Key('layar-tentang'),
      appBar: AppBar(title: const Text('Tentang aplikasi')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            Bentuk.margin, 16, Bentuk.margin, MediaQuery.paddingOf(context).bottom + 24),
        children: [
          SvgPicture.asset('assets/logo/logo-sipadi.svg', height: 72, excludeFromSemantics: true),
          const SizedBox(height: 6),
          SvgPicture.asset('assets/logo/tulisan-sipadi.svg',
              height: 56, semanticsLabel: 'SIPADI'),
          const SizedBox(height: 4),
          Text('Sistem Identifikasi Penyakit Padi',
              textAlign: TextAlign.center,
              style: teks.bodyLarge!.copyWith(color: Warna.tintaLembut)),
          const SizedBox(height: 24),
          Material(
            color: Warna.kartu,
            borderRadius: BorderRadius.circular(Bentuk.kartu),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                baris('Versi', '$versiAplikasi · model ${idModel.substring(0, 8)}', _ketuk),
                const Divider(height: 1, indent: 16, endIndent: 16, color: Warna.garis),
                baris(
                  'Lisensi',
                  'Teks lengkap lisensi yang dipakai',
                  () => showLicensePage(
                      context: context,
                      applicationName: 'SIPADI',
                      applicationVersion: versiAplikasi),
                  akhir: const Icon(Ikon.chevronRight, color: Warna.tintaLembut),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
              'Tugas akhir: Sistem Deteksi Penyakit Padi Menggunakan MobileNetV2 dengan '
              'Rekomendasi Penanganan Berbasis Mobile.',
              style: teks.bodyMedium),
          for (final (judul, isi) in _sumber) ...[
            const SizedBox(height: 16),
            Semantics(
                header: true,
                child: Text(judul,
                    style: teks.bodyMedium!.copyWith(fontWeight: FontWeight.w700))),
            const SizedBox(height: 2),
            Text(isi, style: lembut),
          ],
        ],
      ),
    );
  }
}
