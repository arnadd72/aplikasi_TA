import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../features/beranda/layar_beranda.dart';
import '../features/cadangan/layar_pulihkan.dart';
import '../features/cuaca/layar_cuaca.dart';
import '../features/deteksi/kelas_daun.dart';
import '../features/deteksi/layar_hasil.dart';
import '../features/deteksi/layar_kamera.dart';
import '../features/deteksi/layar_pratinjau.dart';
import '../features/lahan/layar_lahan.dart';
import '../features/panduan/layar_detail_penyakit.dart';
import '../features/panduan/layar_info_penyakit.dart';
import '../features/profil/layar_profil.dart';
import '../features/riwayat/layar_riwayat.dart';
import '../features/sambutan/layar_sambutan.dart';
import '../features/tentang/layar_tentang.dart';
import 'kerangka_navigasi.dart';
import 'layar_segera.dart';

abstract final class Rute {
  static const sambutan = '/sambutan';
  static const beranda = '/beranda';
  static const lahan = '/lahan';
  static const riwayat = '/riwayat';
  static const profil = '/profil';
  static const periksa = '/periksa';
  static const pratinjau = '/periksa/pratinjau';
  static const hasil = '/periksa/hasil';
  static const cuaca = '/cuaca';
  static const penyakit = '/penyakit';
  static const konten = '/perbarui-konten';
  static const pulihkan = '/pulihkan';
  static const tentang = '/tentang';
  static const admin = '/admin';
}

GoRoute _segera(String jalur, String judul) =>
    GoRoute(path: jalur, builder: (_, _) => LayarSegera(judul: judul));

StatefulShellBranch _cabang(String jalur, Widget layar) => StatefulShellBranch(
      routes: [GoRoute(path: jalur, builder: (_, _) => layar)],
    );

GoRouter buatRouter({required String lokasiAwal}) {
  return GoRouter(
    initialLocation: lokasiAwal,
    routes: [
      GoRoute(path: Rute.sambutan, builder: (_, _) => const LayarSambutan()),
      StatefulShellRoute(
        builder: (_, _, shell) => KerangkaNavigasi(shell: shell),
        navigatorContainerBuilder: (_, shell, anak) =>
            WadahCabang(indeks: shell.currentIndex, anak: anak),
        branches: [
          _cabang(Rute.beranda, const LayarBeranda()),
          _cabang(Rute.lahan, const LayarLahan()),
          _cabang(Rute.riwayat, const LayarRiwayat()),
          _cabang(Rute.profil, const LayarProfil()),
        ],
      ),
      GoRoute(
        path: Rute.periksa,
        // Nama ini dicari `keluarDariPeriksa` untuk kembali ke kamera.
        name: Rute.periksa,
        // `extra` berisi foto galeri yang tertinggal.
        builder: (_, s) =>
            LayarKamera(key: const Key('layar-periksa'), fotoAwal: s.extra as File?),
        routes: [
          GoRoute(path: 'pratinjau', builder: (_, _) => const LayarPratinjau()),
          GoRoute(path: 'hasil', builder: (_, _) => const LayarHasil()),
        ],
      ),
      GoRoute(path: Rute.cuaca, builder: (_, _) => const LayarCuaca()),
      GoRoute(
        path: Rute.penyakit,
        builder: (_, _) => const LayarInfoPenyakit(),
        routes: [
          GoRoute(
            path: ':kelas',
            builder: (_, s) => LayarDetailPenyakit(KelasDaun.dariId(s.pathParameters['kelas']!)),
          ),
        ],
      ),
      _segera(Rute.konten, 'Perbarui konten'),
      GoRoute(path: Rute.pulihkan, builder: (_, _) => const LayarPulihkan()),
      GoRoute(path: Rute.tentang, builder: (_, _) => const LayarTentang()),
      _segera(Rute.admin, 'Mode admin'),
    ],
  );
}
