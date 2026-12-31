import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/pembuka/layar_pembuka.dart';
import 'package:padi_scan/features/sambutan/logo_sipadi.dart';

const _app = MaterialApp(home: Center(child: LogoSipadi(ukuran: 38)));

void main() {
  final adegan = find.byKey(const Key('adegan-pembuka'));

  Future<void> pasang(WidgetTester t, Future<Widget> app) async {
    t.view.physicalSize = const Size(360, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(LayarPembuka(aplikasi: app));
    await t.pump();
  }

  testWidgets('berjalan 2,1 detik lalu membuka aplikasi', (t) async {
    await pasang(t, Future.value(_app));
    await t.pump(const Duration(milliseconds: 2000));
    expect(adegan, findsOneWidget);
    await t.pump(const Duration(milliseconds: 150));
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    await t.pump();
    expect(adegan, findsNothing);
    expect(find.byType(LogoSipadi), findsOneWidget);
  });

  testWidgets('satu ketukan melewati', (t) async {
    await pasang(t, Future.value(_app));
    await t.pump(const Duration(milliseconds: 300));
    await t.tapAt(const Offset(180, 600));
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    await t.pump(const Duration(milliseconds: 20));
    expect(adegan, findsNothing);
  });

  testWidgets('data lambat: menunggu, dan ketukan sebelum siap tetap diingat', (t) async {
    final app = Completer<Widget>();
    await pasang(t, app.future);
    await t.tapAt(const Offset(180, 600));
    await t.pump(const Duration(seconds: 5));
    expect(adegan, findsOneWidget);
    app.complete(_app);
    await t.pumpAndSettle();
    expect(adegan, findsNothing);
  });

  testWidgets('adegan baru berjalan setelah tanda mulai', (t) async {
    final mulai = Completer<void>();
    await t.pumpWidget(LayarPembuka(aplikasi: Future.value(_app), mulai: mulai.future));
    await t.pump(const Duration(seconds: 3));
    expect(adegan, findsOneWidget);
    mulai.complete();
    await t.pump();
    await t.pump(const Duration(milliseconds: 1500));
    expect(adegan, findsOneWidget);
    await t.pumpAndSettle();
    expect(adegan, findsNothing);
  });

  testWidgets('hapus animasi: adegan dilewati', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pasang(t, Future.value(_app));
    expect(adegan, findsNothing);
    expect(find.byType(LogoSipadi), findsOneWidget);
  });

  testWidgets('aplikasi tidak dipasang ulang saat adegan selesai', (t) async {
    var pasangan = 0;
    await pasang(t, Future.value(_Hitung(() => pasangan++)));
    await t.pumpAndSettle();
    expect(adegan, findsNothing);
    expect(pasangan, 1);
  });

  for (final ukuran in const [Size(360, 640), Size(393, 873), Size(800, 360)]) {
    testWidgets('adegan tergambar tanpa galat di $ukuran', (t) async {
      await pasang(t, Completer<Widget>().future);
      t.view.physicalSize = ukuran;
      for (var i = 0; i < 27; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(t.takeException(), isNull);
      expect(adegan, findsOneWidget);
    });
  }
}

class _Hitung extends StatefulWidget {
  const _Hitung(this.catat);
  final VoidCallback catat;
  @override
  State<_Hitung> createState() => _HitungState();
}

class _HitungState extends State<_Hitung> {
  @override
  void initState() {
    super.initState();
    widget.catat();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
