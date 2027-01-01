import 'dart:async';

import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/cuaca/cuaca.dart';
import 'package:padi_scan/features/cuaca/layanan_cuaca.dart';
import 'package:padi_scan/features/cuaca/status_cuaca.dart';

class PengaturanMemori implements PengaturanRepository {
  final isi = <Kunci, String>{};

  @override
  Future<String?> baca(Kunci k) async => isi[k];

  @override
  Future<void> tulis(Kunci k, String? nilai) async =>
      nilai == null ? isi.remove(k) : isi[k] = nilai;
}

/// Aturan umurnya sama dengan `CacheCuaca`, tanpa SQLite.
class SimpananCuacaMemori implements SimpananCuaca {
  final _isi = <String, (Map<String, Object?>, DateTime)>{};

  @override
  Future<DataCuaca> baca(Wilayah w, DateTime kini) async {
    final ada = _isi[w.id];
    if (ada == null || kini.difference(ada.$2) >= umurPrakiraanMaks) return const DataCuaca();
    final (j, diambil) = ada;
    return DataCuaca(
      kini: kini.difference(diambil) >= umurKiniMaks
          ? null
          : KondisiKini.dariJson(j['kini']! as Map<String, Object?>),
      hari: [
        for (final h in j['hari']! as List) HariPrakiraan.dariJson(h as Map<String, Object?>),
      ],
      diambil: diambil,
    );
  }

  @override
  Future<void> simpan(Wilayah w, Map<String, Object?> j, DateTime kini) async =>
      _isi[w.id] = (j, kini);
}

class LayananCuacaPalsu implements LayananCuaca {
  Object? galat;
  Completer<void>? tahan;
  int diminta = 0;
  List<Wilayah> hasil = [];
  final dicari = <String>[];

  @override
  Future<Map<String, Object?>> ambil(Wilayah w) async {
    diminta++;
    await tahan?.future;
    if (galat case final g?) throw g;
    return jawabanCuaca();
  }

  @override
  Future<List<Wilayah>> cari(String nama) async {
    dicari.add(nama);
    if (galat case final g?) throw g;
    return hasil;
  }
}

/// Jawaban perantara untuk 1 Januari 2027.
Map<String, Object?> jawabanCuaca({int umur = 0, String tempat = 'Sokaraja'}) => {
      'umur': umur,
      'tempat': tempat,
      'kini': {
        'waktu': DateTime(2027, 1, 1, 8, 30).millisecondsSinceEpoch ~/ 1000,
        'suhu': 27.2, 'terasa': 30.1, 'kode': 1006, 'teks': 'Cloudy', 'siang': 1,
        'lembap': 78, 'hujan': 5.1, 'angin': 8.3,
      },
      'hari': [
        {'tanggal': '2027-01-01', 'kode': 1183, 'teks': '', 'maks': 30, 'min': 23, 'peluang': 70},
        {'tanggal': '2027-01-02', 'kode': 1189, 'teks': '', 'maks': 28, 'min': 23, 'peluang': 85},
        {'tanggal': '2027-01-03', 'kode': 1000, 'teks': '', 'maks': 31, 'min': 24, 'peluang': 10},
      ],
    };
