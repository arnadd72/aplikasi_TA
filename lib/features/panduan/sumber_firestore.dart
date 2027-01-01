import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/firebase/firebase_sipadi.dart';
import '../deteksi/kelas_daun.dart';
import 'panduan.dart';
import 'sinkron.dart';

const int _gambarMaks = 5000000;

/// Isi dokumen `published/{kelas}` atau `versions/{id}`.
PanduanTerbit bacaTerbit(Map<String, dynamic> d) => PanduanTerbit(
      kelas: KelasDaun.dariId(d['kelas'] as String),
      versi: d['versi'] as int,
      terbit: (d['publishedAt'] as Timestamp).toDate(),
      isi: d['payload'] as Map<String, dynamic>,
    );

/// Teks dari Firestore, gambar dari Google Drive lewat perantara di [alamat]
/// (`server/cuaca`). Keduanya tanpa akun.
class SumberFirestore implements SumberKonten {
  const SumberFirestore(this.alamat);

  final String alamat;

  @override
  Future<List<PanduanTerbit>> terbit() async {
    final db = await bukaFirestore();
    final dok = await Future.wait([
      for (final k in KelasDaun.values) db.doc('published/${k.id}').get(dariServer),
    ]).timeout(batasFirestore);
    return [
      for (final d in dok)
        if (d.data() case final isi?) bacaTerbit(isi),
    ];
  }

  @override
  Future<Uint8List> gambar(GambarPanduan g) async {
    final klien = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      return await () async {
        final minta = await klien.getUrl(Uri.parse('$alamat/gambar/${g.fileId}')
            .replace(queryParameters: g.kunci == null ? null : {'kunci': g.kunci}));
        final jawab = await minta.close();
        if (jawab.statusCode != 200) throw HttpException('Gambar: ${jawab.statusCode}');
        final isi = BytesBuilder(copy: false);
        await for (final b in jawab) {
          isi.add(b);
          if (isi.length > _gambarMaks) throw const HttpException('Gambar terlalu besar');
        }
        return isi.takeBytes();
      }()
          .timeout(const Duration(seconds: 60));
    } finally {
      klien.close(force: true);
    }
  }
}
