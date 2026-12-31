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

// shortcut: belum ada fitur cuaca, ganti di rencana 6
final cuacaBerandaProvider = Provider<CuacaBeranda>((_) => const CuacaTanpaLokasi());

/// Jam sekarang; di-override di tes agar sapaan dan umur tanaman tetap.
final jamProvider = Provider<DateTime Function()>((_) => DateTime.now);
