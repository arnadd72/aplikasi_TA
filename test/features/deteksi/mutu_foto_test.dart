import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/deteksi/gambar_model.dart';
import 'package:padi_scan/features/deteksi/mutu_foto.dart';

GambarRgba gambar(List<int> Function(int x, int y) warna) {
  const n = 256;
  final p = Uint8List(n * n * 4);
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      p.setAll((y * n + x) * 4, [...warna(x, y), 255]);
    }
  }
  return GambarRgba(n, n, p);
}

/// Pola kotak 8 piksel dari dua warna.
GambarRgba kotak(List<int> a, List<int> b) =>
    gambar((x, y) => (x ~/ 8 + y ~/ 8).isEven ? a : b);

void main() {
  test('satu warna penuh dianggap kosong', () {
    expect(nilaiMutu(gambar((_, _) => [90, 140, 60])), MutuFoto.kosong);
  });
  test('foto gelap', () {
    expect(nilaiMutu(kotak([0, 0, 0], [20, 20, 20])), MutuFoto.gelap);
  });
  test('foto terlalu terang', () {
    expect(nilaiMutu(kotak([242, 242, 242], [255, 255, 255])), MutuFoto.terang);
  });
  test('gradasi halus dianggap buram', () {
    expect(nilaiMutu(gambar((x, _) => [60 + x ~/ 2, 60 + x ~/ 2, 60 + x ~/ 2])),
        MutuFoto.buram);
  });
  test('foto tajam', () {
    expect(nilaiMutu(kotak([60, 60, 60], [200, 200, 200])), MutuFoto.baik);
  });
  test('daun cokelat dan kuning tidak ditolak', () {
    expect(nilaiMutu(kotak([120, 70, 30], [210, 180, 60])), MutuFoto.baik);
  });
}
