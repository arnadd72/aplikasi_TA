import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/beranda/header_beranda.dart';
import 'package:padi_scan/features/sambutan/logo_sipadi.dart';

import '../bantu/pasang.dart';

void main() {
  testWidgets('Mulai menyimpan nama lalu membuka Beranda', (t) async {
    final repo = ProfilMemori();
    await pasangAplikasi(t,
        lokasiAwal: Rute.sambutan, repo: repo);
    expect(find.text('Daun sehat, panen selamat.'), findsOneWidget);
    await t.enterText(find.byType(TextField), '  Darto ');
    await t.tap(find.text('Mulai'));
    await t.pumpAndSettle();
    expect((await repo.baca()).nama, 'Darto');
    expect((await repo.baca()).sudahSambutan, isTrue);
    expect(find.byKey(const Key('layar-beranda')), findsOneWidget);
  });

  testWidgets('posisi sama dengan mockup S00', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.sambutan);
    expect(t.getTopLeft(find.byType(LogoSipadi)), offsetMoreOrLessEquals(const Offset(84.8, 56), epsilon: 1));
    expect(t.getTopLeft(find.text('Daun sehat, panen selamat.')).dy, closeTo(335.6, 1));
    expect(t.getRect(find.byType(TextField)),
        rectMoreOrLessEquals(const Rect.fromLTWH(20, 498, 320, 56), epsilon: 1.5));
    expect(t.getRect(find.byType(FilledButton)),
        rectMoreOrLessEquals(const Rect.fromLTWH(16, 622, 328, 56), epsilon: 1));
    expect(t.getTopLeft(find.byType(TextButton)).dy, closeTo(688, 1));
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

  for (final skala in [1.0, 2.0]) {
    testWidgets('HP 360x640 dengan keyboard, teks ${skala}x: bidang nama utuh terlihat', (t) async {
      await pasangAplikasi(t,
          lokasiAwal: Rute.sambutan, skalaTeks: skala, ukuran: const Size(360, 640));
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      await t.ensureVisible(find.byType(TextField));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final wadah = t.getRect(find.byType(Scrollable).first);
      final bidang = t.getRect(find.byType(TextField));
      expect(wadah.top <= bidang.top && bidang.bottom <= wadah.bottom, isTrue,
          reason: 'wadah $wadah, bidang $bidang');
    });
  }

  testWidgets('bidang nama berlabel untuk pembaca layar', (t) async {
    final s = t.ensureSemantics();
    await pasangAplikasi(t, lokasiAwal: Rute.sambutan);
    expect(t.getSemantics(find.byType(TextField)).label, contains('Nama panggilan'));
    s.dispose();
  });

  testWidgets('header hanya mengatur status bar, bukan bilah navigasi', (t) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: HeaderBeranda(tinggi: 360))));
    final gaya = t
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(find.descendant(
            of: find.byType(HeaderBeranda),
            matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>)))
        .value;
    expect(gaya.statusBarIconBrightness, Brightness.dark);
    expect(gaya.systemNavigationBarColor, isNull);
    expect(gaya.systemNavigationBarIconBrightness, isNull);
  });

  testWidgets('foto header gagal: gradasi cadangan', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(body: HeaderBeranda(tinggi: 360, foto: 'assets/tidak-ada.webp'))));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('langit-cadangan')), findsOneWidget);
  });
}
