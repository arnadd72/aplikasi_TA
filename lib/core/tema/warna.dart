import 'package:flutter/painting.dart';

/// Token warna SIPADI (desain bagian 3.1). Hex hanya boleh ditulis di sini.
abstract final class Warna {
  static const primer = Color(0xFF2E7D32);
  static const diAtasPrimer = Color(0xFFFFFFFF);
  static const wadahPrimer = Color(0xFFE3F1DF);
  static const diAtasWadahPrimer = Color(0xFF1E5A23);
  static const wadahLangit = Color(0xFFE7EEFA);
  static const diAtasWadahLangit = Color(0xFF2C5BA8);
  static const permukaan = Color(0xFFFFFFFF);
  static const kartu = Color(0xFFF2F5F2);
  static const kartuTegas = Color(0xFFE8EDE9);
  static const latar = Color(0xFFEEF3EF);
  static const tinta = Color(0xFF1B211D);
  static const tintaLembut = Color(0xFF56625A);
  static const garis = Color(0xFFD5DDD7);
  static const tintaPekat = Color(0xFF1B211D);
  static const galat = Color(0xFFB3261E);
  static const langitAtas = Color(0xFFBFDDF5);
  static const langitBawah = Color(0xFFEAF3FB);
  static const bingkai = Color(0xFF5BE584);

  /// Chip abu di kartu cuaca beranda (mockup S01).
  static const abuChip = Color(0xFFEEF2EF);

  /// Lingkaran "Lainnya" di menu utama.
  static const krem = Color(0xFFF6F5EE);
}

/// Pasangan warna teks dan wadah untuk satu kondisi daun.
typedef WarnaPasangan = ({Color teks, Color wadah});

/// Warna kondisi daun (desain bagian 3.1). Selalu disertai nama dan ikon.
abstract final class WarnaKondisi {
  static const bercakCokelat = (teks: Color(0xFF7A4A1F), wadah: Color(0xFFF5EADF));
  static const blasDaun = (teks: Color(0xFFA83A2A), wadah: Color(0xFFFBE6E1));
  static const hawarDaun = (teks: Color(0xFF8A6200), wadah: Color(0xFFFCF1D2));
  static const daunSehat = (teks: Color(0xFF1E5A23), wadah: Color(0xFFE3F1DF));
  static const belumDikenali = (teks: Color(0xFF4A5866), wadah: Color(0xFFECF0F3));
  static const peringatanMutu = (teks: Color(0xFF8C5A00), wadah: Color(0xFFFFF4D6));
}
