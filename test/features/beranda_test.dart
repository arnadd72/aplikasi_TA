import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/widget/kilau.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart';
import 'package:padi_scan/features/lahan/lahan.dart';
import 'package:padi_scan/features/beranda/kartu_cuaca.dart';
import 'package:padi_scan/features/profil/profil.dart';
import 'package:padi_scan/features/sambutan/logo_sipadi.dart';

import '../bantu/pasang.dart';

final contohCuaca = CuacaTersedia(
    lokasi: 'Kec. Sukamaju',
    suhuC: 27,
    tanggal: DateTime(2026, 12, 15),
    kondisi: 'Berawan',
    ikonAset: 'assets/gambar/fluent/cerah_berawan.png',
    kelembapanPersen: 78,
    hujanMm: 5.1,
    anginKmj: 8);

final contohLahan = [
  Lahan(
      id: 'a', nama: 'Sawah Lor', varietas: 'IR64', luasM2: 3000,
      tanggalTanam: DateTime(2026, 11, 1)),
  const Lahan(id: 'b', nama: 'Sawah Kidul', varietas: 'Ciherang'),
];

List<Override> isi({CuacaBeranda? cuaca, List<Lahan>? lahan}) => [
      cuacaBerandaProvider.overrideWithValue(cuaca ?? contohCuaca),
      lahanProvider.overrideWith((_) async => lahan ?? contohLahan),
      jamProvider.overrideWithValue(() => DateTime(2026, 12, 15, 8)),
    ];

double atas(WidgetTester t, String k) => t.getTopLeft(find.byKey(Key(k))).dy;

void main() {
  testWidgets('posisi sama dengan mockup S01', (t) async {
    await pasangAplikasi(t, overrides: isi());
    Rect kotak(String k) => t.getRect(find.byKey(Key(k)));
    Matcher dekat(double x, double y, double l, double tg) =>
        rectMoreOrLessEquals(Rect.fromLTWH(x, y, l, tg), epsilon: 1);
    expect(t.getRect(find.byType(LogoSipadi)), dekat(114.7, 24, 38, 38));
    expect(t.getRect(find.byType(WordmarkSipadi)), dekat(160.7, 26, 84.6, 34));
    expect(atas(t, 'baris-sapaan'), closeTo(72, 1));
    expect(kotak('kartu-cuaca'), dekat(16, 126, 328, 122));
    expect(kotak('tile-hujan'), dekat(16, 258, 160, 86));
    expect(kotak('tile-angin'), dekat(184, 258, 160, 86));
    expect(atas(t, 'bidang-putih'), closeTo(350, 1));
    expect(t.getTopLeft(find.text('Menu utama')).dy, closeTo(376, 1));
    expect(atas(t, 'menu-lahan'), closeTo(415.5, 1));
    expect(kotak('kartu-lahan-0'), dekat(16, 506.5, 328, 100));
    expect(kotak('kartu-lahan-1'), dekat(16, 618.5, 328, 100));
  });

  testWidgets('isi cuaca, sapaan dan lahan', (t) async {
    await pasangAplikasi(t, overrides: isi());
    for (final s in [
      'Selamat pagi', 'Petani', 'Kec. Sukamaju', '27°C', 'Berawan',
      'Kelembapan 78%', '5,1 mm', '8 km/j',
      'Sawah Lor', 'IR64', '3.000 m²', 'Hari ke-45',
    ]) {
      expect(find.textContaining(s), findsWidgets, reason: s);
    }
    expect(find.textContaining('WeatherAPI'), findsNothing);
    expect(find.text('Offline'), findsNothing);
  });

  testWidgets('avatar dan nama membuka Profil, area sentuh minimal 48 dp', (t) async {
    final s = t.ensureSemantics();
    await pasangAplikasi(t, overrides: isi());
    final tombol = find.byKey(const Key('buka-profil'));
    expect(t.getSize(tombol).height, greaterThanOrEqualTo(48));
    expect(t.getSemantics(tombol),
        isSemantics(isButton: true, onTapHint: 'membuka profil', label: 'Selamat pagi\nPetani'));
    await t.tap(find.byKey(const Key('avatar-beranda')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-profil')), findsOneWidget);
    s.dispose();
  });

  testWidgets('offline: penanda Offline sejajar sapaan', (t) async {
    await pasangAplikasi(t, overrides: isi(cuaca: const CuacaTanpaLokasi()), offline: true);
    expect(find.text('Offline'), findsOneWidget);
    expect(t.getRect(find.byKey(const Key('chip-offline'))).right, closeTo(344, 1));
    expect(t.takeException(), isNull);
  });

  testWidgets('tanpa lokasi dan lahan: posisi sama dengan mockup offline', (t) async {
    await pasangAplikasi(t, overrides: isi(cuaca: const CuacaTanpaLokasi(), lahan: const []));
    expect(find.text('Lihat cuaca di sawah Anda'), findsOneWidget);
    expect(find.text('Perlu internet dan lokasi'), findsOneWidget);
    expect(find.text('Pilih wilayah'), findsOneWidget);
    expect(find.byKey(const Key('tile-hujan')), findsNothing);
    expect(t.getSize(find.byKey(const Key('kartu-cuaca'))).height, closeTo(130, 1));
    expect(atas(t, 'bidang-putih'), closeTo(270, 1));
    expect(t.getTopLeft(find.text('Menu utama')).dy, closeTo(296, 1));
    expect(t.getRect(find.byKey(const Key('daftarkan-lahan'))),
        rectMoreOrLessEquals(const Rect.fromLTWH(16, 426.5, 328, 76), epsilon: 1));
    expect(find.text('Tidak wajib untuk memeriksa daun'), findsOneWidget);
    expect(t.getRect(find.widgetWithText(OutlinedButton, 'Tambah lahan')),
        rectMoreOrLessEquals(const Rect.fromLTWH(16, 510.5, 328, 48), epsilon: 1));
  });

  testWidgets('daftar panjang bisa digulir sampai lepas dari bilah navigasi', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
    await t.pumpAndSettle();
    expect(t.getRect(find.byKey(const Key('kartu-lahan-1'))).bottom,
        lessThan(atas(t, 'navigasi-bawah')));
  });

  testWidgets('lahan lama dimuat: skeleton berkilau setelah 300 ms', (t) async {
    final muat = Completer<List<Lahan>>();
    await pasangAplikasi(t, overrides: [
      ...isi().take(1),
      jamProvider.overrideWithValue(() => DateTime(2026, 12, 15, 8)),
      lahanProvider.overrideWith((_) => muat.future),
    ], tunggu: false);
    await t.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('Memuat lahan'), findsNothing);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.bySemanticsLabel('Memuat lahan'), findsOneWidget);
    expect(find.byType(Kilau), findsNWidgets(2));
    muat.complete(contohLahan);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('kartu-lahan-0')), findsOneWidget);
    expect(find.byType(Kilau), findsNothing);
  });

  testWidgets('cuaca belum tersedia: satu baris, tanpa tile', (t) async {
    await pasangAplikasi(t, overrides: isi(cuaca: const CuacaBelumTersedia()));
    expect(find.text('Cuaca belum tersedia'), findsOneWidget);
    expect(find.byKey(const Key('tile-hujan')), findsNothing);
  });

  testWidgets('belum ada lahan: ajakan daftar', (t) async {
    await pasangAplikasi(t, overrides: isi(lahan: const []));
    expect(find.text('Daftarkan sawah Anda'), findsOneWidget);
    expect(find.text('Tambah lahan'), findsOneWidget);
  });

  testWidgets('menu Lainnya membuka lembar dan bisa ditutup dengan Kembali', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await t.tap(find.text('Lainnya'));
    await t.pumpAndSettle();
    for (final s in ['Panduan foto', 'Tentang aplikasi']) {
      expect(find.text(s), findsOneWidget);
    }
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('Cuaca')), findsNothing);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Tentang aplikasi'), findsNothing);
    expect(find.byKey(const Key('layar-beranda')), findsOneWidget);
  });

  testWidgets('menu utama hanya Lahan, Penyakit, Cuaca dan Lainnya', (t) async {
    await pasangAplikasi(t, overrides: isi());
    for (final k in ['menu-lahan', 'menu-penyakit', 'menu-cuaca', 'menu-lainnya']) {
      expect(find.byKey(Key(k)), findsOneWidget);
    }
    expect(find.text('Pantau'), findsNothing);
    expect(find.text('Statistik'), findsNothing);
  });

  testWidgets('menu Cuaca membuka Cuaca', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await t.tap(find.byKey(const Key('menu-cuaca')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-cuaca')), findsOneWidget);
    expect(find.byKey(const Key('layar-beranda')), findsNothing);
  });

  testWidgets('menu Penyakit membuka Info penyakit', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await t.tap(find.text('Penyakit'));
    await t.pumpAndSettle();
    expect(find.text('Info penyakit'), findsOneWidget);
  });

  testWidgets('kartu cuaca membuka Cuaca', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await t.tap(find.text('27°C'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-cuaca')), findsOneWidget);
  });

  testWidgets('status bar 40: semua bergeser 16', (t) async {
    await pasangAplikasi(t, overrides: isi(), atasStatus: 40);
    expect(atas(t, 'logo-beranda'), closeTo(40, 1));
    expect(atas(t, 'kartu-cuaca'), closeTo(142, 1));
    expect(atas(t, 'bidang-putih'), closeTo(366, 1));
  });

  testWidgets('teks 200%: tata letak mengalir, tanpa overflow', (t) async {
    await pasangAplikasi(t, overrides: isi(), skalaTeks: 2.0);
    expect(t.takeException(), isNull);
    final hujan = t.getRect(find.byKey(const Key('tile-hujan')));
    expect(t.getTopLeft(find.byKey(const Key('tile-angin'))).dy,
        greaterThanOrEqualTo(hujan.bottom));
  });

  for (final skala in [1.0, 2.0]) {
    testWidgets('lokasi panjang tidak menimpa gambar cuaca, teks ${skala}x', (t) async {
      final c = CuacaTersedia(
          lokasi: 'Kecamatan ${'Panjang ' * 6}', suhuC: 27, tanggal: DateTime(2026, 12, 15),
          kondisi: 'Berawan', ikonAset: 'assets/gambar/fluent/cerah_berawan.png',
          kelembapanPersen: 78, hujanMm: 5.1, anginKmj: 8);
      await pasangAplikasi(t, overrides: isi(cuaca: c), skalaTeks: skala);
      expect(t.takeException(), isNull);
      final gambar = t.getRect(find.descendant(
          of: find.byKey(const Key('kartu-cuaca')), matching: find.byType(Image)));
      expect(t.getRect(find.byType(ChipCuaca).first).right, lessThanOrEqualTo(gambar.left));
    });
  }

  testWidgets('nama panjang satu baris dengan elipsis', (t) async {
    await pasangAplikasi(t,
        overrides: isi(),
        repo: ProfilMemori(Profil(nama: 'a' * 30, sudahSambutan: true)));
    final teks = t.widget<Text>(find.text('a' * 30));
    expect((teks.maxLines, teks.overflow), (1, TextOverflow.ellipsis));
  });
}
