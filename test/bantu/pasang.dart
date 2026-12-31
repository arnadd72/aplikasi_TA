import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/app.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/core/jaringan/jaringan.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/pemeriksaan.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:padi_scan/features/profil/profil.dart';

/// Repositori profil di memori untuk tes widget.
class ProfilMemori implements ProfilRepository {
  ProfilMemori([this.profil = const Profil()]);

  Profil profil;

  @override
  Future<Profil> baca() async => profil;

  @override
  Future<void> simpan(Profil p) async => profil = p;
}

/// Panduan bawaan dari aset yang sama dengan aplikasi.
class PanduanMemori implements PanduanRepository {
  final semua = bacaPanduanAwal(File(asetPanduan).readAsStringSync());

  @override
  Future<List<Panduan>> semuaAktif() async => semua;

  @override
  Future<Panduan> aktif(KelasDaun k) async => semua[k.index];
}

/// Hasil tersimpan di memori. [gagal] meniru penyimpanan penuh.
class PemeriksaanMemori implements PemeriksaanRepository {
  final isi = <String, Pemeriksaan>{};
  bool gagal = false;

  @override
  Future<Pemeriksaan> simpan({
    required String id,
    required File foto,
    required KelasDaun kelas,
    required int versiPanduan,
    required double skor,
    required DateTime waktu,
  }) async {
    if (gagal) throw const FileSystemException('penuh');
    return isi[id] = Pemeriksaan(
        id: id,
        kelas: kelas,
        versiPanduan: versiPanduan,
        foto: '$id.jpg',
        skor: skor,
        waktu: waktu);
  }

  @override
  Future<List<Pemeriksaan>> semua() async => isi.values.toList();
}

/// Pasang aplikasi di layar acuan 360 × 760 dp (desain S01).
Future<void> pasangAplikasi(
  WidgetTester t, {
  ProfilRepository? repo,
  PemeriksaanRepository? pemeriksaan,
  List<Override> overrides = const [],
  String lokasiAwal = Rute.beranda,
  double atasStatus = 24,
  double skalaTeks = 1.0,
  Size ukuran = const Size(360, 760),
  bool offline = false,
  bool tunggu = true,
}) async {
  t.view.physicalSize = ukuran;
  t.view.devicePixelRatio = 1;
  t.view.padding = FakeViewPadding(top: atasStatus);
  t.platformDispatcher.textScaleFactorTestValue = skalaTeks;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await t.pumpWidget(ProviderScope(
    overrides: [
      profilRepositoryProvider.overrideWithValue(repo ?? ProfilMemori()),
      panduanRepositoryProvider.overrideWithValue(PanduanMemori()),
      pemeriksaanRepositoryProvider.overrideWithValue(pemeriksaan ?? PemeriksaanMemori()),
      offlineProvider.overrideWith((_) => Stream.value(offline)),
      ...overrides,
    ],
    child: SipadiApp(lokasiAwal: lokasiAwal),
  ));
  if (tunggu) await t.pumpAndSettle();
}
