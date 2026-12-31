import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/deteksi/gambar_model.dart';
import 'package:padi_scan/features/deteksi/pengenal.dart';

import '../../bantu/uji_skor.dart';

void main() {
  test('idModel sama dengan hash berkas model', () {
    expect(sha256.convert(File(asetModel).readAsBytesSync()).toString(), idModel);
  });

  testWidgets('dua pemeriksaan bersamaan tetap memberi skor masing-masing', (t) async {
    await t.runAsync(() async {
      final p = await PengenalTflite.buka();
      final hitam = Float32List(sisiModel * sisiModel * 3);
      final putih = Float32List(sisiModel * sisiModel * 3)..fillRange(0, hitam.length, 1);
      final a = await p.skor(hitam), b = await p.skor(putih);
      expect(a.reduce((x, y) => x + y), closeTo(1, 1e-3));
      expect(a, isNot(b));
      expect(await Future.wait([p.skor(hitam), p.skor(putih)]), [a, b]);
      await p.tutup();
    });
  });

  testWidgets('tensor yang salah ukuran melempar, tidak menggantung', (t) async {
    await t.runAsync(() async {
      final p = await PengenalTflite.buka();
      await expectLater(p.skor(Float32List(3)), throwsA(anything));
      expect(await p.skor(Float32List(sisiModel * sisiModel * 3)), hasLength(4));
      await p.tutup();
    });
  });

  final folder = Platform.environment['SIPADI_FOTO_UJI'];
  testWidgets('skor 928 foto uji cocok dengan acuan', (t) async {
    await t.runAsync(() => ujiSkor(folder!));
  }, skip: folder == null, timeout: const Timeout(Duration(minutes: 10)));
}
