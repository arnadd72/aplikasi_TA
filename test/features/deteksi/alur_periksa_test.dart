import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/deteksi/alur_periksa.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/mutu_foto.dart';
import 'package:padi_scan/features/deteksi/pemeriksaan.dart';
import 'package:padi_scan/features/deteksi/pengenal.dart';
import 'package:padi_scan/features/panduan/panduan.dart';

import '../../bantu/pasang.dart';

class PengenalPalsu implements Pengenal {
  PengenalPalsu(this.jawab);

  Future<List<double>> Function() jawab;
  int panggilan = 0;
  bool ditutup = false;

  @override
  Future<List<double>> skor(Float32List tensor) {
    expect(tensor.length, 224 * 224 * 3);
    panggilan++;
    return jawab();
  }

  @override
  Future<void> tutup() async => ditutup = true;
}

/// PNG papan catur 8×8 kotak dengan dua nilai abu-abu.
Future<Uint8List> papan(int a, int b) async {
  const n = 64;
  final piksel = Uint8List(n * n * 4);
  for (var i = 0; i < n * n; i++) {
    final v = ((i % n) ~/ 8 + (i ~/ n) ~/ 8).isEven ? a : b;
    piksel.setAll(i * 4, [v, v, v, 255]);
  }
  final selesai = Completer<ui.Image>();
  ui.decodeImageFromPixels(piksel, n, n, ui.PixelFormat.rgba8888, selesai.complete);
  final png = await (await selesai.future).toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

void main() {
  late Directory folder;
  late PengenalPalsu pengenal;
  late PemeriksaanMemori simpanan;
  late ProviderContainer c;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('sipadi');
    pengenal = PengenalPalsu(() async => [.9, .05, .03, .02]);
    simpanan = PemeriksaanMemori();
    c = ProviderContainer(overrides: [
      panduanRepositoryProvider.overrideWithValue(PanduanMemori()),
      pemeriksaanRepositoryProvider.overrideWithValue(simpanan),
      bukaPengenalProvider.overrideWithValue(() async => pengenal),
    ]);
  });
  tearDown(() {
    c.dispose();
    folder.deleteSync(recursive: true);
  });

  AlurPeriksa alur() => c.read(alurPeriksaProvider.notifier);
  StatusPeriksa status() => c.read(alurPeriksaProvider);
  Future<File> foto([int a = 60, int b = 200]) async =>
      File('${folder.path}/$a-$b.png')..writeAsBytesSync(await papan(a, b));

  test('skor tepat di ambang diterima', () async {
    pengenal.jawab = () async => [.1, ambangSkor, .1, .06411986];
    await alur().pilihFoto(await foto());
    expect(status(), isA<Siap>().having((s) => s.mutu, 'mutu', MutuFoto.baik));
    await alur().periksa();
    final s = status() as Dikenali;
    expect((s.kelas, s.skor, s.simpan), (KelasDaun.blasDaun, ambangSkor, StatusSimpan.belum));
    expect(s.panduan.kelas, KelasDaun.blasDaun);
    expect(simpanan.isi, isEmpty);
  });

  test('skor di bawah ambang tidak dikenali', () async {
    pengenal.jawab = () async => [.7358, .1, .1, .0642];
    await alur().pilihFoto(await foto());
    await alur().periksa();
    expect(status(), isA<BelumDikenali>());
    await alur().simpan();
    expect(simpanan.isi, isEmpty);
  });

  test('berkas rusak, hilang dan satu warna tidak sampai ke model', () async {
    final rusak = File('${folder.path}/rusak.heic')..writeAsBytesSync([1, 2, 3]);
    for (final f in [rusak, File('${folder.path}/hilang.jpg'), await foto(90, 90)]) {
      await alur().pilihFoto(f);
      expect(status(), isA<FotoRusak>(), reason: f.path);
      await alur().periksa();
      expect(status(), isA<FotoRusak>());
    }
    expect(pengenal.panggilan, 0);
  });

  test('foto gelap tetap bisa diperiksa', () async {
    await alur().pilihFoto(await foto(0, 20));
    expect(status(), isA<Siap>().having((s) => s.mutu, 'mutu', MutuFoto.gelap));
    await alur().periksa();
    expect(status(), isA<Dikenali>());
  });

  test('model gagal dibedakan dari belum dikenali dan bisa dicoba lagi', () async {
    pengenal.jawab = () async => throw StateError('gagal');
    await alur().pilihFoto(await foto());
    await alur().periksa();
    expect(status(), isA<Gagal>());
    pengenal.jawab = () async => [.9, .05, .03, .02];
    await alur().periksa();
    expect(status(), isA<Dikenali>());
  });

  test('skor bukan angka dianggap gagal', () async {
    pengenal.jawab = () async => List.filled(4, double.nan);
    await alur().pilihFoto(await foto());
    await alur().periksa();
    expect(status(), isA<Gagal>());
  });

  test('model gagal dibuka: percobaan berikutnya membuka ulang', () async {
    var kali = 0;
    final d = ProviderContainer(overrides: [
      panduanRepositoryProvider.overrideWithValue(PanduanMemori()),
      bukaPengenalProvider.overrideWithValue(
          () async => kali++ == 0 ? throw StateError('memori penuh') : pengenal),
    ]);
    addTearDown(d.dispose);
    final a = d.read(alurPeriksaProvider.notifier);
    await a.pilihFoto(await foto());
    await a.periksa();
    expect(d.read(alurPeriksaProvider), isA<Gagal>());
    await a.periksa();
    expect(d.read(alurPeriksaProvider), isA<Dikenali>());
  });

  test('dibatalkan saat model dibuka: model tidak dibuka dua kali', () async {
    var kali = 0;
    final terbuka = Completer<Pengenal>();
    final d = ProviderContainer(overrides: [
      panduanRepositoryProvider.overrideWithValue(PanduanMemori()),
      bukaPengenalProvider.overrideWithValue(() {
        kali++;
        return terbuka.future;
      }),
    ]);
    addTearDown(d.dispose);
    final a = d.read(alurPeriksaProvider.notifier);
    await a.pilihFoto(await foto());
    final lama = a.periksa();
    a.batal();
    await a.pilihFoto(await foto());
    final baru = a.periksa();
    terbuka.complete(pengenal);
    await Future.wait([lama, baru]);
    expect(kali, 1);
    expect(d.read(alurPeriksaProvider), isA<Dikenali>());
  });

  test('ketukan ganda hanya menjalankan model sekali', () async {
    await alur().pilihFoto(await foto());
    await Future.wait([alur().periksa(), alur().periksa()]);
    expect(pengenal.panggilan, 1);
  });

  test('batal saat memeriksa mengabaikan hasil yang datang belakangan', () async {
    final tunda = Completer<List<double>>();
    pengenal.jawab = () => tunda.future;
    await alur().pilihFoto(await foto());
    final berjalan = alur().periksa();
    expect(status(), isA<Memeriksa>());
    alur().batal();
    tunda.complete([.9, .05, .03, .02]);
    await berjalan;
    expect(status(), isA<Kosong>());
    expect(simpanan.isi, isEmpty);
  });

  test('foto baru mengalahkan foto lama yang masih dibaca', () async {
    final pertama = await foto(), kedua = await foto(0, 20);
    await Future.wait([alur().pilihFoto(pertama), alur().pilihFoto(kedua)]);
    expect((status() as Siap).foto.path, kedua.path);
  });

  test('simpan gagal lalu dicoba lagi menghasilkan satu baris', () async {
    await alur().pilihFoto(await foto());
    await alur().periksa();
    simpanan.gagal = true;
    await alur().simpan();
    expect(status(), isA<Dikenali>().having((s) => s.simpan, 'simpan', StatusSimpan.gagal));
    simpanan.gagal = false;
    await Future.wait([alur().simpan(), alur().simpan()]);
    expect((status() as Dikenali).simpan, StatusSimpan.tersimpan);
    await alur().simpan();
    expect(simpanan.isi, hasLength(1));
  });

  test('model ditutup bersama aplikasi', () async {
    await alur().pilihFoto(await foto());
    await alur().periksa();
    c.dispose();
    await Future<void>.delayed(Duration.zero);
    expect(pengenal.ditutup, isTrue);
    c = ProviderContainer();
  });
}
