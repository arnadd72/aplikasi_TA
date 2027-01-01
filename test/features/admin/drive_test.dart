import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/admin/drive.dart';

void main() {
  late HttpServer server;
  late DriveGoogle drive;
  late List<(String, String, String)> minta;
  late (int, Object?) Function(HttpRequest) balas;

  setUp(() async {
    // Penguji widget memasang HttpClient tiruan; di sini perlu yang asli.
    HttpOverrides.global = null;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    minta = [];
    balas = (_) => (200, {'id': 'berkas-1'});
    server.listen((r) async {
      final isi = await latin1.decodeStream(r);
      expect(r.headers.value('authorization'), 'Bearer uji');
      minta.add((r.method, '${r.uri}', isi));
      final (kode, j) = balas(r);
      r.response.statusCode = kode;
      if (j != null) r.response.write(jsonEncode(j));
      await r.response.close();
    });
    drive = DriveGoogle(() async => {'Authorization': 'Bearer uji'},
        asal: 'http://127.0.0.1:${server.port}');
  });
  tearDown(() => server.close(force: true));

  test('unggah mengirim nama dan isi foto dalam satu permintaan', () async {
    expect(await drive.unggah('abc.jpg', Uint8List.fromList([255, 216, 0, 217])), 'berkas-1');
    final (metode, alamat, isi) = minta.single;
    expect((metode, alamat), ('POST', '/upload/drive/v3/files?uploadType=multipart&fields=id'));
    expect(isi, contains('"name":"abc.jpg"'));
    expect(isi, contains('image/jpeg\r\n\r\n\u00ff\u00d8\u0000\u00d9\r\n--'));
  });

  test('bagikan membuka akses baca lalu mengambil kunci sumber daya', () async {
    balas = (r) => (200, r.method == 'GET' ? {'resourceKey': '0-k'} : {'id': 'anyoneWithLink'});
    expect(await drive.bagikan('b1'), '0-k');
    expect(minta.first.$3, '{"type":"anyone","role":"reader"}');
  });

  test('tutup akses', () async {
    balas = (_) => (204, null);
    await drive.cabut('b1');
    expect(minta.single.$2, '/drive/v3/files/b1/permissions/anyoneWithLink');
  });

  test('sebab kegagalan dibedakan', () async {
    balas = (_) => (403, {'error': 'cannotShare'});
    await expectLater(drive.bagikan('b1'), throwsA(isA<BerbagiDitolak>()));
    await expectLater(drive.unggah('a', Uint8List(1)), throwsA(isA<IzinDriveDitolak>()));
    balas = (_) => (403, {'error': 'userRateLimitExceeded'});
    await expectLater(drive.bagikan('b1'), throwsA(isA<HttpException>()));
    balas = (_) => (401, null);
    await expectLater(drive.cabut('b1'), throwsA(isA<IzinDriveDitolak>()));
  });
}
