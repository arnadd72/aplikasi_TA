import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/tentang/layar_tentang.dart';

import '../../bantu/pasang.dart';

void main() {
  test('versi sama dengan pubspec', () {
    expect(File('pubspec.yaml').readAsStringSync(),
        contains(RegExp('^version: ${RegExp.escape(versiAplikasi)}\\+', multiLine: true)));
  });

  testWidgets('petunjuk mulai ketukan ketiga, ketukan kelima membuka admin', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.tentang);
    final versi = find.text('1.0.0 · model 4063fa01');
    for (final petunjuk in [null, null, '2 ketukan lagi', '1 ketukan lagi']) {
      await t.tap(versi);
      await t.pumpAndSettle();
      expect(find.textContaining('ketukan lagi'), petunjuk == null ? findsNothing : findsOneWidget);
      if (petunjuk != null) expect(find.text(petunjuk), findsOneWidget);
    }
    await t.tap(versi);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-tentang')), findsNothing);
  });

  testWidgets('lisensi aset bisa dibaca', (t) async {
    daftarkanLisensi();
    final paket = await t.runAsync(() async => [
          await for (final l in LicenseRegistry.licenses) ...l.packages,
        ]);
    expect(paket, containsAll(['Fluent Emoji', 'Material Symbols', 'Plus Jakarta Sans', 'Foto']));
  });

  testWidgets('teks 2x tetap muat', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.tentang, skalaTeks: 2);
    await t.drag(find.byType(ListView), const Offset(0, -3000));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
