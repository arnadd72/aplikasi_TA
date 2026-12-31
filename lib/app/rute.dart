import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../features/beranda/layar_beranda.dart';
import '../features/deteksi/kelas_daun.dart';
import '../features/panduan/layar_detail_penyakit.dart';
import '../features/panduan/layar_info_penyakit.dart';
import '../features/sambutan/layar_sambutan.dart';
import 'kerangka_navigasi.dart';
import 'layar_segera.dart';

abstract final class Rute {
  static const sambutan = '/sambutan';
  static const beranda = '/beranda';
  static const lahan = '/lahan';
  static const riwayat = '/riwayat';
  static const profil = '/profil';
  static const periksa = '/periksa';
  static const cuaca = '/cuaca';
  static const penyakit = '/penyakit';
  static const panduanFoto = '/panduan-foto';
  static const tentang = '/tentang';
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
          _cabang(Rute.lahan, const LayarSegera(judul: 'Lahan')),
          _cabang(Rute.riwayat, const LayarSegera(judul: 'Riwayat')),
          _cabang(Rute.profil, const LayarSegera(judul: 'Profil')),
        ],
      ),
      _segera(Rute.periksa, 'Periksa daun'),
      _segera(Rute.cuaca, 'Cuaca'),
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
      _segera(Rute.panduanFoto, 'Panduan foto'),
      _segera(Rute.tentang, 'Tentang aplikasi'),
    ],
  );
}
