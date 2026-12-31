import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/deteksi/alur_periksa.dart';
import 'package:padi_scan/features/deteksi/kamera.dart';
import 'package:padi_scan/features/deteksi/mutu_foto.dart';

import '../../bantu/pasang.dart';
import '../aksesibilitas_test.dart' show periksa;
import 'layar_periksa_test.dart' show AlurTetap;

/// Alur yang langsung menerima foto, tanpa membaca berkas.
class AlurCepat extends AlurPeriksa {
  final dipilih = <File>[];

  @override
  Future<void> pilihFoto(File foto) async {
    dipilih.add(foto);
    state = Siap(foto, MutuFoto.baik);
  }
}

void main() {
  final fotoUji = File('test/bantu/exif6.jpg');
  final pratinjau = find.text('Periksa foto daun');
  final kameraTampil = find.byKey(const Key('pratinjau-kamera'));
  late AlurCepat alur;
  late KameraPalsu kamera;
  late SumberFotoPalsu sumber;

  setUp(() {
    kamera = KameraPalsu(fotoUji);
    sumber = SumberFotoPalsu();
  });

  Future<void> pasang(WidgetTester t,
      {bool buka = true, double skala = 1, Size ukuran = const Size(360, 760)}) async {
    await pasangAplikasi(t,
        kamera: kamera,
        sumberFoto: sumber,
        skalaTeks: skala,
        ukuran: ukuran,
        overrides: [alurPeriksaProvider.overrideWith(() => alur = AlurCepat())]);
    if (!buka) return;
    await t.tap(find.byKey(const Key('tombol-kamera')));
    await t.pumpAndSettle();
  }

  StatusPeriksa status(WidgetTester t) =>
      ProviderScope.containerOf(t.element(find.byType(MaterialApp))).read(alurPeriksaProvider);

  Future<void> siklus(WidgetTester t, List<AppLifecycleState> s) async {
    for (final x in s) {
      t.binding.handleAppLifecycleStateChanged(x);
    }
    await t.pumpAndSettle();
  }

  const keluar = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];
  const masuk = [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed];

  testWidgets('rana mengambil satu foto lalu membuka pratinjau dan menutup kamera', (t) async {
    await pasang(t);
    expect(kameraTampil, findsOneWidget);
    await t.tap(find.bySemanticsLabel('Ambil foto daun'));
    await t.tap(find.bySemanticsLabel('Ambil foto daun'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(kamera.diambil, 1);
    expect(alur.dipilih.single.path, fotoUji.path);
    expect(pratinjau, findsOneWidget);
    expect(kamera.terbuka, 0);
  });

  testWidgets('Foto ulang di pratinjau membuka kamera lagi', (t) async {
    await pasang(t);
    await t.tap(find.bySemanticsLabel('Ambil foto daun'));
    await t.pumpAndSettle();
    await t.tap(find.text('Foto ulang'));
    await t.pumpAndSettle();
    expect(kameraTampil, findsOneWidget);
    expect(kamera.terbuka, 1);
    expect(status(t), isA<Kosong>());
  });

  testWidgets('foto gagal diambil: pesan, kamera tetap siap', (t) async {
    await pasang(t);
    kamera.gagalAmbil = true;
    await t.tap(find.bySemanticsLabel('Ambil foto daun'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Foto gagal diambil. Coba lagi.'), findsOneWidget);
    expect(kameraTampil, findsOneWidget);
  });

  testWidgets('izin ditolak: galeri tetap membuka pratinjau', (t) async {
    kamera.galatBuka = const KameraDitolak();
    sumber.galeri = fotoUji;
    await pasang(t);
    expect(find.text('Kamera belum diizinkan'), findsOneWidget);
    expect(find.text('Buka pengaturan'), findsOneWidget);
    await t.tap(find.text('Pilih dari galeri'));
    await t.pumpAndSettle();
    expect(pratinjau, findsOneWidget);
  });

  testWidgets('diizinkan lewat pengaturan: kamera terbuka saat kembali', (t) async {
    final dipanggil = <String>[];
    const saluran = MethodChannel('sipadi/pengaturan');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(saluran, (c) async {
      dipanggil.add(c.method);
      return null;
    });
    addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(saluran, null));
    kamera.galatBuka = const KameraDitolak();
    await pasang(t);
    await t.tap(find.text('Buka pengaturan'));
    expect(dipanggil, ['buka']);
    kamera.galatBuka = null;
    await siklus(t, keluar);
    await siklus(t, masuk);
    expect(kameraTampil, findsOneWidget);
  });

  testWidgets('dialog izin tidak memicu permintaan izin berulang', (t) async {
    kamera.galatBuka = const KameraDitolak();
    await pasang(t);
    // Dialog izin hanya membuat aplikasi inactive, tidak sampai paused.
    await siklus(t, [AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(kamera.dibuka, 1);
  });

  testWidgets('HP tanpa kamera: galeri tetap bisa, tanpa ajakan ke pengaturan', (t) async {
    kamera.galatBuka = StateError('tidak ada kamera');
    await pasang(t);
    expect(find.text('Kamera tidak bisa dibuka'), findsOneWidget);
    expect(find.text('Pilih dari galeri'), findsOneWidget);
    expect(find.text('Buka pengaturan'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('galeri dibatalkan: tetap di kamera dan status Kosong', (t) async {
    await pasang(t);
    await t.tap(find.text('Galeri'));
    await t.pumpAndSettle();
    expect(sumber.panggilan, 1);
    expect(kameraTampil, findsOneWidget);
    expect(pratinjau, findsNothing);
    expect(status(t), isA<Kosong>());
  });

  testWidgets('aplikasi mati saat galeri terbuka: fotonya langsung tampil', (t) async {
    sumber.tertinggal = fotoUji;
    await pasang(t, buka: false);
    expect(pratinjau, findsOneWidget);
    expect(alur.dipilih.single.path, fotoUji.path);
    expect(kamera.dibuka, 0);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(kameraTampil, findsOneWidget);
  });

  testWidgets('kamera ditutup di latar belakang dan dibuka lagi saat kembali', (t) async {
    await pasang(t);
    await siklus(t, keluar);
    expect(kamera.terbuka, 0);
    await siklus(t, masuk);
    expect(kamera.terbuka, 1);
    expect(kameraTampil, findsOneWidget);
  });

  testWidgets('kembali dari latar belakang di pratinjau tidak menyalakan kamera', (t) async {
    await pasang(t);
    await t.tap(find.bySemanticsLabel('Ambil foto daun'));
    await t.pumpAndSettle();
    await siklus(t, keluar);
    await siklus(t, masuk);
    expect(kamera.terbuka, 0);
  });

  testWidgets('keluar sebelum kamera siap: kamera tidak dibiarkan menyala', (t) async {
    kamera.tahan = Completer<void>();
    await pasang(t);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    kamera.tahan!.complete();
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-beranda')), findsOneWidget);
    expect(kamera.terbuka, 0);
  });

  testWidgets('lampu kilat menyala, mati, dan memberi tahu bila tidak ada', (t) async {
    await pasang(t);
    await t.tap(find.byTooltip('Nyalakan lampu'));
    await t.pumpAndSettle();
    expect(kamera.menyala, isTrue);
    await t.tap(find.byTooltip('Matikan lampu'));
    await t.pumpAndSettle();
    expect(kamera.menyala, isFalse);
    kamera.tanpaLampu = true;
    await t.tap(find.byTooltip('Nyalakan lampu'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Lampu kilat tidak tersedia di HP ini.'), findsOneWidget);
    expect(find.byTooltip('Nyalakan lampu'), findsOneWidget);
  });

  testWidgets('Panduan di kamera dan Panduan foto di Lainnya membuka lembar yang sama',
      (t) async {
    void tigaKartu() {
      for (final s in [
        'Cara mengambil foto daun',
        'Pilih satu daun saja',
        'Tunjukkan bercaknya',
        'Cari cahaya terang',
      ]) {
        expect(find.text(s), findsOneWidget);
      }
    }

    await pasang(t, buka: false);
    await t.tap(find.byKey(const Key('menu-lainnya')));
    await t.pumpAndSettle();
    await t.tap(find.text('Panduan foto'));
    await t.pumpAndSettle();
    tigaKartu();
    await t.tap(find.text('Mengerti'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('tombol-kamera')));
    await t.pumpAndSettle();
    await t.tap(find.text('Panduan'));
    await t.pumpAndSettle();
    tigaKartu();
  });

  testWidgets('Belum dikenali menawarkan lembar cara memotret', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.hasil, overrides: [
      alurPeriksaProvider.overrideWith(() => AlurTetap(BelumDikenali(fotoUji))),
    ]);
    await t.ensureVisible(find.text('Lihat cara mengambil foto'));
    await t.tap(find.text('Lihat cara mengambil foto'));
    await t.pumpAndSettle();
    expect(find.text('Cara mengambil foto daun'), findsOneWidget);
  });

  for (final (skala, ukuran) in [
    (1.0, const Size(360, 760)),
    (2.0, const Size(360, 640)),
  ]) {
    for (final galat in <Object?>[null, const KameraDitolak()]) {
      testWidgets('kamera ${galat == null ? 'siap' : 'ditolak'} rapi pada teks $skala',
          (t) async {
        kamera.galatBuka = galat;
        await pasang(t, skala: skala, ukuran: ukuran);
        expect(t.takeException(), isNull);
        await periksa(t);
      });
    }

    testWidgets('lembar panduan foto rapi pada teks $skala', (t) async {
      await pasang(t, skala: skala, ukuran: ukuran);
      await t.tap(find.text('Panduan'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.ensureVisible(find.text('Mengerti'));
      await t.pumpAndSettle();
      await periksa(t, kontras: skala == 2);
      await t.tap(find.text('Mengerti'));
      await t.pumpAndSettle();
      expect(find.text('Cara mengambil foto daun'), findsNothing);
    });
  }
}
