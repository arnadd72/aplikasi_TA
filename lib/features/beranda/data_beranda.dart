import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keadaan kartu cuaca di beranda (desain S01 butir 1).
sealed class CuacaBeranda {
  const CuacaBeranda();
}

/// Belum ada lokasi atau izin lokasi ditolak.
class CuacaTanpaLokasi extends CuacaBeranda {
  const CuacaTanpaLokasi();
}

/// Data kedaluwarsa atau kuota habis.
class CuacaBelumTersedia extends CuacaBeranda {
  const CuacaBelumTersedia();
}

class CuacaTersedia extends CuacaBeranda {
  const CuacaTersedia({
    required this.lokasi,
    required this.suhuC,
    required this.tanggal,
    required this.kondisi,
    required this.ikonAset,
    required this.kelembapanPersen,
    required this.hujanMm,
    required this.anginKmj,
  });

  final String lokasi;
  final double suhuC;
  final DateTime tanggal;
  final String kondisi;
  final String ikonAset;
  final int kelembapanPersen;
  final double hujanMm;
  final double anginKmj;
}

/// Data satu kartu lahan di beranda (PRD P02).
class RingkasanLahan {
  const RingkasanLahan({
    required this.id,
    required this.nama,
    this.varietas,
    this.luasM2,
    this.tanggalTanam,
    this.fotoAset,
  });

  final String id;
  final String nama;
  final String? varietas;
  final double? luasM2;
  final DateTime? tanggalTanam;
  final String? fotoAset;
}

// shortcut: belum ada fitur cuaca, ganti di rencana 6
final cuacaBerandaProvider = Provider<CuacaBeranda>((_) => const CuacaTanpaLokasi());

// shortcut: belum ada tabel lahan, ganti di rencana 3
final lahanBerandaProvider =
    FutureProvider<List<RingkasanLahan>>((_) async => const []);

/// Jam sekarang; di-override di tes agar sapaan dan umur tanaman tetap.
final jamProvider = Provider<DateTime Function()>((_) => DateTime.now);
