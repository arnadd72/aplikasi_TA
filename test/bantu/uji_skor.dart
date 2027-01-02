import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/deteksi/gambar_model.dart';
import 'package:padi_scan/features/deteksi/pengenal.dart';

/// Membandingkan skor aplikasi dengan `skor_acuan.json` buatan
/// `tool/skor_acuan.py` untuk semua foto uji (PRD IT01 dan target 90%).
/// Mencetak confusion matrix (baris label asli, kolom tebakan) dan waktu
/// inferensi 30 citra berbeda untuk laporan.
Future<void> ujiSkor(String folder) async {
  final acuan = jsonDecode(File('$folder/skor_acuan.json').readAsStringSync()) as List;
  final pengenal = await PengenalTflite.buka();
  var benar = 0, sama = 0, selisihTerbesar = 0.0;
  var ditolak = 0, ditolakBenar = 0;
  final matriks = List.generate(4, (_) => List.filled(4, 0));
  for (final a in acuan.cast<Map<String, dynamic>>()) {
    final foto = await bacaGambar(File('$folder/${a['berkas']}').readAsBytesSync());
    final skor = await pengenal.skor(keTensor(kecilkan(foto, sisiModel, sisiModel)));
    final harap = (a['skor'] as List).cast<double>();
    final puncak = skor.indexOf(skor.reduce(max));
    if (puncak == a['label']) benar++;
    matriks[a['label'] as int][puncak]++;
    if (skor[puncak] < ambangSkor) {
      ditolak++;
      if (puncak == a['label']) ditolakBenar++;
    }
    if (puncak == harap.indexOf(harap.reduce(max))) sama++;
    for (var i = 0; i < 4; i++) {
      selisihTerbesar = max(selisihTerbesar, (skor[i] - harap[i]).abs());
    }
  }
  // 30 citra berjarak sama, sehingga keempat kelas terwakili. Praproses
  // dilakukan lebih dulu agar tidak ikut terukur.
  final sampel = <Float32List>[];
  for (var i = 0; i < 30; i++) {
    final a = acuan[i * (acuan.length ~/ 30)] as Map<String, dynamic>;
    final foto = await bacaGambar(File('$folder/${a['berkas']}').readAsBytesSync());
    sampel.add(keTensor(kecilkan(foto, sisiModel, sisiModel)));
  }
  await pengenal.skor(sampel.first); // pemanasan
  final lama = <double>[];
  for (final tensor in sampel) {
    final waktu = Stopwatch()..start();
    await pengenal.skor(tensor);
    waktu.stop();
    lama.add(waktu.elapsedMicroseconds / 1000);
  }
  final rataRata = lama.reduce((a, b) => a + b) / lama.length;
  await pengenal.tutup();
  // ignore: avoid_print
  print('HASIL: benar $benar/${acuan.length}, kelas sama dengan acuan $sama, '
      'selisih skor terbesar ${selisihTerbesar.toStringAsFixed(4)}, '
      'rata-rata ${rataRata.toStringAsFixed(1)} ms');
  // ignore: avoid_print
  print('MATRIKS: $matriks, di bawah ambang $ditolak (benar $ditolakBenar)');
  // ignore: avoid_print
  print('WAKTU: ${lama.map((w) => w.toStringAsFixed(1)).join(' ')}');
  expect(benar, greaterThanOrEqualTo((acuan.length * 0.9).ceil()));
  expect(sama, greaterThanOrEqualTo((acuan.length * 0.99).ceil()));
  expect(rataRata, lessThan(1000));
}
