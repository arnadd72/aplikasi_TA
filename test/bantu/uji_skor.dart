import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/deteksi/gambar_model.dart';
import 'package:padi_scan/features/deteksi/pengenal.dart';

/// Membandingkan skor aplikasi dengan `skor_acuan.json` buatan
/// `tool/skor_acuan.py` untuk semua foto uji (PRD IT01 dan target 90%).
Future<void> ujiSkor(String folder) async {
  final acuan = jsonDecode(File('$folder/skor_acuan.json').readAsStringSync()) as List;
  final pengenal = await PengenalTflite.buka();
  var benar = 0, sama = 0, selisihTerbesar = 0.0;
  for (final a in acuan.cast<Map<String, dynamic>>()) {
    final foto = await bacaGambar(File('$folder/${a['berkas']}').readAsBytesSync());
    final skor = await pengenal.skor(keTensor(kecilkan(foto, sisiModel, sisiModel)));
    final harap = (a['skor'] as List).cast<double>();
    final puncak = skor.indexOf(skor.reduce(max));
    if (puncak == a['label']) benar++;
    if (puncak == harap.indexOf(harap.reduce(max))) sama++;
    for (var i = 0; i < 4; i++) {
      selisihTerbesar = max(selisihTerbesar, (skor[i] - harap[i]).abs());
    }
  }
  final tensor = keTensor(kecilkan(
      await bacaGambar(File('$folder/${acuan.first['berkas']}').readAsBytesSync()),
      sisiModel, sisiModel));
  await pengenal.skor(tensor); // pemanasan
  final waktu = Stopwatch()..start();
  for (var i = 0; i < 30; i++) {
    await pengenal.skor(tensor);
  }
  waktu.stop();
  await pengenal.tutup();
  // ignore: avoid_print
  print('HASIL: benar $benar/${acuan.length}, kelas sama dengan acuan $sama, '
      'selisih skor terbesar ${selisihTerbesar.toStringAsFixed(4)}, '
      'rata-rata ${waktu.elapsedMilliseconds / 30} ms');
  expect(benar, greaterThanOrEqualTo((acuan.length * 0.9).ceil()));
  expect(sama, greaterThanOrEqualTo((acuan.length * 0.99).ceil()));
  expect(waktu.elapsedMilliseconds / 30, lessThan(1000));
}
