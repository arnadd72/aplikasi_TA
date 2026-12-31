import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/db/basis_data.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/pemeriksaan.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late Directory folder;
  late Directory folderFoto;
  late File asal;
  late Database db;
  final waktu = DateTime(2026, 12, 31, 8, 14);

  Future<Database> buka() => bukaBasisData(
      path: join(folder.path, 'uji.db'),
      pabrik: databaseFactoryFfi,
      panduanAwal: File(asetPanduan).readAsStringSync());

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('sipadi');
    folderFoto = Directory(join(folder.path, 'foto'));
    asal = File(join(folder.path, 'galeri.jpg'))..writeAsBytesSync([1, 2, 3]);
    db = await buka();
  });
  tearDown(() async {
    await db.close();
    folder.deleteSync(recursive: true);
  });

  Future<Pemeriksaan> simpan({File? foto, int versiPanduan = 0, String id = 'a'}) =>
      PemeriksaanSqlite(db, folderFoto).simpan(
        id: id,
        foto: foto ?? asal,
        kelas: KelasDaun.blasDaun,
        versiPanduan: versiPanduan,
        skor: 0.9234567,
        waktu: waktu,
      );

  List<String> fotoTersimpan() => folderFoto.existsSync()
      ? [for (final f in folderFoto.listSync()) basename(f.path)]
      : [];

  test('hasil tersimpan tetap sama setelah aplikasi dibuka ulang', () async {
    await simpan();
    await db.close();
    db = await buka();
    final p = (await PemeriksaanSqlite(db, folderFoto).semua()).single;
    expect((p.id, p.kelas, p.versiPanduan, p.skor, p.waktu),
        ('a', KelasDaun.blasDaun, 0, 0.9234567, waktu));
    expect(p.foto.readAsBytesSync(), [1, 2, 3]);
    expect(asal.existsSync(), isTrue);
  });

  test('versi panduan tidak ada: tanpa baris dan tanpa sisa foto', () async {
    await expectLater(simpan(versiPanduan: 9), throwsA(isA<DatabaseException>()));
    expect(await PemeriksaanSqlite(db, folderFoto).semua(), isEmpty);
    expect(fotoTersimpan(), isEmpty);
    expect(asal.existsSync(), isTrue);
  });

  test('foto asal hilang: tanpa baris', () async {
    await expectLater(simpan(foto: File(join(folder.path, 'hilang.jpg'))),
        throwsA(isA<FileSystemException>()));
    expect(await PemeriksaanSqlite(db, folderFoto).semua(), isEmpty);
    expect(fotoTersimpan(), isEmpty);
  });

  test('id yang sama disimpan dua kali: satu baris, foto pertama tetap', () async {
    await simpan();
    final lain = File(join(folder.path, 'lain.jpg'))..writeAsBytesSync([9]);
    final p = await simpan(foto: lain);
    expect(await PemeriksaanSqlite(db, folderFoto).semua(), hasLength(1));
    expect(p.foto.readAsBytesSync(), [1, 2, 3]);
  });

  test('urut dari yang terbaru', () async {
    await simpan();
    await PemeriksaanSqlite(db, folderFoto).simpan(
        id: 'b', foto: asal, kelas: KelasDaun.daunSehat, versiPanduan: 0,
        skor: .8, waktu: waktu.add(const Duration(hours: 1)));
    expect([for (final p in await PemeriksaanSqlite(db, folderFoto).semua()) p.id], ['b', 'a']);
  });

  test('hapus: baris dan salinan fotonya hilang, foto asal dan hasil lain tetap', () async {
    final repo = PemeriksaanSqlite(db, folderFoto);
    final a = await simpan();
    await simpan(id: 'b');
    await repo.hapus(a);
    expect([for (final p in await repo.semua()) p.id], ['b']);
    expect(fotoTersimpan(), ['b.jpg']);
    expect(asal.existsSync(), isTrue);
  });

  test('hapus tetap berhasil bila fotonya sudah tidak ada', () async {
    final a = await simpan();
    a.foto.deleteSync();
    await PemeriksaanSqlite(db, folderFoto).hapus(a);
    expect(await PemeriksaanSqlite(db, folderFoto).semua(), isEmpty);
  });
}
