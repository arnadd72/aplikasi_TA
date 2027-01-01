import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/db/basis_data.dart';
import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/cadangan/cadangan.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/pemeriksaan.dart';
import 'package:padi_scan/features/lahan/lahan.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:padi_scan/features/profil/profil.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Satu HP: basis data dan foldernya sendiri.
class Hp {
  Hp(this.folder, this.db)
      : cadangan = CadanganSqlite(db, data: folder, cache: Directory(join(folder.path, 'cache')));

  final Directory folder;
  final Database db;
  final CadanganSqlite cadangan;

  Directory get foto => Directory(join(folder.path, 'foto'));
  LahanSqlite get lahan => LahanSqlite(db, foto);
  PemeriksaanSqlite get pemeriksaan => PemeriksaanSqlite(db, foto);
  PengaturanSqlite get pengaturan => PengaturanSqlite(db);
  List<String> get isiFoto =>
      foto.existsSync() ? (foto.listSync().map((f) => basename(f.path)).toList()..sort()) : [];

  Future<void> periksa(String id, {String? lahanId, KelasDaun kelas = KelasDaun.blasDaun}) async {
    final f = File(join(folder.path, 'kamera-$id.jpg'))..writeAsStringSync('foto $id');
    await pemeriksaan.simpan(
        id: id,
        foto: f,
        kelas: kelas,
        versiPanduan: 0,
        skor: .9,
        waktu: DateTime(2026, 12, 15, 8),
        lahanId: lahanId);
    f.deleteSync();
  }
}

void main() {
  sqfliteFfiInit();
  late Directory akar;
  final hp = <Hp>[];

  Future<Hp> buatHp() async {
    final d = Directory(join(akar.path, 'hp${hp.length}'))..createSync();
    final db = await bukaBasisData(
        panduanAwal: File(asetPanduan).readAsStringSync(),
        path: join(d.path, 'sipadi.db'),
        pabrik: databaseFactoryFfi);
    hp.add(Hp(d, db));
    return hp.last;
  }

  /// Dua pemeriksaan, satu lahan berfoto, profil dan pengaturan terisi.
  Future<Hp> hpAsal() async {
    final h = await buatHp();
    final gambar = File(join(h.folder.path, 'sawah.jpg'))..writeAsStringSync('sawah');
    await h.lahan.simpan(Lahan(
        id: 'l1',
        nama: 'Sawah utara',
        luasM2: 3000,
        tanggalTanam: DateTime(2026, 11, 2),
        foto: gambar));
    await h.periksa('a', lahanId: 'l1');
    await h.periksa('b', kelas: KelasDaun.daunSehat);
    await ProfilSqlite(h.db).simpan(const Profil(
        nama: 'Darto', sudahSambutan: true, ukuranTeks: UkuranTeks.besar, avatar: Avatar.caping));
    await h.pengaturan.tulis(Kunci.kecepatanSuara, 'pelan');
    await h.pengaturan.tulis(Kunci.kontenTerakhir, '123');
    return h;
  }

  setUp(() => akar = Directory.systemTemp.createTempSync('cadangan'));
  tearDown(() async {
    for (final h in hp) {
      await h.db.close();
    }
    hp.clear();
    akar.deleteSync(recursive: true);
  });

  /// Menulis ulang ZIP setelah [ubah] mengganti isi atau berkasnya.
  Future<File> palsukan(
      File zip, void Function(Map<String, dynamic> isi, Map<String, List<int>> berkas) ubah) async {
    final arsip = ZipDecoder().decodeBytes(zip.readAsBytesSync());
    final berkas = {
      for (final f in arsip.files)
        if (f.name != 'cadangan.json') f.name: f.content.toList(),
    };
    final isi = jsonDecode(utf8.decode(arsip.find('cadangan.json')!.content))
        as Map<String, dynamic>;
    ubah(isi, berkas);
    final baru = Archive()..add(ArchiveFile.string('cadangan.json', jsonEncode(isi)));
    berkas.forEach((n, b) => baru.add(ArchiveFile.bytes(n, b)));
    return File(join(akar.path, 'palsu.zip'))..writeAsBytesSync(ZipEncoder().encode(baru));
  }

  test('pindah ke HP lain: data, foto dan hubungannya sama', () async {
    final asal = await hpAsal();
    final c = await asal.cadangan.buat();
    expect(c.pemeriksaan, 2);

    final tujuan = await buatHp();
    for (final id in ['x', 'y', 'z']) {
      await tujuan.periksa(id);
    }
    await tujuan.pengaturan.tulis(Kunci.kontenTerakhir, '456');
    // Dua kali: tidak ada data ganda (U30).
    for (var i = 0; i < 2; i++) {
      final isi = await tujuan.cadangan.periksa(c.zip);
      expect(isi.jumlah, (lahan: 1, pemeriksaan: 2));
      expect(isi.foto, 3);
      expect(await tujuan.cadangan.isiHp(), (lahan: i, pemeriksaan: 3 - i));
      await tujuan.cadangan.pulihkan(isi);
    }

    final semua = {for (final p in await tujuan.pemeriksaan.semua()) p.id: p};
    expect(semua.keys, unorderedEquals(['a', 'b']));
    expect(semua['a']!.foto.readAsStringSync(), 'foto a');
    expect(semua['a']!.lahanId, 'l1');
    final l = (await tujuan.lahan.semua()).single;
    expect((l.nama, l.luasM2, l.tanggalTanam), ('Sawah utara', 3000, DateTime(2026, 11, 2)));
    expect(l.foto!.readAsStringSync(), 'sawah');
    expect(tujuan.isiFoto, hasLength(3), reason: 'foto lama dibuang');
    final profil = await ProfilSqlite(tujuan.db).baca();
    expect((profil.nama, profil.ukuranTeks, profil.sudahSambutan),
        ('Darto', UkuranTeks.besar, true));
    expect(await tujuan.pengaturan.baca(Kunci.kecepatanSuara), 'pelan');
    expect(await tujuan.pengaturan.baca(Kunci.kontenTerakhir), '456');
    expect(await tujuan.pengaturan.baca(Kunci.cadanganTerakhir),
        '${c.dibuat.millisecondsSinceEpoch}');
    expect(Directory(join(tujuan.folder.path, 'pulih')).existsSync(), isFalse);
  });

  test('panduan lama ikut, panduan aktif di HP tujuan tetap', () async {
    final asal = await hpAsal();
    final v0 = (await asal.db.query('panduan', where: "kelas = 'blas_daun'")).single;
    final isi3 = jsonDecode(v0['isi_json']! as String) as Map<String, dynamic>
      ..['gambar'] = ['abc.jpg'];
    await asal.db.update('panduan', {'aktif': 0}, where: "kelas = 'blas_daun'");
    await asal.db.insert('panduan', {...v0, 'versi': 3, 'isi_json': jsonEncode(isi3)});
    await asal.db.update('pemeriksaan', {'versi_panduan': 3}, where: "id = 'a'");
    File(join(asal.folder.path, 'panduan', 'abc.jpg'))
      ..createSync(recursive: true)
      ..writeAsStringSync('gambar');

    final tujuan = await buatHp();
    final c = await asal.cadangan.buat();
    await tujuan.cadangan.pulihkan(await tujuan.cadangan.periksa(c.zip));
    final repo = PanduanSqlite(tujuan.db);
    expect((await repo.aktif(KelasDaun.blasDaun)).versi, 0);
    expect((await repo.versi(KelasDaun.blasDaun, 3)).gambar.single.berkas, 'abc.jpg');
    expect(File(join(tujuan.folder.path, 'panduan', 'abc.jpg')).readAsStringSync(), 'gambar');
  });

  test('foto yang hilang dari HP tidak menggagalkan cadangan', () async {
    final asal = await hpAsal();
    File(join(asal.foto.path, 'a.jpg')).deleteSync();
    final tujuan = await buatHp();
    final c = await asal.cadangan.buat();
    await tujuan.cadangan.pulihkan(await tujuan.cadangan.periksa(c.zip));
    expect(await tujuan.pemeriksaan.semua(), hasLength(2));
  });

  test('cadangan rusak atau berbahaya ditolak tanpa menyentuh data', () async {
    final asal = await hpAsal();
    final zip = (await asal.cadangan.buat()).zip;
    final tujuan = await buatHp();
    await tujuan.periksa('x');

    Map<String, dynamic> baris(Map<String, dynamic> isi, String t, [int i = 0]) =>
        ((isi['data'] as Map)[t] as List)[i] as Map<String, dynamic>;
    final kasus = <String, void Function(Map<String, dynamic>, Map<String, List<int>>)>{
      'format lain': (i, _) => i['format'] = 'lain',
      'versi baru': (i, _) => i['versi'] = 2,
      'foto berubah': (_, b) => b['foto/a.jpg'] = utf8.encode('foto z'),
      'foto hilang': (_, b) => b.remove('foto/a.jpg'),
      'jalur keluar': (i, b) {
        b['foto/../../jahat.jpg'] = b.remove('foto/a.jpg')!;
        final berkas = i['berkas'] as Map;
        berkas['foto/../../jahat.jpg'] = berkas.remove('foto/a.jpg');
        baris(i, 'pemeriksaan')['foto'] = '../../jahat.jpg';
      },
      'id berupa jalur': (i, _) => baris(i, 'lahan')['id'] = '../l1',
      'lahan tidak ada': (i, _) => baris(i, 'pemeriksaan')['lahan_id'] = 'l9',
      'panduan tidak ada': (i, _) => baris(i, 'pemeriksaan')['versi_panduan'] = 9,
      'id ganda': (i, _) => baris(i, 'pemeriksaan', 1)['id'] = 'a',
      'skor salah': (i, _) => baris(i, 'pemeriksaan')['skor'] = 2,
      'kolom hilang': (i, _) => (i['data'] as Map).remove('lahan'),
    };
    for (final MapEntry(:key, :value) in kasus.entries) {
      final palsu = await palsukan(zip, value);
      await expectLater(
          tujuan.cadangan.periksa(palsu), throwsA(isA<CadanganDitolak>()), reason: key);
    }
    final potong = zip.readAsBytesSync();
    for (final isi in [<int>[], utf8.encode('bukan zip'), potong.sublist(0, potong.length ~/ 2)]) {
      final f = File(join(akar.path, 'r.zip'))..writeAsBytesSync(isi);
      await expectLater(tujuan.cadangan.periksa(f), throwsA(isA<CadanganDitolak>()));
    }
    expect((await tujuan.pemeriksaan.semua()).single.foto.readAsStringSync(), 'foto x');
    expect(akar.listSync(recursive: true).where((f) => f.path.contains('jahat')), isEmpty);
    expect(Directory(join(tujuan.folder.path, 'pulih')).existsSync(), isFalse);
  });

  test('pemulihan gagal di tengah: data dan foto semula utuh', () async {
    final asal = await hpAsal();
    final zip = (await asal.cadangan.buat()).zip;
    final tujuan = await buatHp();
    await tujuan.periksa('x');
    await tujuan.db.execute("CREATE TRIGGER tolak BEFORE INSERT ON pemeriksaan "
        "BEGIN SELECT RAISE(ABORT, 'penuh'); END");
    final isi = await tujuan.cadangan.periksa(zip);
    await expectLater(tujuan.cadangan.pulihkan(isi), throwsA(isA<DatabaseException>()));
    expect((await tujuan.pemeriksaan.semua()).single.foto.readAsStringSync(), 'foto x');
    expect(tujuan.isiFoto, ['x.jpg']);
    expect((await ProfilSqlite(tujuan.db).baca()).nama, 'Petani');
  });

  test('pemulihan terputus dibersihkan saat aplikasi dibuka lagi', () async {
    final h = await hpAsal();
    final semula = h.isiFoto;
    File(join(h.foto.path, 'c9-sisa.jpg')).writeAsStringSync('sisa');
    await h.cadangan.rapikanBilaTerputus();
    expect(h.isiFoto, contains('c9-sisa.jpg'), reason: 'tidak ada pemulihan yang terputus');
    Directory(join(h.folder.path, 'pulih')).createSync();
    await h.cadangan.rapikanBilaTerputus();
    expect(h.isiFoto, semula);
    expect(Directory(join(h.folder.path, 'pulih')).existsSync(), isFalse);
  });

  test('ZIP tidak memuat cache cuaca atau data di luar data petani', () async {
    final h = await hpAsal();
    await h.db.insert('cache_cuaca',
        {'lokasi_id': 'x', 'jenis': 'kini', 'isi_json': '{}', 'diambil_ms': 1});
    final arsip = ZipDecoder().decodeBytes((await h.cadangan.buat()).zip.readAsBytesSync());
    final isi = jsonDecode(utf8.decode(arsip.find('cadangan.json')!.content)) as Map;
    expect((isi['data'] as Map).keys,
        unorderedEquals(['profil', 'pengaturan', 'lahan', 'pemeriksaan', 'panduan']));
    expect((isi['data'] as Map)['pengaturan'], {'kecepatanSuara': 'pelan'});
    expect(arsip.files, hasLength(4));
  });
}
