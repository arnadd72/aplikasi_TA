import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/db/basis_data.dart';
import 'package:padi_scan/core/jaringan/jaringan.dart';
import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart' show jamProvider;
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:padi_scan/features/panduan/sinkron.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../bantu/cuaca.dart';
import '../../bantu/konten.dart';

void main() {
  setUpAll(sqfliteFfiInit);
  late Directory folder, gambar;
  late Database db;
  late PanduanSqlite repo;
  late SumberKontenPalsu sumber;
  setUp(() async {
    folder = Directory.systemTemp.createTempSync('sipadi');
    gambar = Directory(join(folder.path, 'panduan'));
    db = await bukaBasisData(
        path: '${folder.path}/uji.db',
        pabrik: databaseFactoryFfi,
        panduanAwal: File(asetPanduan).readAsStringSync());
    repo = PanduanSqlite(db);
    sumber = SumberKontenPalsu();
  });
  tearDown(() async {
    await db.close();
    folder.deleteSync(recursive: true);
  });

  const blas = KelasDaun.blasDaun;
  MesinSinkron mesin() => MesinSinkron(sumber, repo, gambar);

  group('mesin', () {
    test('versi baru aktif bersama gambarnya, versi lama tetap bisa dibaca', () async {
      final (g, bita) = gambarUji('satu', jenis: 'penanganan');
      sumber
        ..isi = [terbitan(blas, 1, ciri: 'Baru', gambar: [g])]
        ..gambarAda['drive-satu'] = bita;
      expect(await mesin().jalankan(), (baru: 1, tertunda: 0));
      final p = await repo.aktif(blas);
      expect((p.versi, p.ciri, p.terbit), (1, 'Baru', DateTime(2027, 1, 2, 8)));
      expect(p.gambar.single.jenis, JenisGambar.penanganan);
      expect(File(join(gambar.path, p.gambar.single.berkas)).readAsBytesSync(), bita);
      expect((await repo.versi(blas, 0)).ciri, isNot('Baru'));
      expect(await repo.semuaAktif(), hasLength(4));

      expect(await mesin().jalankan(), (baru: 0, tertunda: 0));
      expect(sumber.diunduh, ['drive-satu'], reason: 'tidak diunduh dua kali');
    });

    test('unduhan terputus mempertahankan versi lama, lalu berganti tepat sekali', () async {
      final (a, bitaA) = gambarUji('a');
      final (b, bitaB) = gambarUji('b');
      sumber
        ..isi = [terbitan(blas, 1, gambar: [a, b]), terbitan(KelasDaun.hawarDaun, 1)]
        ..gambarAda['drive-a'] = bitaA;
      expect(await mesin().jalankan(), (baru: 1, tertunda: 1));
      expect((await repo.aktif(blas)).versi, 0);
      expect((await repo.aktif(KelasDaun.hawarDaun)).versi, 1);

      sumber.gambarAda['drive-b'] = bitaB;
      expect(await mesin().jalankan(), (baru: 1, tertunda: 0));
      expect((await repo.aktif(blas)).versi, 1);
      expect(sumber.diunduh, ['drive-a', 'drive-b', 'drive-b']);
    });

    test('gambar yang isinya tidak cocok ditolak dan tidak tersisa', () async {
      final (g, _) = gambarUji('asli');
      sumber
        ..isi = [terbitan(blas, 1, gambar: [g])]
        ..gambarAda['drive-asli'] = gambarUji('palsu').$2;
      expect(await mesin().jalankan(), (baru: 0, tertunda: 1));
      expect((await repo.aktif(blas)).versi, 0);
      expect(gambar.existsSync() ? gambar.listSync() : [], isEmpty);
    });

    test('isi yang tidak lengkap tidak diaktifkan', () async {
      sumber.isi = [
        terbitan(blas, 1, ciri: ' '),
        PanduanTerbit(kelas: KelasDaun.hawarDaun, versi: 1, terbit: DateTime(2027), isi: {}),
      ];
      expect(await mesin().jalankan(), (baru: 0, tertunda: 2));
      expect((await repo.semuaAktif()).every((p) => p.versi == 0), isTrue);
    });

    test('gambar yang hilang dari HP diunduh lagi tanpa mengganti versi', () async {
      final (g, bita) = gambarUji('satu');
      sumber
        ..isi = [terbitan(blas, 2, gambar: [g])]
        ..gambarAda['drive-satu'] = bita;
      await mesin().jalankan();
      final f = gambar.listSync().single as File..writeAsStringSync('rusak');
      expect(await mesin().jalankan(), (baru: 1, tertunda: 0));
      expect(f.readAsBytesSync(), bita);
      expect(await db.query('panduan', where: "kelas = 'blas_daun'"), hasLength(2));
    });

    test('versi server yang lebih lama diabaikan', () async {
      sumber.isi = [terbitan(blas, 3)];
      await mesin().jalankan();
      sumber.isi = [terbitan(blas, 2, ciri: 'Lama')];
      expect(await mesin().jalankan(), (baru: 0, tertunda: 0));
      expect((await repo.aktif(blas)).versi, 3);
    });
  });

  group('pemicu', () {
    late PengaturanMemori pengaturan;
    ProviderContainer wadah({bool offline = false, bool adaSumber = true}) {
      pengaturan = PengaturanMemori();
      final c = ProviderContainer.test(overrides: [
        sumberKontenProvider.overrideWithValue(adaSumber ? sumber : null),
        panduanRepositoryProvider.overrideWithValue(repo),
        folderPanduanProvider.overrideWithValue(gambar),
        pengaturanRepositoryProvider.overrideWithValue(pengaturan),
        jamProvider.overrideWithValue(() => DateTime(2027, 1, 2, 9)),
        offlineProvider.overrideWith((_) => Stream.value(offline)),
      ]);
      c.listen(offlineProvider, (_, _) {});
      c.listen(kontenProvider, (_, _) {});
      return c;
    }

    test('berhasil mencatat waktunya dan memuat ulang panduan', () async {
      final c = wadah();
      await c.read(semuaPanduanProvider.future);
      sumber.isi = [terbitan(blas, 1, ciri: 'Baru')];
      expect(await c.read(kontenProvider.notifier).segarkan(), HasilKonten.diperbarui);
      final s = await c.read(kontenProvider.future);
      expect((s.terakhir, s.tertunda), (DateTime(2027, 1, 2, 9), 0));
      expect(pengaturan.isi[Kunci.kontenTerakhir], isNotNull);
      expect((await c.read(semuaPanduanProvider.future))[blas.index].ciri, 'Baru');
      expect(await c.read(kontenProvider.notifier).segarkan(), HasilKonten.terbaru);
    });

    test('server tidak terjangkau tidak dicatat sebagai berhasil', () async {
      final c = wadah();
      sumber.galat = const SocketException('putus');
      expect(await c.read(kontenProvider.notifier).segarkan(), HasilKonten.gagal);
      expect((await c.read(kontenProvider.future)).terakhir, isNull);
      expect(pengaturan.isi, isEmpty);
    });

    test('jumlah yang tertunda bertahan setelah aplikasi dibuka lagi', () async {
      final c = wadah();
      sumber.isi = [terbitan(blas, 1, gambar: [gambarUji('x').$1])];
      expect(await c.read(kontenProvider.notifier).segarkan(), HasilKonten.tertunda);
      c.invalidate(kontenProvider);
      expect((await c.read(kontenProvider.future)).tertunda, 1);
    });

    test('pemicu bersamaan memakai satu proses', () async {
      final c = wadah();
      sumber.tahan = Completer();
      final n = c.read(kontenProvider.notifier);
      final semua = [n.segarkan(), n.segarkan(), n.segarkan()];
      await pumpEventQueue();
      sumber.tahan!.complete();
      await Future.wait(semua);
      expect(sumber.diperiksa, 1);
    });

    test('pemicu saat proses gagal membuatnya dicoba sekali lagi', () async {
      final c = wadah();
      sumber
        ..tahan = Completer()
        ..galat = const SocketException('putus');
      final n = c.read(kontenProvider.notifier);
      final a = n.segarkan();
      await pumpEventQueue();
      unawaited(n.segarkan());
      sumber.tahan!.complete();
      await a;
      expect(sumber.diperiksa, 2);
    });

    test('tanpa jaringan atau tanpa layanan, server tidak dihubungi', () async {
      var c = wadah(offline: true);
      await c.read(offlineProvider.future);
      expect(await c.read(kontenProvider.notifier).segarkan(), HasilKonten.gagal);
      c = wadah(adaSumber: false);
      expect(await c.read(kontenProvider.notifier).segarkan(), HasilKonten.gagal);
      expect(sumber.diperiksa, 0);
    });
  });

  testWidgets('kegagalan dicoba lagi dengan jeda bertahap sampai dijeda', (t) async {
    final c = ProviderContainer.test(overrides: [
      sumberKontenProvider.overrideWithValue(sumber..galat = const SocketException('x')),
      panduanRepositoryProvider.overrideWithValue(repo),
      folderPanduanProvider.overrideWithValue(gambar),
      pengaturanRepositoryProvider.overrideWithValue(PengaturanMemori()),
      offlineProvider.overrideWith((_) => Stream.value(false)),
    ]);
    final n = c.read(kontenProvider.notifier);
    await n.segarkan();
    await t.pump(const Duration(seconds: 30));
    expect(sumber.diperiksa, 2);
    await t.pump(const Duration(seconds: 30));
    expect(sumber.diperiksa, 2);
    await t.pump(const Duration(seconds: 30));
    expect(sumber.diperiksa, 3);
    n.jeda();
    await t.pump(const Duration(hours: 1));
    expect(sumber.diperiksa, 3);
  });
}
