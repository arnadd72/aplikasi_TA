import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/berkas/sisa_cache.dart';

void main() {
  late Directory cache;
  setUp(() => cache = Directory.systemTemp.createTempSync('cache'));
  tearDown(() => cache.deleteSync(recursive: true));

  test('salinan foto lama dihapus, yang baru dipilih tetap ada', () async {
    final scaled = File('${cache.path}/scaled_daun.jpg')..writeAsStringSync('a');
    final map = Directory('${cache.path}/3f2a')..createSync();
    final asli = File('${map.path}/daun.jpg')..writeAsStringSync('b');
    final kini = DateTime.now();

    await bersihkanCache(cache, kini: kini);
    expect([scaled.existsSync(), asli.existsSync()], [true, true]);

    await bersihkanCache(cache, kini: kini.add(const Duration(hours: 2)));
    expect(cache.listSync(), isEmpty);
  });

  test('folder yang belum ada tidak menjadi galat', () async {
    await bersihkanCache(Directory('${cache.path}/tidak-ada'));
  });
}
