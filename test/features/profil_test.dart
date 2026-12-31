import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/db/basis_data.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:padi_scan/features/profil/profil.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../bantu/pasang.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  Future<ProfilSqlite> baru() async => ProfilSqlite(await bukaBasisData(
      path: inMemoryDatabasePath,
      pabrik: databaseFactoryFfi,
      panduanAwal: File(asetPanduan).readAsStringSync()));

  test('instalasi baru: Petani, belum sambutan', () async {
    final p = await (await baru()).baca();
    expect(p.nama, 'Petani');
    expect(p.sudahSambutan, isFalse);
  });

  test('simpan lalu baca', () async {
    final r = await baru();
    await r.simpan(const Profil(nama: 'Darto', sudahSambutan: true));
    final p = await r.baca();
    expect((p.nama, p.sudahSambutan), ('Darto', true));
  });

  test('ukuran teks tersimpan; mengubah nama tidak menghapusnya', () async {
    final r = await baru();
    expect((await r.baca()).ukuranTeks, UkuranTeks.normal);
    await r.simpan(const Profil(ukuranTeks: UkuranTeks.terbesar, sudahSambutan: true));
    final c = ProviderContainer(overrides: [profilRepositoryProvider.overrideWithValue(r)]);
    addTearDown(c.dispose);
    await c.read(profilProvider.future);
    await c.read(profilProvider.notifier).ubahNama('  Sari ');
    final p = await r.baca();
    expect((p.nama, p.ukuranTeks, p.sudahSambutan), ('Sari', UkuranTeks.terbesar, true));
  });

  test('avatar tersimpan; nama yang tidak dikenal kembali ke avatar pertama', () async {
    final db = await bukaBasisData(
        path: inMemoryDatabasePath,
        pabrik: databaseFactoryFfi,
        panduanAwal: File(asetPanduan).readAsStringSync());
    final r = ProfilSqlite(db);
    expect((await r.baca()).avatar, Avatar.caping);
    await r.simpan(const Profil(avatar: Avatar.peci));
    expect((await r.baca()).avatar, Avatar.peci);
    await db.update('profil', {'avatar': 'dari_versi_baru'});
    expect((await r.baca()).avatar, Avatar.caping);
  });

  test('ada enam avatar dan semua gambarnya tersedia', () {
    expect(Avatar.values, hasLength(6));
    expect({for (final a in Avatar.values) a.label}, hasLength(6));
    for (final a in Avatar.values) {
      expect(File(a.aset).existsSync(), isTrue, reason: a.aset);
    }
  });

  test('gagal menyimpan: profil di layar tidak berubah', () async {
    final repo = ProfilMemori(const Profil(nama: 'Darto'))..gagal = true;
    final c = ProviderContainer(overrides: [profilRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    await c.read(profilProvider.future);
    await expectLater(c.read(profilProvider.notifier).ubahNama('Sari'), throwsA(anything));
    expect(c.read(profilProvider).value!.nama, 'Darto');
  });

  test('normalisasi nama', () {
    expect(normalisasiNama(null), 'Petani');
    expect(normalisasiNama('   '), 'Petani');
    expect(normalisasiNama('  Darto   Wijaya '), 'Darto Wijaya');
    expect(normalisasiNama('a' * 40), 'a' * 30);
  });

  test('selesaikanSambutan menyimpan nama yang dinormalkan', () async {
    final repo = ProfilMemori();
    final c = ProviderContainer(
        overrides: [profilRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    await c.read(profilProvider.future);
    await c.read(profilProvider.notifier).selesaikanSambutan(nama: '  ');
    expect((await repo.baca()).nama, 'Petani');
    expect(c.read(profilProvider).value!.sudahSambutan, isTrue);
  });
}
