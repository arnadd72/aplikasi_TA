import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart';
import 'package:padi_scan/features/cuaca/cuaca.dart';
import 'package:padi_scan/features/cuaca/layanan_cuaca.dart';

import '../../bantu/cuaca.dart';
import '../../bantu/pasang.dart';

void main() {
  late LayananCuacaPalsu layanan;
  late PengaturanMemori pengaturan;
  setUp(() {
    layanan = LayananCuacaPalsu()
      ..hasil = [
        Wilayah(nama: 'Sokaraja', daerah: 'Jawa Tengah', lat: -7.46, lon: 109.29),
      ];
    pengaturan = PengaturanMemori();
  });

  Future<void> buka(WidgetTester t,
      {String rute = Rute.cuaca, double skala = 1, CariLokasi? lokasi}) =>
      pasangAplikasi(t,
          lokasiAwal: rute,
          skalaTeks: skala,
          cuaca: layanan,
          pengaturan: pengaturan,
          overrides: <Override>[
            jamProvider.overrideWithValue(() => DateTime(2027, 1, 1, 9, 12)),
            if (lokasi != null) cariLokasiProvider.overrideWithValue(lokasi),
          ]);

  void sudahPilih({bool gps = false}) => pengaturan.isi[Kunci.wilayahCuaca] =
      '{"nama":"Sokaraja","daerah":null,"lat":-7.46,"lon":109.29,"gps":$gps}';

  testWidgets('kondisi kini dan prakiraan tiga hari', (t) async {
    sudahPilih(gps: true);
    await buka(t);
    for (final s in [
      'Sokaraja · GPS', '27°C', 'Berawan · terasa 30°C', 'Lembap 78%', 'Hujan 5,1 mm',
      'Angin 8 km/j', 'Hari ini', 'Sabtu', 'Minggu', 'Hujan ringan · 70%', '30° / 23°',
      'Diperbarui 08.30',
    ]) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
  });

  testWidgets('mencari lalu memilih wilayah, kemudian tampil di Beranda', (t) async {
    await buka(t, rute: Rute.beranda);
    await t.tap(find.text('Pilih wilayah'));
    await t.pumpAndSettle();
    await t.tap(find.text('Pilih wilayah'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'So');
    await t.pump(const Duration(seconds: 1));
    expect(layanan.dicari, isEmpty);
    await t.enterText(find.byType(TextField), 'Soka');
    await t.enterText(find.byType(TextField), 'Sokar');
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    expect(layanan.dicari, ['Sokar']);
    await t.tap(find.text('Sokaraja'));
    await t.pumpAndSettle();
    expect(find.text('27°C'), findsOneWidget);
    await t.tap(find.byTooltip('Kembali'));
    await t.pumpAndSettle();
    expect(find.text('Kelembapan 78%'), findsOneWidget);
  });

  testWidgets('izin lokasi ditolak: tetap bisa mengetik', (t) async {
    await buka(t, lokasi: () async => throw const LokasiDitolak(selamanya: true));
    await t.tap(find.text('Pilih wilayah'));
    await t.pumpAndSettle();
    await t.tap(find.text('Pakai lokasi sekarang'));
    await t.pumpAndSettle();
    expect(find.textContaining('Izin lokasi belum diberikan'), findsOneWidget);
    expect(find.text('Buka pengaturan HP'), findsOneWidget);
    expect(t.widget<TextField>(find.byType(TextField)).enabled, isNot(false));
  });

  testWidgets('tanpa data: pesan, lalu Coba lagi berhasil', (t) async {
    sudahPilih();
    layanan.galat = const SocketException('offline');
    await buka(t);
    expect(find.text('Cuaca belum tersedia'), findsOneWidget);
    expect(find.text('Pemeriksaan daun tetap bisa dipakai.'), findsOneWidget);
    layanan.galat = null;
    await t.tap(find.text('Coba lagi'));
    await t.pumpAndSettle();
    expect(find.text('27°C'), findsOneWidget);
  });

  testWidgets('wilayah tidak ditemukan dan pencarian gagal dibedakan', (t) async {
    await buka(t);
    await t.tap(find.text('Pilih wilayah'));
    await t.pumpAndSettle();
    layanan.hasil = [];
    await t.enterText(find.byType(TextField), 'Xyzzy');
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.textContaining('tidak ditemukan'), findsOneWidget);
    layanan.galat = const SocketException('offline');
    await t.enterText(find.byType(TextField), 'Xyzz');
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.textContaining('Periksa internet'), findsOneWidget);
  });

  testWidgets('teks terbesar di layar sempit tidak meluap', (t) async {
    sudahPilih(gps: true);
    await buka(t, skala: 2);
    await t.drag(find.byType(SingleChildScrollView), const Offset(0, -800));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
