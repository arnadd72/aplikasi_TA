import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'cuaca.dart';

/// Alamat perantara cuaca (`server/cuaca`), diisi saat membangun aplikasi:
/// `--dart-define=SIPADI_CUACA=https://…`. Kunci WeatherAPI hanya ada di sana.
const alamatCuaca = String.fromEnvironment('SIPADI_CUACA');

abstract interface class LayananCuaca {
  /// Jawaban mentah untuk [CacheCuaca.simpan].
  Future<Map<String, Object?>> ambil(Wilayah w);

  /// Kecamatan atau kota di Indonesia yang namanya cocok.
  Future<List<Wilayah>> cari(String nama);
}

class LayananCuacaHttp implements LayananCuaca {
  const LayananCuacaHttp(this.alamat);

  final String alamat;

  @override
  Future<Map<String, Object?>> ambil(Wilayah w) =>
      _ambil('cuaca', {'lat': '${w.lat}', 'lon': '${w.lon}'});

  @override
  Future<List<Wilayah>> cari(String nama) async => [
        for (final h in (await _ambil('wilayah', {'cari': nama}))['hasil']! as List)
          Wilayah.dariJson(h as Map<String, Object?>),
      ];

  Future<Map<String, Object?>> _ambil(String jalur, Map<String, String> isi) async {
    if (alamat.isEmpty) throw const HttpException('Alamat cuaca belum diisi');
    final klien = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      return await () async {
        final minta =
            await klien.getUrl(Uri.parse('$alamat/$jalur').replace(queryParameters: isi));
        final jawab = await minta.close();
        final teks = await utf8.decodeStream(jawab);
        if (jawab.statusCode != 200) throw HttpException('Cuaca: ${jawab.statusCode}');
        return jsonDecode(teks) as Map<String, Object?>;
      }()
          .timeout(const Duration(seconds: 15));
    } finally {
      klien.close(force: true);
    }
  }
}

final layananCuacaProvider =
    Provider<LayananCuaca>((_) => const LayananCuacaHttp(alamatCuaca));

/// Petani menolak izin lokasi. [selamanya]: hanya bisa diubah di pengaturan HP.
class LokasiDitolak implements Exception {
  const LokasiDitolak({this.selamanya = false});

  final bool selamanya;
}

/// Tombol Lokasi di HP sedang mati.
class LokasiMati implements Exception {
  const LokasiMati();
}

typedef CariLokasi = Future<(double lat, double lon)> Function();

final cariLokasiProvider = Provider<CariLokasi>((_) => _lokasiHp);

/// Lokasi perkiraan; aplikasi tidak meminta izin lokasi presisi.
Future<(double, double)> _lokasiHp() async {
  if (!await Geolocator.isLocationServiceEnabled()) throw const LokasiMati();
  var izin = await Geolocator.checkPermission();
  if (izin == LocationPermission.denied) izin = await Geolocator.requestPermission();
  if (izin == LocationPermission.denied) throw const LokasiDitolak();
  if (izin == LocationPermission.deniedForever) throw const LokasiDitolak(selamanya: true);
  final p = await Geolocator.getLastKnownPosition() ??
      await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 20)));
  return (p.latitude, p.longitude);
}
