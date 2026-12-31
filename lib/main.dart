import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/layar_gagal_mulai.dart';
import 'app/rute.dart';
import 'core/db/basis_data.dart';
import 'features/pembuka/layar_pembuka.dart';
import 'features/profil/profil.dart';

void main() {
  final ikatan = WidgetsFlutterBinding.ensureInitialized();
  // Isi aplikasi tembus sampai ke belakang bilah navigasi sistem.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    systemNavigationBarColor: Color(0x00000000),
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  ));
  runApp(LayarPembuka(
    aplikasi: siapkanAplikasi(),
    mulai: ikatan.waitUntilFirstFrameRasterized,
  ));
}

/// Membuka data lokal selagi [LayarPembuka] tampil.
/// Bila gagal (penyimpanan penuh atau rusak), tampilkan pesan alih-alih
/// tertahan di splash selamanya.
Future<Widget> siapkanAplikasi({
  Future<ProfilRepository> Function() bukaRepo = _bukaRepoSqlite,
}) async {
  try {
    final repo = await bukaRepo();
    final profil = await repo.baca();
    return ProviderScope(
      overrides: [profilRepositoryProvider.overrideWithValue(repo)],
      child: SipadiApp(
        lokasiAwal: profil.sudahSambutan ? Rute.beranda : Rute.sambutan,
      ),
    );
  } catch (e) {
    debugPrint('Gagal membuka data lokal: $e');
    return const LayarGagalMulai();
  }
}

Future<ProfilRepository> _bukaRepoSqlite() async => ProfilSqlite(await bukaBasisData());
