import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/db/basis_data.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:padi_scan/features/profil/profil.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final panduanAwal = File(asetPanduan).readAsStringSync();

/// Mengembalikan basis data ke bentuk sebelum skema 6.
Future<void> buangSkema6(Database db) async {
  await db.execute('DROP TABLE cache_cuaca');
  await db.execute('DROP TABLE pengaturan');
}

void main() {
  setUpAll(sqfliteFfiInit);
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('sipadi'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<Database> buka(String json) => bukaBasisData(
      path: '${folder.path}/uji.db', pabrik: databaseFactoryFfi, panduanAwal: json);

  test('pemasangan baru berisi empat panduan aktif versi 0', () async {
    final db = await buka(panduanAwal);
    addTearDown(db.close);
    final semua = await PanduanSqlite(db).semuaAktif();
    expect(semua.map((p) => p.kelas), KelasDaun.values);
    expect(semua.every((p) => p.versi == 0), isTrue);
    expect((await PanduanSqlite(db).aktif(KelasDaun.blasDaun)).sumber.single.lembaga,
        'BPTP Gorontalo');
  });

  test('pembaruan dari skema 1 mempertahankan nama petani', () async {
    final lama = await databaseFactoryFfi.openDatabase('${folder.path}/uji.db',
        options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, _) async {
              await db.execute("CREATE TABLE profil (id INTEGER PRIMARY KEY, "
                  "nama TEXT NOT NULL, sudah_sambutan INTEGER NOT NULL)");
              await db.insert('profil', {'id': 1, 'nama': 'Sari', 'sudah_sambutan': 1});
            }));
    await lama.close();
    final db = await buka(panduanAwal);
    addTearDown(db.close);
    final p = await ProfilSqlite(db).baca();
    expect((p.nama, p.sudahSambutan, p.ukuranTeks), ('Sari', true, UkuranTeks.normal));
    expect(await PanduanSqlite(db).semuaAktif(), hasLength(4));
  });

  test('pembaruan dari skema 2 mempertahankan profil dan panduan', () async {
    // Skema 2 = skema sekarang tanpa kolom ukuran_teks dan avatar.
    final lama = await buka(panduanAwal);
    await lama.update('profil', {'nama': 'Sari', 'sudah_sambutan': 1});
    await lama.execute('ALTER TABLE profil DROP COLUMN ukuran_teks');
    await lama.execute('ALTER TABLE profil DROP COLUMN avatar');
    await lama.execute('DROP TABLE lahan');
    await buangSkema6(lama);
    await lama.setVersion(2);
    await lama.close();
    final db = await buka(panduanAwal);
    addTearDown(db.close);
    final p = await ProfilSqlite(db).baca();
    expect((p.nama, p.sudahSambutan, p.ukuranTeks), ('Sari', true, UkuranTeks.normal));
    expect(await PanduanSqlite(db).semuaAktif(), hasLength(4));
  });

  test('pembaruan dari skema 3 mempertahankan ukuran teks', () async {
    // Skema 3 = skema sekarang tanpa kolom avatar.
    final lama = await buka(panduanAwal);
    await lama.update('profil', {'nama': 'Sari', 'ukuran_teks': 'besar'});
    await lama.execute('ALTER TABLE profil DROP COLUMN avatar');
    await lama.execute('DROP TABLE lahan');
    await buangSkema6(lama);
    await lama.setVersion(3);
    await lama.close();
    final db = await buka(panduanAwal);
    addTearDown(db.close);
    final p = await ProfilSqlite(db).baca();
    expect((p.nama, p.ukuranTeks, p.avatar), ('Sari', UkuranTeks.besar, Avatar.caping));
  });

  test('kelas yang hilang membatalkan seluruh pengisian', () async {
    final data = jsonDecode(panduanAwal) as Map<String, dynamic>;
    (data['panduan'] as List).removeLast();
    await expectLater(buka(jsonEncode(data)), throwsA(anything));
    // Percobaan berikutnya dengan isi lengkap tetap berhasil dari awal.
    final db = await buka(panduanAwal);
    addTearDown(db.close);
    expect(await PanduanSqlite(db).semuaAktif(), hasLength(4));
  });

  test('pembaruan dari skema 4 menambah tabel lahan tanpa menyentuh riwayat', () async {
    final lama = await buka(panduanAwal);
    await lama.insert('pemeriksaan', {
      'id': 'a', 'kelas': 'blas_daun', 'versi_panduan': 0, 'foto': 'a.jpg',
      'skor': .9, 'model_id': 'm', 'waktu_ms': 1,
    });
    await lama.execute('DROP TABLE lahan');
    await buangSkema6(lama);
    await lama.setVersion(4);
    await lama.close();
    final db = await buka(panduanAwal);
    addTearDown(db.close);
    expect(await db.query('lahan'), isEmpty);
    expect((await db.query('pemeriksaan')).single['lahan_id'], isNull);
  });

  test('pembaruan dari skema 5 menambah cuaca dan pengaturan tanpa menyentuh lahan', () async {
    final lama = await buka(panduanAwal);
    await lama.insert('lahan', {'id': 'a', 'nama': 'Sawah Lor'});
    await buangSkema6(lama);
    await lama.setVersion(5);
    await lama.close();
    final db = await buka(panduanAwal);
    addTearDown(db.close);
    expect((await db.query('lahan')).single['nama'], 'Sawah Lor');
    expect(await db.query('cache_cuaca'), isEmpty);
    expect(await db.query('pengaturan'), isEmpty);
  });

  test('hanya satu versi aktif per kelas', () async {
    final db = await buka(panduanAwal);
    addTearDown(db.close);
    final baris = (await db.query('panduan', limit: 1)).single;
    await expectLater(db.insert('panduan', {...baris, 'versi': 1}),
        throwsA(isA<DatabaseException>()));
  });

  test('versi lama tetap bisa dibaca setelah panduan baru aktif', () async {
    final db = await buka(panduanAwal);
    addTearDown(db.close);
    final lama = (await db.query('panduan', where: "kelas = 'blas_daun'")).single;
    await db.update('panduan', {'aktif': 0}, where: "kelas = 'blas_daun'");
    await db.insert('panduan', {...lama, 'versi': 1});
    final repo = PanduanSqlite(db);
    expect((await repo.aktif(KelasDaun.blasDaun)).versi, 1);
    expect((await repo.versi(KelasDaun.blasDaun, 0)).versi, 0);
  });

  group('isi panduan awal', () {
    final semua = bacaPanduanAwal(panduanAwal);

    test('setiap anjuran penyakit punya sumber lengkap dan gambar ada', () {
      for (final p in semua) {
        for (final g in p.gambar) {
          expect(File(g.berkas).existsSync(), isTrue, reason: g.berkas);
        }
        expect(p.gambar.length, inInclusiveRange(1, 3));
        if (p.kelas == KelasDaun.daunSehat) continue;
        for (final l in [...p.penanganan, ...p.pencegahan]) {
          final s = p.sumber[l.sumber!];
          expect(s.judul, isNotEmpty);
          expect(s.lembaga, isNotEmpty);
          expect(Uri.parse(s.tautan).isScheme('https'), isTrue);
        }
      }
    });

    test('daun sehat tanpa penyebab', () {
      expect(semua.last.kelas, KelasDaun.daunSehat);
      expect(semua.last.penyebab, isNull);
    });

    test('tanpa pengendalian kimia', () {
      expect(panduanAwal.toLowerCase(),
          isNot(matches(RegExp('fungisida|bakterisida|pestisida|ml/l|dosis'))));
    });
  });
}
