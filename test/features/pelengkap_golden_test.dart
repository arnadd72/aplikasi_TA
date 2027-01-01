import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart';
import 'package:padi_scan/features/cuaca/cuaca.dart';

import '../bantu/cuaca.dart';
import '../bantu/gambar.dart';
import '../bantu/pasang.dart';

/// Pembanding visual untuk layar di luar alur utama. Gambar ditinjau manusia.
void main() {
  final pagi = jamProvider.overrideWithValue(() => DateTime(2027, 1, 1, 9, 12));

  Future<void> cocok(WidgetTester t, String nama) =>
      expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$nama.png'));

  testWidgets('cuaca', (t) async {
    await pasangAplikasi(t,
        lokasiAwal: Rute.cuaca,
        overrides: [pagi],
        pengaturan: PengaturanMemori()
          ..isi[Kunci.wilayahCuaca] =
              '{"nama":"Sokaraja","lat":-7.46,"lon":109.29,"gps":true}');
    await muatGambar(t);
    await cocok(t, 'cuaca');
  });

  testWidgets('cuaca belum memilih wilayah, lalu lembar pencarian', (t) async {
    final layanan = LayananCuacaPalsu()
      ..hasil = [
        Wilayah(nama: 'Sokaraja', daerah: 'Jawa Tengah', lat: -7.46, lon: 109.29),
        Wilayah(nama: 'Sokawera', daerah: 'Jawa Tengah', lat: -7.5, lon: 109.1),
      ];
    await pasangAplikasi(t, lokasiAwal: Rute.cuaca, overrides: [pagi], cuaca: layanan);
    await muatGambar(t);
    await cocok(t, 'cuaca_pilih');
    await t.tap(find.text('Pilih wilayah'));
    await t.pumpAndSettle();
    t.view.viewInsets = const FakeViewPadding(bottom: 236);
    await t.enterText(find.byType(TextField), 'Soka');
    await t.pumpAndSettle(const Duration(milliseconds: 500));
    await cocok(t, 'cuaca_cari');
  });

  testWidgets('cuaca belum tersedia', (t) async {
    await pasangAplikasi(t,
        lokasiAwal: Rute.cuaca,
        overrides: [pagi],
        cuaca: LayananCuacaPalsu()..galat = const SocketException('offline'),
        pengaturan: PengaturanMemori()
          ..isi[Kunci.wilayahCuaca] = '{"nama":"Sokaraja","lat":-7.46,"lon":109.29}');
    await muatGambar(t);
    await cocok(t, 'cuaca_kosong');
  });

  testWidgets('cadangkan: peringatan, lalu ringkasan', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.profil);
    await muatGambar(t);
    await t.ensureVisible(find.text('Cadangkan data'));
    await t.pumpAndSettle();
    await t.tap(find.text('Cadangkan data'));
    await t.pumpAndSettle();
    await cocok(t, 'cadangkan');
    await t.tap(find.text('Lanjutkan'));
    await t.pumpAndSettle();
    await cocok(t, 'cadangkan_selesai');
  });

  testWidgets('pulihkan: pilih berkas, ringkasan, persetujuan', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.pulihkan);
    await cocok(t, 'pulihkan_pilih');
    await t.tap(find.text('Pilih berkas cadangan'));
    await t.pumpAndSettle();
    await cocok(t, 'pulihkan');
    await t.tap(find.text('Pulihkan data ini'));
    await t.pumpAndSettle();
    await cocok(t, 'pulihkan_setuju');
  });

  testWidgets('tentang', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.tentang);
    await muatGambar(t);
    await cocok(t, 'tentang');
  });
}
