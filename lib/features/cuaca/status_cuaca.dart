import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/pengaturan/pengaturan.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import 'cuaca.dart';
import 'layanan_cuaca.dart';

sealed class StatusCuaca {
  const StatusCuaca();
}

class TanpaWilayah extends StatusCuaca {
  const TanpaWilayah();
}

/// Ada wilayah, tetapi tidak ada data yang masih berlaku.
class TidakTersedia extends StatusCuaca {
  const TidakTersedia(this.wilayah);

  final Wilayah wilayah;
}

class AdaCuaca extends StatusCuaca {
  const AdaCuaca(this.wilayah, this.data);

  final Wilayah wilayah;
  final DataCuaca data;
}

/// Di-override di `main` dengan cache SQLite.
abstract interface class SimpananCuaca {
  Future<DataCuaca> baca(Wilayah w, DateTime kini);
  Future<void> simpan(Wilayah w, Map<String, Object?> j, DateTime kini);
}

final simpananCuacaProvider =
    Provider<SimpananCuaca>((_) => throw UnimplementedError('simpananCuacaProvider'));

final cuacaProvider = AsyncNotifierProvider<CuacaNotifier, StatusCuaca>(CuacaNotifier.new,
    retry: (_, _) => null);

/// Data tersimpan tampil dulu, lalu diperbarui bila umurnya 15 menit (PRD
/// bagian 5). Kegagalan tidak pernah menjadi galat: cuaca bukan fitur utama.
class CuacaNotifier extends AsyncNotifier<StatusCuaca> {
  Future<void>? _jalan;

  PengaturanRepository get _pengaturan => ref.read(pengaturanRepositoryProvider);
  SimpananCuaca get _simpanan => ref.read(simpananCuacaProvider);
  DateTime get _kini => ref.read(jamProvider)();

  @override
  Future<StatusCuaca> build() async {
    final s = await _pengaturan.baca(Kunci.wilayahCuaca);
    if (s == null) return const TanpaWilayah();
    final w = Wilayah.dariJson(jsonDecode(s) as Map<String, Object?>);
    final lama = await _simpanan.baca(w, _kini);
    if (lama.kini == null) return _ambil(w);
    if (!_segar(lama)) Future(segarkan).ignore();
    return AdaCuaca(w, lama);
  }

  bool _segar(DataCuaca d) => d.kini != null && _kini.difference(d.diambil!) < umurSegar;

  Future<StatusCuaca> _ambil(Wilayah w) async {
    try {
      final j = await ref.read(layananCuacaProvider).ambil(w);
      await _simpanan.simpan(w, j, _kini);
    } catch (e) {
      debugPrint('Cuaca tidak terambil: ${e.runtimeType}');
    }
    final d = await _simpanan.baca(w, _kini);
    return d.kosong ? TidakTersedia(w) : AdaCuaca(w, d);
  }

  /// Dipanggil saat layar dibuka, aplikasi aktif lagi, atau internet pulih.
  /// [paksa] untuk tombol "Coba lagi".
  Future<void> segarkan({bool paksa = false}) =>
      _jalan ??= _segarkan(paksa).whenComplete(() => _jalan = null);

  Future<void> _segarkan(bool paksa) async {
    final w = switch (await future) {
      TanpaWilayah() => null,
      TidakTersedia(:final wilayah) || AdaCuaca(:final wilayah) => wilayah,
    };
    if (w == null) return;
    if (!paksa && _segar(await _simpanan.baca(w, _kini))) return;
    final baru = await _ambil(w);
    // Wilayah bisa diganti selagi menunggu.
    if (ref.mounted && identical(_wilayahKini, w)) state = AsyncData(baru);
  }

  Wilayah? get _wilayahKini => switch (state.value) {
        TidakTersedia(:final wilayah) || AdaCuaca(:final wilayah) => wilayah,
        _ => null,
      };

  Future<void> pilih(Wilayah w) async {
    await _pengaturan.tulis(Kunci.wilayahCuaca, jsonEncode(w.keJson()));
    ref.invalidateSelf();
    await future;
  }

  /// Memakai lokasi HP. Melempar [LokasiDitolak] atau [LokasiMati].
  Future<void> pakaiLokasi() async {
    final (lat, lon) = await ref.read(cariLokasiProvider)();
    final titik = Wilayah(nama: '', lat: lat, lon: lon, dariGps: true);
    // Nama tempat datang bersama cuacanya, jadi cukup satu permintaan.
    final j = await ref.read(layananCuacaProvider).ambil(titik);
    final w = Wilayah(nama: j['tempat']! as String, lat: lat, lon: lon, dariGps: true);
    await _simpanan.simpan(w, j, _kini);
    await pilih(w);
  }
}
