import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/pemeriksaan.dart';
import 'package:padi_scan/features/riwayat/ekspor_pdf.dart';

import '../bantu/cadangan.dart';
import '../bantu/pasang.dart';

Pemeriksaan _hasil(int i, {KelasDaun kelas = KelasDaun.blasDaun, File? foto}) => Pemeriksaan(
    id: '$i',
    kelas: kelas,
    versiPanduan: 0,
    foto: foto ?? File('test/bantu/exif6.jpg'),
    skor: .92,
    waktu: DateTime(2026, 12, 31, 8).subtract(Duration(days: i)),
    lahanId: i.isEven ? 'l1' : null);

void main() {
  testWidgets('PDF tersusun untuk riwayat panjang dan foto yang hilang', (t) async {
    final panduan = PanduanMemori().semua;
    final bita = await t.runAsync(() => susunPdf(
          nama: 'Darto',
          kini: DateTime(2027, 1, 1, 9),
          saringan: ['30 hari terakhir'],
          hasil: [
            for (var i = 0; i < 300; i++)
              _hasil(i,
                  kelas: KelasDaun.values[i % 4], foto: i == 3 ? File('tidak-ada.jpg') : null),
          ],
          namaLahan: {'l1': 'Sawah utara'},
          panduan: panduan,
        ));
    expect(ascii.decode(Uint8List.sublistView(bita!, 0, 5)), '%PDF-');
    final halaman = RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bita)).length;
    expect(halaman, greaterThan(20));
    // Set SIPADI_PDF untuk menyimpan contohnya dan melihatnya sendiri.
    if (Platform.environment['SIPADI_PDF'] case final s?) File(s).writeAsBytesSync(bita);
  });

  testWidgets('Riwayat kosong tidak menawarkan ekspor', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.riwayat);
    expect(find.byTooltip('Ekspor PDF'), findsNothing);
  });

  testWidgets('ekspor memakai nama berkas bertanggal', (t) async {
    final hp = BerkasHpPalsu();
    await pasangAplikasi(t,
        lokasiAwal: Rute.riwayat,
        berkasHp: hp,
        pemeriksaan: PemeriksaanMemori([_hasil(0), _hasil(1)]),
        overrides: [jamProvider.overrideWithValue(() => DateTime(2027, 1, 1, 9))]);
    await t.runAsync(() async {
      await t.tap(find.byTooltip('Ekspor PDF'));
      for (var i = 0; i < 100 && hp.nama == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await t.pump();
      }
    });
    await t.pumpAndSettle();
    expect(hp.nama, 'SIPADI_Riwayat_2027-01-01.pdf');
    expect(find.text('PDF tersimpan'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
