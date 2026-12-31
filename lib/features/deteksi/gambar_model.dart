import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Sisi masukan model.
const int sisiModel = 224;

class GambarRgba {
  const GambarRgba(this.lebar, this.tinggi, this.piksel);

  final int lebar;
  final int tinggi;

  /// Empat byte per piksel: merah, hijau, biru, alfa.
  final Uint8List piksel;
}

class FotoTidakTerbaca implements Exception {
  const FotoTidakTerbaca();
}

/// Membaca berkas foto. Arah EXIF sudah diterapkan oleh pembaca gambar Flutter.
Future<GambarRgba> bacaGambar(Uint8List berkas) async {
  try {
    final codec = await ui.instantiateImageCodec(berkas);
    final gambar = (await codec.getNextFrame()).image;
    codec.dispose();
    final data = await gambar.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
    final hasil = GambarRgba(gambar.width, gambar.height, data!.buffer.asUint8List());
    gambar.dispose();
    return hasil;
  } catch (_) {
    throw const FotoTidakTerbaca();
  }
}

/// Mengubah ukuran dengan merata-ratakan piksel di setiap kotak asal.
GambarRgba kecilkan(GambarRgba g, int lebar, int tinggi) {
  if (g.lebar == lebar && g.tinggi == tinggi) return g;
  final hasil = Uint8List(lebar * tinggi * 4);
  for (var y = 0; y < tinggi; y++) {
    final y0 = y * g.tinggi ~/ tinggi;
    final y1 = max(y0 + 1, (y + 1) * g.tinggi ~/ tinggi);
    for (var x = 0; x < lebar; x++) {
      final x0 = x * g.lebar ~/ lebar;
      final x1 = max(x0 + 1, (x + 1) * g.lebar ~/ lebar);
      final n = (x1 - x0) * (y1 - y0);
      for (var k = 0; k < 4; k++) {
        var jumlah = 0;
        for (var j = y0; j < y1; j++) {
          for (var i = x0; i < x1; i++) {
            jumlah += g.piksel[(j * g.lebar + i) * 4 + k];
          }
        }
        hasil[(y * lebar + x) * 4 + k] = (jumlah / n).round();
      }
    }
  }
  return GambarRgba(lebar, tinggi, hasil);
}

/// Tensor RGB 0–1 sesuai praproses pelatihan (dibagi 255).
Float32List keTensor(GambarRgba g) {
  final tensor = Float32List(g.lebar * g.tinggi * 3);
  for (var i = 0, t = 0; i < g.piksel.length; i += 4) {
    tensor[t++] = g.piksel[i] / 255;
    tensor[t++] = g.piksel[i + 1] / 255;
    tensor[t++] = g.piksel[i + 2] / 255;
  }
  return tensor;
}
