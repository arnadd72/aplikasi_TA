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
    expect(find.text('Arahkan satu daun ke dalam bingkai'), findsWidgets);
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

  testWidgets('bilah kaca melayang di atas area aman, kamera sejajar di dalamnya', (t) async {
    await pasangAplikasi(t);
    final bilah = find.byKey(const Key('navigasi-bawah'));
    expect(t.getRect(bilah), const Rect.fromLTWH(12, 760 - 12 - 56, 336, 56));
    final kamera = t.getRect(find.byKey(const Key('tombol-kamera')));
    expect(kamera.size, const Size(48, 48));
    expect(kamera.center, t.getRect(bilah).center);
    expect(find.descendant(of: bilah, matching: find.byType(BackdropFilter)), findsOneWidget);

    t.view.padding = const FakeViewPadding(top: 24, bottom: 48);
    await t.pumpAndSettle();
    expect(t.getRect(bilah).bottom, 760 - 48 - 12);
  });

  testWidgets('kontras tinggi: bilah putih tanpa buram', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pasangAplikasi(t);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('kamera mengecil saat ditekan lalu kembali', (t) async {
    await pasangAplikasi(t);
    double skala() => t
        .widget<ScaleTransition>(find.ancestor(
            of: find.byKey(const Key('tombol-kamera')), matching: find.byType(ScaleTransition)).first)
        .scale
        .value;
    final jari = await t.startGesture(t.getCenter(find.byKey(const Key('tombol-kamera'))));
    await t.pump(const Duration(milliseconds: 120));
    await t.pump(const Duration(milliseconds: 400));
    expect(skala(), closeTo(0.88, 0.01));
    await jari.cancel();
    await t.pumpAndSettle();
    expect(skala(), closeTo(1, 0.01));
  });
}
