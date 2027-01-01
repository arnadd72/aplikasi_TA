import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show dirname, join;

import 'app/app.dart';
import 'app/layar_gagal_mulai.dart';
import 'app/rute.dart';
import 'core/berkas/sisa_cache.dart';
import 'core/db/basis_data.dart';
import 'core/firebase/firebase_sipadi.dart';
import 'core/pengaturan/pengaturan.dart';
import 'features/admin/firebase_admin.dart';
import 'features/admin/layanan_admin.dart';
import 'features/cadangan/cadangan.dart';
import 'features/cuaca/cuaca.dart';
import 'features/cuaca/layanan_cuaca.dart' show alamatCuaca;
import 'features/cuaca/status_cuaca.dart';
import 'features/deteksi/pemeriksaan.dart';
import 'features/lahan/lahan.dart';
import 'features/panduan/panduan.dart';
import 'features/panduan/sinkron.dart';
import 'features/panduan/sumber_firestore.dart';
import 'features/pembuka/layar_pembuka.dart';
import 'features/profil/profil.dart';
import 'features/tentang/layar_tentang.dart' show daftarkanLisensi;

void main() {
  final ikatan = WidgetsFlutterBinding.ensureInitialized();
  // Isi aplikasi tembus sampai ke belakang bilah navigasi sistem.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    systemNavigationBarColor: Color(0x00000000),
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  ));
  daftarkanLisensi();
  runApp(LayarPembuka(
    aplikasi: siapkanAplikasi(),
    mulai: ikatan.waitUntilFirstFrameRasterized,
  ));
}

typedef DataLokal = ({
  ProfilRepository profil,
  PanduanRepository panduan,
  PemeriksaanRepository pemeriksaan,
  LahanRepository lahan,
  PengaturanRepository pengaturan,
  SimpananCuaca cuaca,
  Cadangan cadangan,
  Directory folderPanduan,
});

/// Membuka data lokal selagi [LayarPembuka] tampil.
/// Bila gagal (penyimpanan penuh atau rusak), tampilkan pesan alih-alih
/// tertahan di splash selamanya.
Future<Widget> siapkanAplikasi({
  Future<DataLokal> Function() bukaData = _bukaDataSqlite,
}) async {
  try {
    final data = await bukaData();
    final profil = await data.profil.baca();
    return ProviderScope(
      overrides: [
        profilRepositoryProvider.overrideWithValue(data.profil),
        panduanRepositoryProvider.overrideWithValue(data.panduan),
        pemeriksaanRepositoryProvider.overrideWithValue(data.pemeriksaan),
        lahanRepositoryProvider.overrideWithValue(data.lahan),
        pengaturanRepositoryProvider.overrideWithValue(data.pengaturan),
        simpananCuacaProvider.overrideWithValue(data.cuaca),
        cadanganProvider.overrideWithValue(data.cadangan),
        folderPanduanProvider.overrideWithValue(data.folderPanduan),
        if (firebaseTerpasang) ...[
          sumberKontenProvider.overrideWithValue(const SumberFirestore(alamatCuaca)),
          layananAdminProvider.overrideWithValue(const FirebaseAdmin()),
        ],
      ],
      child: SipadiApp(
        lokasiAwal: profil.sudahSambutan ? Rute.beranda : Rute.sambutan,
      ),
    );
  } catch (e) {
    debugPrint('Gagal membuka data lokal: $e');
    return const LayarGagalMulai();
  }
}

Future<DataLokal> _bukaDataSqlite() async {
  final db = await bukaBasisData(panduanAwal: await rootBundle.loadString(asetPanduan));
  final data = Directory(dirname(db.path));
  // Di Android letaknya selalu di samping folder basis data.
  final cache = Directory(join(data.parent.path, 'cache'));
  bersihkanCache(cache).ignore();
  final cadangan = CadanganSqlite(db, data: data, cache: cache);
  // Ditunggu, supaya tidak bersamaan dengan foto baru yang sedang disimpan.
  await cadangan.rapikanBilaTerputus();
  final foto = cadangan.foto;
  return (
    profil: ProfilSqlite(db),
    panduan: PanduanSqlite(db),
    pemeriksaan: PemeriksaanSqlite(db, foto),
    lahan: LahanSqlite(db, foto),
    pengaturan: PengaturanSqlite(db),
    cuaca: CacheCuaca(db),
    cadangan: cadangan,
    folderPanduan: cadangan.panduan,
  );
}
