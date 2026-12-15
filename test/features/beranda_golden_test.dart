import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';

import '../bantu/pasang.dart';
import 'beranda_test.dart' show isi;

/// Pembanding visual dengan mockup S01 dan S00. Gambar ditinjau manusia;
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
}
