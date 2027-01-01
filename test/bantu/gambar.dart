import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Memuat semua gambar aset di layar, yang tidak selesai di waktu tiruan.
Future<void> muatGambar(WidgetTester t) async {
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await t.pumpAndSettle();
}
