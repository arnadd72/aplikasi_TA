import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/beranda/header_beranda.dart';

import '../bantu/pasang.dart';

void main() {
  testWidgets('Mulai menyimpan nama lalu membuka Beranda', (t) async {
    final repo = ProfilMemori();
    await pasangAplikasi(t,
        lokasiAwal: Rute.sambutan, repo: repo);
    expect(find.text('Periksa daun padi langsung dari HP'), findsOneWidget);
    await t.enterText(find.byType(TextField), '  Darto ');
    await t.tap(find.text('Mulai'));
    await t.pumpAndSettle();
    expect((await repo.baca()).nama, 'Darto');
    expect((await repo.baca()).sudahSambutan, isTrue);
    expect(find.byKey(const Key('layar-beranda')), findsOneWidget);
  });

  testWidgets('Lewati tetap memakai nama Petani', (t) async {
    final repo = ProfilMemori();
    await pasangAplikasi(t,
        lokasiAwal: Rute.sambutan, repo: repo);
    await t.tap(find.text('Lewati'));
    await t.pumpAndSettle();
    expect((await repo.baca()).nama, 'Petani');
    expect((await repo.baca()).sudahSambutan, isTrue);
  });

  testWidgets('teks 200% dengan keyboard terbuka tanpa overflow', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.sambutan, skalaTeks: 2.0);
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    // Tombol berada di bilah bawah tetap; bidang nama bisa digulir ke tampilan.
    expect(find.text('Lewati').hitTestable(), findsOneWidget);
    expect(find.text('Mulai').hitTestable(), findsOneWidget);
    await t.scrollUntilVisible(find.byType(TextField), 100,
        scrollable: find.byType(Scrollable).first);
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
  });

  testWidgets('foto header gagal: gradasi cadangan', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(body: HeaderBeranda(tinggi: 360, foto: 'assets/tidak-ada.webp'))));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('langit-cadangan')), findsOneWidget);
  });
}
