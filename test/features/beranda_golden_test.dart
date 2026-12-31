import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart';
import 'package:padi_scan/features/pembuka/layar_pembuka.dart';

import '../bantu/pasang.dart';
import 'beranda_test.dart' show isi;

/// Pembanding visual dengan bagian "Beranda dan mulai" di mockup. Gambar ditinjau manusia;
/// perbarui dengan `flutter test --update-goldens` setelah perubahan tampilan.
void main() {
  Future<void> muatGambar(WidgetTester t) async {
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        final w = e.widget as Image;
        await precacheImage(w.image, e);
      }
    });
    await t.pumpAndSettle();
  }

  testWidgets('beranda', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/beranda.png'));
  });

  testWidgets('sambutan', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.sambutan);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sambutan.png'));
  });

  testWidgets('beranda offline', (t) async {
    await pasangAplikasi(t,
        overrides: isi(cuaca: const CuacaTanpaLokasi(), lahan: const []), offline: true);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/beranda_offline.png'));
  });

  testWidgets('lembar lainnya', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await muatGambar(t);
    await t.tap(find.text('Lainnya'));
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lembar_lainnya.png'));
  });

  testWidgets('info penyakit', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.penyakit);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/info_penyakit.png'));
  });

  testWidgets('detail penyakit', (t) async {
    await pasangAplikasi(t, lokasiAwal: '${Rute.penyakit}/hawar_daun_bakteri');
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/detail_penyakit.png'));
    await t.drag(find.byType(CustomScrollView), const Offset(0, -420));
    await t.pumpAndSettle();
    await t.tap(find.text('Pencegahan'));
    await t.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/detail_penyakit_gulir.png'));
  });

  for (final ms in [900, 1700, 2600]) {
    testWidgets('pembuka $ms ms', (t) async {
      t.view.physicalSize = const Size(360, 760);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(LayarPembuka(aplikasi: Completer<Widget>().future));
      await t.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await t.pump();
      await t.pump(Duration(milliseconds: ms));
      await expectLater(find.byType(LayarPembuka), matchesGoldenFile('goldens/pembuka_$ms.png'));
    });
  }
}
