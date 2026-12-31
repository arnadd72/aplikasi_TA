import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/format/format.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kilau.dart';
import '../beranda/kartu_cuaca.dart' show KeteranganKecil;
import 'lahan.dart';
import 'layar_detail_lahan.dart';
import 'layar_form_lahan.dart';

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
const _netral = (teks: Warna.tintaLembut, wadah: Warna.kartuTegas);

/// Chip varietas dan luas.
class ChipLahan extends StatelessWidget {
  const ChipLahan(this.lahan, {super.key, this.tandaiKosong = false});

  final Lahan lahan;

  /// Menulis "Belum ada varietas" bila kosong.
  final bool tandaiKosong;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          if (lahan.varietas case final v?)
            ChipInfo(label: v, warna: _hijau)
          else if (tandaiKosong)
            const ChipInfo(label: 'Belum ada varietas', warna: _netral),
          if (lahan.luasM2 case final l?) ChipInfo(label: formatLuas(l), warna: _biru),
        ],
      );
}

/// Lebar gambar yang dibaca untuk foto kecil.
const int lebarFotoKecil = 408;

ImageProvider _fotoKecil(File f) => ResizeImage(FileImage(f), width: lebarFotoKecil);

/// Foto lahan, atau ilustrasi padi bila tidak ada. Dengan [tag], fotonya
/// bergerak di antara kartu dan detail (desain 7.2).
class GambarLahan extends StatelessWidget {
  const GambarLahan(this.foto,
      {super.key,
      required this.lebar,
      required this.tinggi,
      this.radius = Bentuk.sedang,
      this.tag,
      this.besar = false});

  final File? foto;
  final double lebar;
  final double tinggi;
  final double radius;
  final String? tag;

  /// Foto selebar layar di detail.
  final bool besar;

  Widget _kotak(ImageProvider? gambar) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: lebar,
          height: tinggi,
          child: gambar == null
              ? _ilustrasi
              : Image(
                  image: gambar,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => _ilustrasi),
        ),
      );

  Widget get _ilustrasi => ColoredBox(
        color: Warna.wadahPrimer,
        child: Center(
          child: Image.asset('assets/gambar/fluent/padi.png',
              width: besar ? 88 : 48,
              height: besar ? 88 : 48,
              cacheWidth: besar ? 264 : 144,
              excludeFromSemantics: true),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final f = foto;
    final kotak = _kotak(f == null
        ? null
        : besar
            ? ResizeImage(FileImage(f), width: 1080)
            : _fotoKecil(f));
    if (tag == null) return kotak;
    return HeroMode(
      enabled: !MediaQuery.disableAnimationsOf(context),
      child: Hero(
        tag: tag!,
        // Foto kecil sudah termuat, jadi tidak kosong selama membesar.
        flightShuttleBuilder: (_, _, _, _, _) => _kotak(f == null ? null : _fotoKecil(f)),
        child: kotak,
      ),
    );
  }
}

/// Kartu lahan di Beranda (S01) dan di daftar Lahan (S17). Diketuk untuk membuka
/// detail.
class KartuLahan extends StatelessWidget {
  const KartuLahan(
      {super.key, required this.lahan, required this.hariIni, this.jumlahPemeriksaan});

  final Lahan lahan;
  final DateTime hariIni;

  /// Null di Beranda. Bila diisi, data yang masih kosong ikut disebut.
  final int? jumlahPemeriksaan;

  @override
  Widget build(BuildContext context) {
    final diDaftar = jumlahPemeriksaan != null;
    final asal = diDaftar ? 'daftar' : 'beranda';
    final keterangan = [
      ?lahan.umur(hariIni) ??
          (diDaftar && lahan.tanggalTanam == null ? 'Tanggal tanam belum diisi' : null),
      if ((jumlahPemeriksaan ?? 0) > 0) '$jumlahPemeriksaan pemeriksaan',
    ].join(' · ');
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(Bentuk.kartu),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => bukaDetailLahan(context, lahan, asal: asal),
            child: Container(
              constraints: const BoxConstraints(minHeight: 100),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: diDaftar ? 12 : 9),
              child: Row(
                children: [
                  GambarLahan(
                    lahan.foto,
                    lebar: diDaftar ? 104 : 136,
                    tinggi: diDaftar ? 80 : 76,
                    radius: diDaftar ? Bentuk.sedang : 10,
                    tag: tagFotoLahan(asal, lahan.id),
                  ),
                  SizedBox(width: diDaftar ? 12 : 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        Text(lahan.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(height: 1.26)),
                        if (diDaftar || lahan.varietas != null || lahan.luasM2 != null)
                          ChipLahan(lahan, tandaiKosong: diDaftar),
                        if (keterangan.isNotEmpty) KeteranganKecil(keterangan),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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
          onPressed: () => bukaFormLahan(context),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
          child: const Text('Tambah lahan'),
        ),
      ],
    );
  }
}
