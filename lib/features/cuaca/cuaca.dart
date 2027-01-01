import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'kondisi.dart';
import 'status_cuaca.dart' show SimpananCuaca;

/// Batas dari ketentuan WeatherAPI (PRD bagian 5).
const umurSegar = Duration(minutes: 15);
const umurKiniMaks = Duration(minutes: 60);
const umurPrakiraanMaks = Duration(hours: 24);

/// Tempat yang cuacanya dilihat petani.
class Wilayah {
  Wilayah({
    required this.nama,
    required double lat,
    required double lon,
    this.daerah,
    this.dariGps = false,
  })  : lat = _bulat(lat),
        lon = _bulat(lon);

  factory Wilayah.dariJson(Map<String, Object?> j) => Wilayah(
        nama: j['nama']! as String,
        daerah: j['daerah'] as String?,
        lat: (j['lat']! as num).toDouble(),
        lon: (j['lon']! as num).toDouble(),
        dariGps: j['gps'] == true,
      );

  /// Dua desimal, kira-kira 1 km: cukup untuk cuaca, tetapi tidak menunjukkan
  /// letak sawah yang sebenarnya.
  static double _bulat(double x) => (x * 100).round() / 100;

  final String nama;
  final String? daerah;
  final double lat;
  final double lon;
  final bool dariGps;

  String get id => '$lat,$lon';

  Map<String, Object?> keJson() =>
      {'nama': nama, 'daerah': daerah, 'lat': lat, 'lon': lon, 'gps': dariGps};
}

class KondisiKini {
  const KondisiKini({
    required this.waktu,
    required this.suhuC,
    required this.terasaC,
    required this.kondisi,
    required this.kelembapanPersen,
    required this.hujanMm,
    required this.anginKmj,
  });

  factory KondisiKini.dariJson(Map<String, Object?> j) => KondisiKini(
        waktu: DateTime.fromMillisecondsSinceEpoch((j['waktu']! as int) * 1000),
        suhuC: (j['suhu']! as num).toDouble(),
        terasaC: (j['terasa']! as num).toDouble(),
        kondisi: Kondisi.dariKode(j['kode']! as int,
            malam: j['siang'] == 0, teksAsli: j['teks']! as String),
        kelembapanPersen: (j['lembap']! as num).round(),
        hujanMm: (j['hujan']! as num).toDouble(),
        anginKmj: (j['angin']! as num).toDouble(),
      );

  /// Waktu pengamatan dari WeatherAPI.
  final DateTime waktu;
  final double suhuC;
  final double terasaC;
  final Kondisi kondisi;
  final int kelembapanPersen;
  final double hujanMm;
  final double anginKmj;
}

class HariPrakiraan {
  const HariPrakiraan({
    required this.tanggal,
    required this.kondisi,
    required this.maksC,
    required this.minC,
    required this.peluangHujanPersen,
  });

  factory HariPrakiraan.dariJson(Map<String, Object?> j) => HariPrakiraan(
        tanggal: DateTime.parse(j['tanggal']! as String),
        kondisi: Kondisi.dariKode(j['kode']! as int, teksAsli: j['teks']! as String),
        maksC: (j['maks']! as num).toDouble(),
        minC: (j['min']! as num).toDouble(),
        peluangHujanPersen: (j['peluang']! as num).round(),
      );

  final DateTime tanggal;
  final Kondisi kondisi;
  final double maksC;
  final double minC;
  final int peluangHujanPersen;
}

/// Cuaca satu wilayah. [kini] bisa sudah kedaluwarsa selagi [hari] masih berlaku.
class DataCuaca {
  const DataCuaca({this.kini, this.hari = const [], this.diambil});

  final KondisiKini? kini;
  final List<HariPrakiraan> hari;

  /// Kapan [kini], atau [hari] bila itu saja yang ada, diambil dari WeatherAPI.
  final DateTime? diambil;

  bool get kosong => kini == null && hari.isEmpty;
}

class CacheCuaca implements SimpananCuaca {
  CacheCuaca(this._db);

  final Database _db;

  /// Data yang masih berlaku untuk [w]. Yang kedaluwarsa dihapus, juga milik
  /// wilayah lain. Waktu dari masa depan (jam HP dimundurkan) dianggap kedaluwarsa.
  @override
  Future<DataCuaca> baca(Wilayah w, DateTime kini) async {
    final ms = kini.millisecondsSinceEpoch;
    await _db.delete('cache_cuaca',
        where: "diambil_ms > ? OR diambil_ms <= ? - CASE jenis WHEN 'kini' THEN ? ELSE ? END",
        whereArgs: [ms, ms, umurKiniMaks.inMilliseconds, umurPrakiraanMaks.inMilliseconds]);
    final baris = {
      for (final b in await _db.query('cache_cuaca', where: 'lokasi_id = ?', whereArgs: [w.id]))
        b['jenis']! as String: b,
    };
    Object? isi(String jenis) => switch (baris[jenis]?['isi_json']) {
          final String s => jsonDecode(s),
          _ => null,
        };
    final waktu = (baris['kini'] ?? baris['prakiraan'])?['diambil_ms'] as int?;
    final hariIni = DateTime(kini.year, kini.month, kini.day);
    return DataCuaca(
      kini: switch (isi('kini')) {
        final Map<String, Object?> j => KondisiKini.dariJson(j),
        _ => null,
      },
      hari: [
        for (final j in isi('prakiraan') as List? ?? const [])
          HariPrakiraan.dariJson(j as Map<String, Object?>),
      ].where((h) => !h.tanggal.isBefore(hariIni)).toList(),
      diambil: waktu == null ? null : DateTime.fromMillisecondsSinceEpoch(waktu),
    );
  }

  /// [j] adalah jawaban perantara (`server/cuaca/worker.js`).
  @override
  Future<void> simpan(Wilayah w, Map<String, Object?> j, DateTime kini) async {
    final diambil = kini.subtract(Duration(seconds: (j['umur']! as num).round()));
    // Diurai dulu, supaya jawaban yang rusak tidak pernah tersimpan.
    final isiKini = j['kini']! as Map<String, Object?>;
    final isiHari = j['hari']! as List;
    KondisiKini.dariJson(isiKini);
    for (final h in isiHari) {
      HariPrakiraan.dariJson(h as Map<String, Object?>);
    }
    await _db.transaction((t) async {
      for (final (jenis, isi) in [('kini', isiKini as Object), ('prakiraan', isiHari)]) {
        await t.insert(
            'cache_cuaca',
            {
              'lokasi_id': w.id,
              'jenis': jenis,
              'isi_json': jsonEncode(isi),
              'diambil_ms': diambil.millisecondsSinceEpoch,
            },
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }
}
