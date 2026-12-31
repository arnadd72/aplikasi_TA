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
  static const wadahPeringatan = Color(0xFFFFF4D6);
  static const diAtasWadahPeringatan = Color(0xFF8C5A00);
  static const langitAtas = Color(0xFFBFDDF5);
  static const langitBawah = Color(0xFFEAF3FB);
  /// Peneduh S02: gelap di atas dan bawah, bening di tengah.
  static const gelapKamera = [
    Color(0xB31B211D),
    Color(0x001B211D),
    Color(0x001B211D),
    Color(0x9E1B211D),
    Color(0xE61B211D),
  ];
  static const bingkai = Color(0xFF5BE584);

  /// Lingkaran "Lainnya" di menu utama.
  static const krem = Color(0xFFF6F5EE);

  /// Kartu, tile dan chip putih di atas foto header.
  static const putihKartu = Color(0xDBFFFFFF);
  static const putihChip = Color(0xE6FFFFFF);
  static const putihLayang = Color(0xF0FFFFFF);

  /// Lapisan belakang gelombang di S00.
  static const pematang = Color(0xEBDCEFD2);

  /// Navigasi bawah berbahan kaca (desain 3.3).
  static const tintaKaca = Color(0xFF323C35);
  static const kaca = [Color(0x9EFFFFFF), Color(0x61FFFFFF), Color(0x85FFFFFF)];
  static const tepiKaca = Color(0x171B211D);
  static const bayanganKaca = Color(0x2E1B211D);
  static const bayanganKamera = Color(0x471B211D);

  /// Skeleton (desain 7.4).
  static const skeleton = Color(0xFFE1E7E2);
  static const kilau = [Color(0x00FFFFFF), Color(0xBFFFFFFF), Color(0x00FFFFFF)];

  /// Lembar bawah: tirai di belakangnya dan pegangannya.
  static const tirai = Color(0x730F1411);
  static const pegangan = Color(0xFFC3CCC5);

  /// Lapisan gelap di puncak foto, di belakang status bar.
  static const gelapFoto = [Color(0x9E1B211D), Color(0x001B211D)];
}

/// Warna adegan splash (desain bagian 6, Splash). Hijaunya lebih cerah daripada
/// logo supaya terlihat di langit gelap.
abstract final class WarnaPembuka {
  static const malam = Color(0xFF0A2B27);
  static const tulisan = Color(0xFFFFFFFF);
  static const bulirBawah = [Color(0xFFF7A414), Color(0xFFE87F0C)];
  static const bulirTengah = [Color(0xFFFBB416), Color(0xFFF39A12)];
  static const bulirPucuk = [Color(0xFFFFC52A), Color(0xFFF8AC14)];
  static const daunKiriBelakang = [Color(0xFF2FD79A), Color(0xFF14B08F)];
  static const daunKiriDepan = [Color(0xFF7DF29B), Color(0xFF4CC94C)];
  static const daunTengahBelakang = [Color(0xFF45E394), Color(0xFF17B893)];
  static const daunTengahDepan = [Color(0xFF18AE92), Color(0xFF0C7F76)];
  static const pita = [Color(0xFF35DDA6), Color(0xFF12A08A)];
}

/// Pasangan warna teks dan wadah untuk satu kondisi daun.
typedef WarnaPasangan = ({Color teks, Color wadah});

/// Warna kondisi daun dan pita keterangan (desain bagian 3.1). Selalu disertai nama dan ikon.
abstract final class WarnaKondisi {
  static const bercakCokelat = (teks: Color(0xFF7A4A1F), wadah: Color(0xFFF5EADF));
  static const blasDaun = (teks: Color(0xFFA83A2A), wadah: Color(0xFFFBE6E1));
  static const hawarDaun = (teks: Color(0xFF8A6200), wadah: Color(0xFFFCF1D2));
  static const daunSehat = (teks: Color(0xFF1E5A23), wadah: Color(0xFFE3F1DF));
  static const belumDikenali = (teks: Color(0xFF4A5866), wadah: Color(0xFFECF0F3));
  static const peringatanMutu = (teks: Color(0xFF8C5A00), wadah: Color(0xFFFFF4D6));
  static const info = (teks: Warna.diAtasWadahLangit, wadah: Warna.wadahLangit);
  static const galat = (teks: Warna.galat, wadah: Color(0xFFFCE8E6));
}
