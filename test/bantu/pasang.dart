import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/app.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/core/jaringan/jaringan.dart';
import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/cadangan/berkas_hp.dart';
import 'package:padi_scan/features/cadangan/cadangan.dart';
import 'package:padi_scan/features/cuaca/layanan_cuaca.dart';
import 'package:padi_scan/features/cuaca/status_cuaca.dart';
import 'package:padi_scan/features/deteksi/kamera.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/pemeriksaan.dart';
import 'package:padi_scan/features/lahan/lahan.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:padi_scan/features/profil/profil.dart';
import 'package:padi_scan/features/suara/suara.dart';

import 'cadangan.dart';
import 'cuaca.dart';
import 'suara.dart';

/// Repositori profil di memori untuk tes widget.
class ProfilMemori implements ProfilRepository {
  ProfilMemori([this.profil = const Profil()]);

  Profil profil;
  bool gagal = false;

  @override
  Future<Profil> baca() async => profil;

  @override
  Future<void> simpan(Profil p) async {
    if (gagal) throw const FileSystemException('penuh');
    profil = p;
  }
}

/// Panduan bawaan dari aset yang sama dengan aplikasi.
class PanduanMemori implements PanduanRepository {
  final semua = bacaPanduanAwal(File(asetPanduan).readAsStringSync());

  @override
  Future<List<Panduan>> semuaAktif() async => semua;

  @override
  Future<Panduan> aktif(KelasDaun k) async => semua[k.index];

  /// Versi yang diminta terakhir lewat [versi].
  (KelasDaun, int)? diminta;

  @override
  Future<Panduan> versi(KelasDaun k, int versi) async {
    diminta = (k, versi);
    return semua[k.index];
  }

  @override
  Future<void> pasang(PanduanTerbit p) async =>
      semua[p.kelas.index] = Panduan.dariJson(p.isi, versi: p.versi, terbit: p.terbit);
}

/// Hasil tersimpan di memori. [gagal] meniru penyimpanan penuh.
class PemeriksaanMemori implements PemeriksaanRepository {
  PemeriksaanMemori([List<Pemeriksaan> awal = const []])
      : isi = {for (final p in awal) p.id: p};

  final Map<String, Pemeriksaan> isi;
  bool gagal = false;

  @override
  Future<Pemeriksaan> simpan({
    required String id,
    required File foto,
    required KelasDaun kelas,
    required int versiPanduan,
    required double skor,
    required DateTime waktu,
    String? lahanId,
  }) async {
    if (gagal) throw const FileSystemException('penuh');
    return isi[id] = Pemeriksaan(
        id: id,
        kelas: kelas,
        versiPanduan: versiPanduan,
        foto: foto,
        skor: skor,
        waktu: waktu,
        lahanId: lahanId);
  }

  @override
  Future<void> aturLahan(Pemeriksaan p, String? lahanId) async {
    if (gagal) throw const FileSystemException('rusak');
    isi[p.id] = Pemeriksaan(
        id: p.id,
        kelas: p.kelas,
        versiPanduan: p.versiPanduan,
        foto: p.foto,
        skor: p.skor,
        waktu: p.waktu,
        lahanId: lahanId);
  }

  @override
  Future<List<Pemeriksaan>> semua() async {
    if (gagal) throw const FileSystemException('rusak');
    return isi.values.toList()..sort((a, b) => b.waktu.compareTo(a.waktu));
  }

  @override
  Future<void> hapus(Pemeriksaan p) async {
    if (gagal) throw const FileSystemException('rusak');
    isi.remove(p.id);
  }
}

/// Lahan di memori. [gagal] meniru penyimpanan penuh.
class LahanMemori implements LahanRepository {
  LahanMemori([List<Lahan> awal = const []]) : isi = {for (final l in awal) l.id: l};

  final Map<String, Lahan> isi;
  bool gagal = false;

  @override
  Future<List<Lahan>> semua() async => isi.values.toList();

  @override
  Future<void> simpan(Lahan l) async {
    if (gagal) throw const FileSystemException('penuh');
    isi[l.id] = l;
  }

  @override
  Future<void> hapus(Lahan l) async {
    if (gagal) throw const FileSystemException('rusak');
    isi.remove(l.id);
  }
}

/// Kamera tiruan; pratinjaunya kotak gelap.
class KameraPalsu implements Kamera {
  KameraPalsu([File? foto]) : foto = foto ?? File('test/bantu/exif6.jpg');

  final File foto;

  /// Dilempar saat kamera dibuka.
  Object? galatBuka;

  /// Menahan pembukaan sampai selesai.
  Completer<void>? tahan;
  bool gagalAmbil = false;
  bool tanpaLampu = false;
  bool menyala = false;
  int dibuka = 0;
  int terbuka = 0;
  int diambil = 0;

  Future<Kamera?> buka(bool Function() perlu) async {
    dibuka++;
    await tahan?.future;
    if (galatBuka case final e?) throw e;
    if (!perlu()) return null;
    terbuka++;
    return this;
  }

  @override
  Widget get pratinjau => const ColoredBox(color: Color(0xFF1B211D));

  @override
  Future<File> ambil() async {
    if (gagalAmbil) throw const FileSystemException('penuh');
    diambil++;
    return foto;
  }

  @override
  Future<void> lampu(bool nyala) async {
    if (tanpaLampu) throw StateError('tanpa lampu');
    menyala = nyala;
  }

  @override
  Future<void> tutup() async => terbuka--;
}

class SumberFotoPalsu implements SumberFoto {
  File? galeri;
  File? tertinggal;
  int panggilan = 0;

  @override
  Future<File?> dariGaleri() async {
    panggilan++;
    return galeri;
  }

  @override
  Future<File?> dariKamera() async {
    panggilan++;
    return galeri;
  }

  @override
  Future<File?> fotoTertinggal() async => tertinggal;
}

/// Pasang aplikasi di layar acuan 360 × 760 dp (desain S01).
Future<void> pasangAplikasi(
  WidgetTester t, {
  ProfilRepository? repo,
  PemeriksaanRepository? pemeriksaan,
  PanduanRepository? panduan,
  LahanRepository? lahan,
  KameraPalsu? kamera,
  SumberFotoPalsu? sumberFoto,
  PengaturanMemori? pengaturan,
  LayananCuacaPalsu? cuaca,
  MesinSuaraPalsu? suara,
  CadanganPalsu? cadangan,
  BerkasHpPalsu? berkasHp,
  Directory? folderPanduan,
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
      panduanRepositoryProvider.overrideWithValue(panduan ?? PanduanMemori()),
      folderPanduanProvider
          .overrideWithValue(folderPanduan ?? Directory('folder-panduan-tidak-ada')),
      pemeriksaanRepositoryProvider.overrideWithValue(pemeriksaan ?? PemeriksaanMemori()),
      lahanRepositoryProvider.overrideWithValue(lahan ?? LahanMemori()),
      bukaKameraProvider.overrideWithValue((kamera ?? KameraPalsu()).buka),
      sumberFotoProvider.overrideWithValue(sumberFoto ?? SumberFotoPalsu()),
      pengaturanRepositoryProvider.overrideWithValue(pengaturan ?? PengaturanMemori()),
      simpananCuacaProvider.overrideWithValue(SimpananCuacaMemori()),
      layananCuacaProvider.overrideWithValue(cuaca ?? LayananCuacaPalsu()),
      mesinSuaraProvider.overrideWithValue(suara ?? MesinSuaraPalsu()),
      cadanganProvider.overrideWithValue(cadangan ?? CadanganPalsu()),
      berkasHpProvider.overrideWithValue(berkasHp ?? BerkasHpPalsu()),
      offlineProvider.overrideWith((_) => Stream.value(offline)),
      ...overrides,
    ],
    child: SipadiApp(lokasiAwal: lokasiAwal),
  ));
  if (tunggu) await t.pumpAndSettle();
}
