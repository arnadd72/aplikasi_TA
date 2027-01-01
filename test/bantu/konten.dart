import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:padi_scan/features/panduan/sinkron.dart';

/// Isi panduan bawaan satu kelas, siap diubah.
Map<String, dynamic> isiBawaan(KelasDaun k) =>
    ((jsonDecode(File(asetPanduan).readAsStringSync()) as Map)['panduan'] as List)
        .cast<Map<String, dynamic>>()
        .singleWhere((p) => p['kelas'] == k.id);

/// Gambar terbit tiruan; namanya sidik isinya.
(Map<String, dynamic>, Uint8List) gambarUji(String isi, {String jenis = 'gejala'}) {
  final bita = utf8.encode(isi);
  return (
    {'berkas': '${sha256.convert(bita)}.jpg', 'jenis': jenis, 'fileId': 'drive-$isi'},
    bita,
  );
}

PanduanTerbit terbitan(KelasDaun k, int versi, {String? ciri, List<Object>? gambar}) =>
    PanduanTerbit(
      kelas: k,
      versi: versi,
      terbit: DateTime(2027, 1, 2, 8),
      isi: {...isiBawaan(k), 'ciri': ?ciri, 'gambar': ?gambar},
    );

class SumberKontenPalsu implements SumberKonten {
  List<PanduanTerbit> isi = [];
  final gambarAda = <String, Uint8List>{};
  Object? galat;
  Completer<void>? tahan;
  int diperiksa = 0;
  final diunduh = <String>[];

  @override
  Future<List<PanduanTerbit>> terbit() async {
    diperiksa++;
    await tahan?.future;
    if (galat case final g?) throw g;
    return isi;
  }

  @override
  Future<Uint8List> gambar(GambarPanduan g) async {
    diunduh.add(g.fileId!);
    return gambarAda[g.fileId] ?? (throw const SocketException('putus'));
  }
}
