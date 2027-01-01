import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/suara/suara.dart';

import '../../bantu/cuaca.dart';
import '../../bantu/pasang.dart';
import '../../bantu/suara.dart';

void main() {
  late MesinSuaraPalsu mesin;
  setUp(() => mesin = MesinSuaraPalsu());

  Future<void> buka(WidgetTester t, String rute, {PengaturanMemori? pengaturan}) =>
      pasangAplikasi(t,
          lokasiAwal: rute,
          pengaturan: pengaturan,
          suara: mesin);

  testWidgets('panduan dibacakan berurutan lalu tombol kembali semula', (t) async {
    await buka(t, '${Rute.penyakit}/blas_daun');
    await t.tap(find.text('Dengarkan'));
    await t.pumpAndSettle();
    expect(find.text('Hentikan'), findsOneWidget);
    expect(mesin.ucapan.single, 'Blas daun.');
    expect(mesin.laju, KecepatanSuara.sedang.laju);
    for (var i = 0; i < 40 && find.text('Hentikan').evaluate().isNotEmpty; i++) {
      mesin.lanjut();
      await t.pumpAndSettle();
    }
    expect(find.text('Dengarkan'), findsOneWidget);
    final semua = mesin.ucapan.join(' ');
    expect(semua.indexOf('Gejala'), lessThan(semua.indexOf('Penanganan')));
    expect(semua, contains('Pencegahan'));
  });

  testWidgets('dihentikan: kalimat berikutnya tidak dibacakan', (t) async {
    await buka(t, '${Rute.penyakit}/blas_daun');
    await t.tap(find.text('Dengarkan'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hentikan'));
    await t.pumpAndSettle();
    expect(find.text('Dengarkan'), findsOneWidget);
    expect(mesin.ucapan, hasLength(1));
  });

  testWidgets('pindah layar menghentikan suara', (t) async {
    await buka(t, Rute.penyakit);
    await t.tap(find.text('Blas daun'));
    await t.pumpAndSettle();
    await t.tap(find.text('Dengarkan'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Kembali'));
    await t.pumpAndSettle();
    expect(mesin.ucapan, hasLength(1));
    await t.tap(find.text('Blas daun'));
    await t.pumpAndSettle();
    expect(find.text('Dengarkan'), findsOneWidget);
  });

  testWidgets('suara tidak terpasang atau gagal: pesan, teks tetap ada', (t) async {
    await buka(t, '${Rute.penyakit}/blas_daun');
    mesin.ada = false;
    await t.tap(find.text('Dengarkan'));
    await t.pumpAndSettle();
    expect(find.text(pesanTanpaSuara), findsOneWidget);
    expect(find.text('Gejala'), findsOneWidget);
    expect(find.text('Dengarkan'), findsOneWidget);
  });

  testWidgets('kecepatan bicara tersimpan dan dipakai Coba suara', (t) async {
    final pengaturan = PengaturanMemori();
    await buka(t, Rute.profil, pengaturan: pengaturan);
    await t.scrollUntilVisible(find.text('Pelan'), 100,
        scrollable: find
            .descendant(
                of: find.byKey(const Key('gulir-profil')), matching: find.byType(Scrollable))
            .first);
    await t.tap(find.text('Pelan'));
    await t.pumpAndSettle();
    expect(pengaturan.isi[Kunci.kecepatanSuara], 'pelan');
    await t.tap(find.text('Coba suara'));
    await t.pumpAndSettle();
    expect(mesin.laju, KecepatanSuara.pelan.laju);
  });
}
