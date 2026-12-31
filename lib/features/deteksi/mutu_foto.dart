import 'gambar_model.dart';

enum MutuFoto { baik, kosong, gelap, terang, buram }

// shortcut: batas sementara, kalibrasi dengan foto lapangan sebelum pengujian akhir.
const int _nilaiGelap = 30;
const int _nilaiTerang = 240;
const double _porsiMaks = 0.6;
const double _ketajamanMin = 40;

/// Kosong menghentikan pemeriksaan; gelap, terang dan buram hanya peringatan
/// (PRD 3.1). Warna daun tidak dinilai, jadi daun kuning atau cokelat aman.
MutuFoto nilaiMutu(GambarRgba asli) {
  if (_satuWarna(asli)) return MutuFoto.kosong;
  const n = 256;
  final p = kecilkan(asli, n, n).piksel;
  final terang = List<double>.generate(
      n * n, (i) => .299 * p[i * 4] + .587 * p[i * 4 + 1] + .114 * p[i * 4 + 2]);
  if (terang.where((v) => v < _nilaiGelap).length > _porsiMaks * n * n) return MutuFoto.gelap;
  if (terang.where((v) => v > _nilaiTerang).length > _porsiMaks * n * n) return MutuFoto.terang;

  // Variansi Laplacian: foto tajam punya banyak perubahan mendadak.
  var jumlah = 0.0, kuadrat = 0.0;
  for (var y = 1; y < n - 1; y++) {
    for (var x = 1; x < n - 1; x++) {
      final i = y * n + x;
      final l = terang[i - 1] + terang[i + 1] + terang[i - n] + terang[i + n] - 4 * terang[i];
      jumlah += l;
      kuadrat += l * l;
    }
  }
  const banyak = (n - 2) * (n - 2);
  final rata = jumlah / banyak;
  return kuadrat / banyak - rata * rata < _ketajamanMin ? MutuFoto.buram : MutuFoto.baik;
}

bool _satuWarna(GambarRgba g) {
  for (var i = 4; i < g.piksel.length; i++) {
    if (g.piksel[i] != g.piksel[i - 4]) return false;
  }
  return true;
}
