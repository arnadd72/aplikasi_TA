import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/admin/drive.dart';
import 'package:padi_scan/features/admin/layanan_admin.dart';
import 'package:padi_scan/features/admin/penerbitan.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/panduan/draf_panduan.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:path/path.dart' show join;

import '../../bantu/admin.dart';
import '../../bantu/konten.dart';

void main() {
  const k = KelasDaun.blasDaun;
  late Directory folder;
  late SumberKontenPalsu konten;
  late LayananAdminPalsu layanan;
  late PenyimpanPalsu drive;
  late DrafPanduan draf;
  late List<String> langkah;

  Penerbitan terbitkan({int dasar = 0, int? pulihkan}) => Penerbitan(
      layanan: layanan,
      penyimpan: drive,
      sumber: konten,
      folder: folder,
      draf: draf,
      versiDasar: dasar,
      dipulihkanDari: pulihkan,
      jeda: Duration.zero);
  Future<PanduanTerbit> jalan(Penerbitan p) =>
      p.jalankan((t, n, m) => langkah.add('${t.name} $n/$m'));

  /// Menaruh foto baru di HP admin dan di draf.
  void fotoBaru(String isi) {
    final (j, bita) = gambarUji(isi);
    File(join(folder.path, j['berkas'] as String)).writeAsBytesSync(bita);
    draf.gambar.add(GambarPanduan.dariJson({...j}..remove('fileId')));
  }

  setUp(() {
    folder = Directory.systemTemp.createTempSync('terbit');
    konten = SumberKontenPalsu();
    layanan = LayananAdminPalsu(konten, akun: const SesiAdmin(email: 'a@b.c'));
    drive = PenyimpanPalsu(konten);
    draf = DrafPanduan.dariJson(isiBawaan(k));
    langkah = [];
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('foto diunggah, dibuka, diperiksa, lalu terbit sebagai versi 1', () async {
    fotoBaru('a');
    final p = await jalan(terbitkan());
    expect(p.versi, 1);
    expect(drive.catatan, ['unggah berkas-1', 'bagikan berkas-1']);
    expect(langkah,
        ['unggah 0/1', 'unggah 1/1', 'periksa 0/1', 'periksa 1/1', 'terbit 0/1']);
    final g = GambarPanduan.dariJson((p.isi['gambar'] as List).last);
    expect((g.fileId, g.kunci), ('berkas-1', 'kunci-berkas-1'));
    expect(layanan.isiDraf, isEmpty);
  });

  test('hanya teks yang berubah: Drive tidak disentuh', () async {
    draf.ciri = 'Baru';
    await jalan(terbitkan());
    expect(drive.catatan, isEmpty);
  });

  test('draf yang kurang tidak mengunggah apa pun', () async {
    fotoBaru('a');
    draf.penanganan.first.sumber = null;
    await expectLater(jalan(terbitkan()), throwsFormatException);
    expect(drive.catatan, isEmpty);
  });

  test('unggahan kedua putus: yang pertama tidak diunggah ulang', () async {
    fotoBaru('a');
    fotoBaru('b');
    final p = terbitkan();
    final asli = layanan.simpanDraf;
    await asli(k, draf.keJson(), 0);
    drive.galatUnggah = null;
    // Unggahan pertama berhasil, lalu jaringan putus.
    await expectLater(
        p.jalankan((t, n, m) {
          if (t == TahapTerbit.unggah && n == 1) drive.galatUnggah = putus;
        }),
        throwsA(putus));
    expect(konten.isi, isEmpty);
    drive.galatUnggah = null;
    await jalan(p);
    expect(drive.catatan.where((c) => c.startsWith('unggah')), hasLength(2));
  });

  test('gambar tetap tidak terbaca: batal terbit dan akses ditutup lagi', () async {
    fotoBaru('a');
    drive.tetapTertutup = true;
    await expectLater(jalan(terbitkan()), throwsA(isA<GambarTidakTerbaca>()));
    expect(konten.isi, isEmpty);
    expect(drive.catatan.last, 'cabut berkas-1');
  });

  test('berbagi dilarang akun Google', () async {
    fotoBaru('a');
    drive.galatBagi = const BerbagiDitolak();
    await expectLater(jalan(terbitkan()), throwsA(isA<BerbagiDitolak>()));
    expect(konten.isi, isEmpty);
    expect(layanan.isiDraf[k], isNotNull);
  });

  test('admin lain lebih dulu terbit: draf tetap ada, gambar baru ditutup', () async {
    fotoBaru('a');
    layanan.catat(terbitan(k, 1));
    await expectLater(
        jalan(terbitkan()), throwsA(isA<VersiBerubah>().having((e) => e.versi, 'versi', 1)));
    expect(layanan.isiDraf[k], isNotNull);
    expect(drive.catatan.last, 'cabut berkas-1');
  });

  test('gambar milik versi terbit tidak pernah ditutup', () async {
    final (j, bita) = gambarUji('lama');
    layanan.catat(terbitan(k, 1, gambar: [j]));
    draf.gambar
      ..clear()
      ..add(GambarPanduan.dariJson(j));
    drive.berkas['drive-lama'] = bita; // Aksesnya ditutup orang di luar aplikasi.
    await expectLater(jalan(terbitkan()), throwsA(isA<VersiBerubah>()));
    expect(drive.catatan, ['bagikan drive-lama']);
  });

  test('jawaban server hilang tetapi sudah terbit: tidak terbit dua kali', () async {
    layanan.jawabanHilang = putus;
    final p = await jalan(terbitkan());
    expect(p.versi, 1);
    expect(konten.isi.single.versi, 1);
  });

  test('status belum pasti diperiksa dulu saat dicoba lagi', () async {
    final p = terbitkan();
    await expectLater(
        p.jalankan((t, n, m) {
          if (t == TahapTerbit.terbit) layanan.galat = putus;
        }),
        throwsA(putus));
    layanan.galat = null;
    layanan.catat(terbitan(k, 1), id: p.id); // Ternyata permintaannya sampai.
    expect((await jalan(p)).versi, 1);
    expect(layanan.isiArsip, hasLength(1));
  });

  test('pemulihan terbit sebagai versi baru dan tidak menghapus draf', () async {
    layanan
      ..catat(terbitan(k, 1))
      ..catat(terbitan(k, 2));
    await layanan.simpanDraf(k, draf.keJson(), 2);
    final p = await jalan(terbitkan(dasar: 2, pulihkan: 1));
    expect(p.versi, 3);
    expect(layanan.isiAktivitas.first.tindakan, 'memulihkan Blas daun v1 menjadi v3');
    expect(layanan.isiDraf[k], isNotNull);
  });

  test('foto yang dipilih di HP lain tidak bisa diterbitkan dari sini', () async {
    fotoBaru('a');
    folder.listSync().single.deleteSync();
    await expectLater(jalan(terbitkan()), throwsA(isA<GambarTidakAda>()));
  });
}
