import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart';
import 'package:padi_scan/features/profil/profil.dart';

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
  RingkasanLahan(
      id: 'a', nama: 'Sawah Lor', varietas: 'IR64', luasM2: 3000,
      tanggalTanam: DateTime(2026, 11, 1)),
  const RingkasanLahan(id: 'b', nama: 'Sawah Kidul', varietas: 'Ciherang'),
];

List<Override> isi({CuacaBeranda? cuaca, List<RingkasanLahan>? lahan}) => [
      cuacaBerandaProvider.overrideWithValue(cuaca ?? contohCuaca),
      lahanBerandaProvider.overrideWith((_) async => lahan ?? contohLahan),
      jamProvider.overrideWithValue(() => DateTime(2026, 12, 15, 8)),
    ];

double atas(WidgetTester t, String k) => t.getTopLeft(find.byKey(Key(k))).dy;

void main() {
  testWidgets('posisi sesuai referensi', (t) async {
    await pasangAplikasi(t, overrides: isi());
    expect(atas(t, 'logo-beranda'), closeTo(24, 1));
    expect(atas(t, 'baris-sapaan'), closeTo(72, 1));
    expect(t.getRect(find.byKey(const Key('kartu-cuaca'))),
        rectMoreOrLessEquals(const Rect.fromLTWH(16, 126, 328, 122), epsilon: 1));
    expect(t.getRect(find.byKey(const Key('tile-hujan'))),
        rectMoreOrLessEquals(const Rect.fromLTWH(16, 258, 160, 86), epsilon: 1));
    expect(t.getTopLeft(find.byKey(const Key('tile-angin'))).dx, closeTo(184, 1));
    expect(t.getSize(find.byKey(const Key('header-beranda'))).height, closeTo(360, 1));
    expect(t.getTopLeft(find.text('Menu utama')).dy, closeTo(376, 1));
    expect(atas(t, 'menu-lahan'), closeTo(410, 1));
    expect(atas(t, 'kartu-lahan-0'), closeTo(490, 1));
    expect(atas(t, 'kartu-lahan-1'), closeTo(602, 1));
    expect(t.getSize(find.byKey(const Key('kartu-lahan-0'))).height, closeTo(100, 1));
  });

  testWidgets('isi cuaca, sapaan dan lahan', (t) async {
    await pasangAplikasi(t, overrides: isi());
    for (final s in [
      'Selamat pagi', 'Petani', 'Kec. Sukamaju', '27°C', 'Berawan',
      'Kelembapan 78%', 'WeatherAPI.com', '5,1 mm', '8 km/j',
      'Sawah Lor', 'IR64', '3.000 m²', 'Hari ke-45',
    ]) {
      expect(find.textContaining(s), findsWidgets, reason: s);
    }
  });

  testWidgets('tanpa lokasi: kartu ajakan, header 280', (t) async {
    await pasangAplikasi(t, overrides: isi(cuaca: const CuacaTanpaLokasi()));
    expect(find.text('Lihat cuaca di sawah Anda'), findsOneWidget);
    expect(find.text('Pilih wilayah'), findsOneWidget);
    expect(find.byKey(const Key('tile-hujan')), findsNothing);
    expect(t.getSize(find.byKey(const Key('header-beranda'))).height, closeTo(280, 1));
    expect(t.getTopLeft(find.text('Menu utama')).dy, closeTo(296, 1));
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
    expect(find.text('Cuaca'), findsOneWidget);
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
    expect(find.text('Cuaca'), findsOneWidget);
  });

  testWidgets('status bar 40: semua bergeser 16', (t) async {
    await pasangAplikasi(t, overrides: isi(), atasStatus: 40);
    expect(atas(t, 'logo-beranda'), closeTo(40, 1));
    expect(atas(t, 'kartu-cuaca'), closeTo(142, 1));
    expect(t.getSize(find.byKey(const Key('header-beranda'))).height, closeTo(376, 1));
  });

  testWidgets('teks 200%: tata letak mengalir, tanpa overflow', (t) async {
    await pasangAplikasi(t, overrides: isi(), skalaTeks: 2.0);
    expect(t.takeException(), isNull);
    final hujan = t.getRect(find.byKey(const Key('tile-hujan')));
    expect(t.getTopLeft(find.byKey(const Key('tile-angin'))).dy,
        greaterThanOrEqualTo(hujan.bottom));
  });

  testWidgets('teks 200%: atribusi cuaca tidak menimpa isi kartu', (t) async {
    await pasangAplikasi(t, overrides: isi(), skalaTeks: 2.0);
    final atribusi = t.getRect(find.text('WeatherAPI.com'));
    final ikon = find.descendant(
        of: find.byKey(const Key('kartu-cuaca')), matching: find.byType(Image));
    for (final f in [find.text('Kec. Sukamaju'), ikon]) {
      expect(atribusi.overlaps(t.getRect(f)), isFalse, reason: '$atribusi vs ${t.getRect(f)}');
    }
  });

  testWidgets('nama panjang satu baris dengan elipsis', (t) async {
    await pasangAplikasi(t,
        overrides: isi(),
        repo: ProfilMemori(Profil(nama: 'a' * 30, sudahSambutan: true)));
    final teks = t.widget<Text>(find.text('a' * 30));
    expect((teks.maxLines, teks.overflow), (1, TextOverflow.ellipsis));
  });
}
