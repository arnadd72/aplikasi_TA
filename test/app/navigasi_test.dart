import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../bantu/pasang.dart';

void main() {
  testWidgets('lima slot navigasi dengan label', (t) async {
    await pasangAplikasi(t);
    for (final l in ['Beranda', 'Lahan', 'Riwayat', 'Profil']) {
      expect(
          find.descendant(
              of: find.byKey(const Key('navigasi-bawah')), matching: find.text(l)),
          findsOneWidget);
    }
    expect(find.bySemanticsLabel('Periksa daun'), findsOneWidget);
  });

  testWidgets('tombol kamera membuka Periksa daun tanpa navigasi bawah', (t) async {
    await pasangAplikasi(t);
    await t.tap(find.bySemanticsLabel('Periksa daun'));
    await t.pumpAndSettle();
    expect(find.text('Periksa daun'), findsWidgets);
    expect(find.byKey(const Key('navigasi-bawah')), findsNothing);
  });

  testWidgets('Kembali dari tab Lahan membuka Beranda', (t) async {
    await pasangAplikasi(t);
    await t.tap(find.descendant(
        of: find.byKey(const Key('navigasi-bawah')), matching: find.text('Lahan')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-beranda')), findsNothing);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-beranda')), findsOneWidget);
  });

  testWidgets('Android: framework menangani Kembali di tab selain Beranda', (t) async {
    final nilai = <bool>[];
    final kurir = t.binding.defaultBinaryMessenger;
    kurir.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'SystemNavigator.setFrameworkHandlesBack') nilai.add(c.arguments as bool);
      return null;
    });
    addTearDown(() => kurir.setMockMethodCallHandler(SystemChannels.platform, null));
    await pasangAplikasi(t);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final nav = find.byKey(const Key('navigasi-bawah'));
    await t.tap(find.descendant(of: nav, matching: find.text('Lahan')));
    await t.pumpAndSettle();
    expect(nilai.last, isTrue, reason: '$nilai');
    await t.tap(find.descendant(of: nav, matching: find.text('Beranda')));
    await t.pumpAndSettle();
    expect(nilai.last, isFalse, reason: '$nilai');
  });

  testWidgets('skala teks dibatasi 2,0; label navigasi 1,3', (t) async {
    await pasangAplikasi(t, skalaTeks: 3.0);
    final layar = t.element(find.byKey(const Key('layar-beranda')));
    expect(MediaQuery.textScalerOf(layar).scale(10), 20);
    final nav = t.element(find.byKey(const Key('navigasi-bawah')));
    expect(MediaQuery.textScalerOf(nav).scale(10), 13);
  });

  testWidgets('bilah navigasi setinggi 72', (t) async {
    await pasangAplikasi(t);
    expect(t.getSize(find.byKey(const Key('navigasi-bawah'))).height, 72);
  });
}
