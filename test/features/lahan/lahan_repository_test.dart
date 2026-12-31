import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/db/basis_data.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/pemeriksaan.dart';
import 'package:padi_scan/features/lahan/lahan.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late Directory folder;
  late Directory folderFoto;
  late File asal;
  late Database db;
  late LahanSqlite repo;

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('sipadi');
    folderFoto = Directory(join(folder.path, 'foto'));
    asal = File(join(folder.path, 'galeri.jpg'))..writeAsBytesSync([1, 2, 3]);
    db = await bukaBasisData(
        path: join(folder.path, 'uji.db'),
        pabrik: databaseFactoryFfi,
        panduanAwal: File(asetPanduan).readAsStringSync());
    repo = LahanSqlite(db, folderFoto);
  });
  tearDown(() async {
    await db.close();
    folder.deleteSync(recursive: true);
  });

  List<String> fotoTersimpan() => folderFoto.existsSync()
      ? [for (final f in folderFoto.listSync()) basename(f.path)]
      : [];

  test('lahan dengan nama saja', () async {
    await repo.simpan(const Lahan(id: 'a', nama: 'Sawah Lor'));
    final l = (await repo.semua()).single;
    expect((l.nama, l.varietas, l.luasM2, l.tanggalTanam, l.catatan, l.foto),
        ('Sawah Lor', null, null, null, null, null));
  });

  test('semua isian terbaca kembali; tanggal tanam tanpa jam', () async {
    await repo.simpan(Lahan(
        id: 'a',
        nama: 'Sawah Lor',
        varietas: 'IR64',
        luasM2: 3000,
        tanggalTanam: DateTime(2026, 11, 1),
        catatan: 'Dekat irigasi',
        foto: asal));
    final l = (await repo.semua()).single;
    expect((l.varietas, l.luasM2, l.tanggalTanam, l.catatan),
        ('IR64', 3000.0, DateTime(2026, 11, 1), 'Dekat irigasi'));
    expect(l.foto!.parent.path, folderFoto.path);
    expect(l.foto!.readAsBytesSync(), [1, 2, 3]);
    expect((await db.query('lahan')).single['tanggal_tanam'], '2026-11-01');
    expect(asal.existsSync(), isTrue);
  });

  test('ubah: urutan tetap, foto lama diganti tanpa sisa', () async {
    await repo.simpan(Lahan(id: 'a', nama: 'Lor', foto: asal));
    await repo.simpan(const Lahan(id: 'b', nama: 'Kidul'));
    final a = (await repo.semua()).first;
    await repo.simpan(Lahan(id: 'a', nama: 'Lor baru', foto: a.foto));
    expect(fotoTersimpan(), [basename(a.foto!.path)]);
    final lain = File(join(folder.path, 'lain.jpg'))..writeAsBytesSync([9]);
    await repo.simpan(Lahan(id: 'a', nama: 'Lor baru', foto: lain));
    final semua = await repo.semua();
    expect([for (final l in semua) l.nama], ['Lor baru', 'Kidul']);
    expect(semua.first.foto!.readAsBytesSync(), [9]);
    expect(fotoTersimpan(), hasLength(1));
    await repo.simpan(const Lahan(id: 'a', nama: 'Lor baru'));
    expect(fotoTersimpan(), isEmpty);
  });

  test('gagal menyimpan tidak meninggalkan salinan foto', () async {
    await expectLater(
        repo.simpan(Lahan(id: 'a', nama: ' ', foto: asal)), throwsA(isA<DatabaseException>()));
    expect(await repo.semua(), isEmpty);
    expect(fotoTersimpan(), isEmpty);
  });

  test('hapus lahan: riwayat tetap ada tanpa lahan, foto lahan terhapus', () async {
    final riwayat = PemeriksaanSqlite(db, folderFoto);
    await repo.simpan(Lahan(id: 'a', nama: 'Lor', foto: asal));
    await repo.simpan(const Lahan(id: 'b', nama: 'Kidul'));
    for (final (id, lahan) in [('1', 'a'), ('2', 'b'), ('3', null)]) {
      await riwayat.simpan(
          id: id, foto: asal, kelas: KelasDaun.blasDaun, versiPanduan: 0,
          skor: .9, waktu: DateTime(2026, 12, 1, int.parse(id)), lahanId: lahan);
    }
    await repo.hapus((await repo.semua()).first);
    expect([for (final l in await repo.semua()) l.id], ['b']);
    expect([for (final p in await riwayat.semua()) (p.id, p.lahanId)],
        [('3', null), ('2', 'b'), ('1', null)]);
    expect(fotoTersimpan(), unorderedEquals(['1.jpg', '2.jpg', '3.jpg']));
  });

  test('hasil bisa dikaitkan ke lahan lain dan dilepas', () async {
    final riwayat = PemeriksaanSqlite(db, folderFoto);
    await repo.simpan(const Lahan(id: 'a', nama: 'Lor'));
    final p = await riwayat.simpan(
        id: '1', foto: asal, kelas: KelasDaun.blasDaun, versiPanduan: 0,
        skor: .9, waktu: DateTime(2026, 12, 1));
    await riwayat.aturLahan(p, 'a');
    expect((await riwayat.semua()).single.lahanId, 'a');
    await riwayat.aturLahan(p, null);
    expect((await riwayat.semua()).single.lahanId, isNull);
  });
}
