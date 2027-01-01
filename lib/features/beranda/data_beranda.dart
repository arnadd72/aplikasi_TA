import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cuaca/cuaca.dart' show DataCuaca;
import '../cuaca/status_cuaca.dart';

/// Keadaan kartu cuaca di beranda (desain S01 butir 1).
sealed class CuacaBeranda {
  const CuacaBeranda();
}

class CuacaMemuat extends CuacaBeranda {
  const CuacaMemuat();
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

final cuacaBerandaProvider = Provider<CuacaBeranda>((ref) {
  final s = ref.watch(cuacaProvider);
  return switch (s.value) {
    null => s.hasError ? const CuacaBelumTersedia() : const CuacaMemuat(),
    TanpaWilayah() => const CuacaTanpaLokasi(),
    AdaCuaca(:final wilayah, data: DataCuaca(:final kini?)) => CuacaTersedia(
        lokasi: wilayah.nama,
        suhuC: kini.suhuC,
        tanggal: ref.watch(jamProvider)(),
        kondisi: kini.kondisi.nama,
        ikonAset: kini.kondisi.gambar,
        kelembapanPersen: kini.kelembapanPersen,
        hujanMm: kini.hujanMm,
        anginKmj: kini.anginKmj,
      ),
    TidakTersedia() || AdaCuaca() => const CuacaBelumTersedia(),
  };
});

/// Jam sekarang; di-override di tes agar sapaan dan umur tanaman tetap.
final jamProvider = Provider<DateTime Function()>((_) => DateTime.now);
