import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/db/basis_data.dart';
import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/cuaca/cuaca.dart';
import 'package:padi_scan/features/cuaca/kondisi.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../bantu/cuaca.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  Future<Database> db() => bukaBasisData(
      path: inMemoryDatabasePath,
      pabrik: databaseFactoryFfi,
      panduanAwal: File(asetPanduan).readAsStringSync());

  final w = Wilayah(nama: 'Sokaraja', lat: -7.45678, lon: 109.28912);
  final t0 = DateTime(2027, 1, 1, 8, 30);

  test('koordinat dibulatkan ke 1 km', () {
    expect((w.lat, w.lon, w.id), (-7.46, 109.29, '-7.46,109.29'));
    final ulang = Wilayah.dariJson(
        jsonDecode(jsonEncode(w.keJson())) as Map<String, Object?>);
    expect((ulang.nama, ulang.id, ulang.dariGps), ('Sokaraja', w.id, false));
  });

  test('disimpan lalu dibaca', () async {
    final c = CacheCuaca(await db());
    await c.simpan(w, jawabanCuaca(), t0);
    final d = await c.baca(w, t0.add(const Duration(minutes: 5)));
    expect((d.kini!.suhuC, d.kini!.terasaC, d.kini!.kondisi.nama), (27.2, 30.1, 'Berawan'));
    expect(d.hari.map((h) => h.kondisi.nama), ['Hujan ringan', 'Hujan sedang', 'Cerah']);
    expect(d.diambil, t0);
  });

  test('umur di perantara ikut dihitung', () async {
    final c = CacheCuaca(await db());
    await c.simpan(w, jawabanCuaca(umur: 600), t0);
    expect((await c.baca(w, t0)).diambil, t0.subtract(const Duration(minutes: 10)));
  });

  test('kondisi kini hilang setelah 60 menit, prakiraan setelah 24 jam', () async {
    final basis = await db();
    final c = CacheCuaca(basis);
    await c.simpan(w, jawabanCuaca(), t0);
    Future<DataCuaca> pada(Duration d) => c.baca(w, t0.add(d));

    expect((await pada(const Duration(minutes: 59))).kini, isNotNull);
    final sejam = await pada(const Duration(minutes: 60));
    expect((sejam.kini, sejam.hari.length), (null, 3));
    expect(await basis.query('cache_cuaca'), hasLength(1));
    // Lewat tengah malam, hari kemarin tidak ditampilkan lagi.
    expect((await pada(const Duration(hours: 20))).hari, hasLength(2));
    expect((await pada(const Duration(hours: 24))).kosong, isTrue);
    expect(await basis.query('cache_cuaca'), isEmpty);
  });

  test('jam HP dimundurkan: data dari masa depan tidak dipakai', () async {
    final c = CacheCuaca(await db());
    await c.simpan(w, jawabanCuaca(), t0);
    expect((await c.baca(w, t0.subtract(const Duration(days: 1)))).kosong, isTrue);
  });

  test('jawaban rusak tidak menimpa data yang ada', () async {
    final c = CacheCuaca(await db());
    await c.simpan(w, jawabanCuaca(), t0);
    final rusak = jawabanCuaca()..['hari'] = [{'tanggal': 'besok'}];
    await expectLater(c.simpan(w, rusak, t0), throwsA(anything));
    expect((await c.baca(w, t0)).hari, hasLength(3));
  });

  test('semua gambar kondisi tersedia, malam memakai bulan', () {
    for (final kode in [1000, 1003, 1006, 1030, 1183, 1189, 1276, 9999]) {
      final k = Kondisi.dariKode(kode, teksAsli: 'Snow');
      expect(File(k.gambar).existsSync(), isTrue, reason: k.gambar);
    }
    expect(Kondisi.dariKode(1000, malam: true, teksAsli: '').gambar, contains('bulan'));
    expect(Kondisi.dariKode(1213, teksAsli: 'Light snow').nama, 'Light snow');
  });

  test('kabut asap dan debu dari WeatherAPI tampil dalam bahasa Indonesia', () {
    String nama(int kode) => Kondisi.dariKode(kode, teksAsli: 'ASLI').nama;
    expect(nama(1012), 'Udara kabur');
    for (final kode in [1033, 1036, 1039, 1042]) {
      expect(nama(kode), 'Kabut asap', reason: '$kode');
    }
    for (final kode in [1015, 1018, 1045, 1048]) {
      expect(nama(kode), 'Berdebu', reason: '$kode');
    }
    for (final kode in [1021, 1024, 1027]) {
      expect(nama(kode), 'Badai debu', reason: '$kode');
    }
  });

  test('pengaturan ditulis, diganti, lalu dihapus', () async {
    final p = PengaturanSqlite(await db());
    expect(await p.baca(Kunci.wilayahCuaca), isNull);
    await p.tulis(Kunci.wilayahCuaca, 'a');
    await p.tulis(Kunci.wilayahCuaca, 'b');
    expect(await p.baca(Kunci.wilayahCuaca), 'b');
    await p.tulis(Kunci.wilayahCuaca, null);
    expect(await p.baca(Kunci.wilayahCuaca), isNull);
  });
}
