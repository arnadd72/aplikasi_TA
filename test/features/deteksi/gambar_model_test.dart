import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/deteksi/gambar_model.dart';

void main() {
  test('gambar 224 tidak berubah dan dibagi 255', () {
    final piksel = Uint8List(224 * 224 * 4)..setAll(0, [255, 51, 0, 255]);
    final t = keTensor(kecilkan(GambarRgba(224, 224, piksel), 224, 224));
    expect(t.length, 224 * 224 * 3);
    expect(t.take(3), [1.0, closeTo(0.2, 1e-6), 0.0]);
  });

  test('pengecilan merata-ratakan area', () {
    final g = GambarRgba(2, 1, Uint8List.fromList([0, 0, 0, 255, 255, 255, 255, 255]));
    expect(kecilkan(g, 1, 1).piksel[0], closeTo(128, 1));
  });

  test('foto yang lebih kecil dari 224 tetap bisa dipakai', () {
    final g = GambarRgba(1, 1, Uint8List.fromList([10, 20, 30, 255]));
    expect(kecilkan(g, 3, 3).piksel.sublist(32), [10, 20, 30, 255]);
  });

  testWidgets('foto EXIF orientasi 6 dibaca tegak', (t) async {
    final g = await t.runAsync(
        () => bacaGambar(File('test/bantu/exif6.jpg').readAsBytesSync()));
    expect((g!.lebar, g.tinggi), (30, 40)); // berkas mentahnya 40 × 30
    expect(g.piksel[0], greaterThan(200)); // merah di atas, biru di bawah
    expect(g.piksel[(39 * 30) * 4 + 2], greaterThan(200));
  });

  testWidgets('berkas rusak melempar FotoTidakTerbaca', (t) async {
    await t.runAsync(() => expectLater(
        bacaGambar(Uint8List.fromList([1, 2, 3])), throwsA(isA<FotoTidakTerbaca>())));
  });
}
