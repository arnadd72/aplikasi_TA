import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Admin belum atau tidak jadi memberi izin Google Drive.
class IzinDriveDitolak implements Exception {
  const IzinDriveDitolak();
}

/// Pengaturan akun Google melarang berbagi lewat tautan.
class BerbagiDitolak implements Exception {
  const BerbagiDitolak();
}

/// Tempat gambar panduan. Berkas baru selalu privat sampai [bagikan].
abstract interface class PenyimpanGambar {
  /// Mengembalikan ID berkas.
  Future<String> unggah(String nama, Uint8List jpg);

  /// Membuka akses baca lewat tautan. Mengembalikan kunci sumber daya bila ada.
  Future<String?> bagikan(String id);
  Future<void> cabut(String id);
}

final penyimpanGambarProvider = Provider<PenyimpanGambar>((_) => DriveGoogle(izinDrive));

typedef IzinDrive = Future<Map<String, String>> Function();

Future<void>? _siapGoogle;

/// Kepala otorisasi untuk berkas buatan SIPADI saja; dialog Google muncul bila perlu.
Future<Map<String, String>> izinDrive() async {
  const lingkup = ['https://www.googleapis.com/auth/drive.file'];
  try {
    await (_siapGoogle ??= GoogleSignIn.instance.initialize());
    return (await GoogleSignIn.instance.authorizationClient
        .authorizationHeaders(lingkup, promptIfNecessary: true))!;
  } on GoogleSignInException catch (e) {
    if (e.code == GoogleSignInExceptionCode.interrupted) rethrow;
    throw const IzinDriveDitolak();
  }
}

class DriveGoogle implements PenyimpanGambar {
  const DriveGoogle(this.izin, {this.asal = 'https://www.googleapis.com'});

  final IzinDrive izin;
  final String asal;

  @override
  Future<String> unggah(String nama, Uint8List jpg) async {
    const batas = 'sipadi-batas-bagian';
    final isi = BytesBuilder(copy: false)
      ..add(utf8.encode('--$batas\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n'
          '${jsonEncode({'name': nama, 'mimeType': 'image/jpeg'})}\r\n'
          '--$batas\r\nContent-Type: image/jpeg\r\n\r\n'))
      ..add(jpg)
      ..add(utf8.encode('\r\n--$batas--'));
    final j = await _minta('POST', '/upload/drive/v3/files?uploadType=multipart&fields=id',
        isi: isi.takeBytes(), jenis: 'multipart/related; boundary=$batas');
    return j['id'] as String;
  }

  @override
  Future<String?> bagikan(String id) async {
    await _minta('POST', '/drive/v3/files/$id/permissions',
        isi: utf8.encode('{"type":"anyone","role":"reader"}'),
        jenis: 'application/json',
        berbagi: true);
    return (await _minta('GET', '/drive/v3/files/$id?fields=resourceKey'))['resourceKey']
        as String?;
  }

  @override
  Future<void> cabut(String id) =>
      _minta('DELETE', '/drive/v3/files/$id/permissions/anyoneWithLink');

  Future<Map<String, dynamic>> _minta(String metode, String jalur,
      {List<int>? isi, String? jenis, bool berbagi = false}) async {
    final kepala = await izin();
    final klien = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      return await () async {
        final minta = await klien.openUrl(metode, Uri.parse('$asal$jalur'));
        kepala.forEach(minta.headers.set);
        if (isi != null) {
          minta.headers.set(HttpHeaders.contentTypeHeader, jenis!);
          minta.contentLength = isi.length;
          minta.add(isi);
        }
        final jawab = await minta.close();
        final teks = await utf8.decodeStream(jawab);
        if (jawab.statusCode ~/ 100 == 2) {
          return teks.isEmpty
              ? <String, dynamic>{}
              : jsonDecode(teks) as Map<String, dynamic>;
        }
        if (jawab.statusCode == 401) throw const IzinDriveDitolak();
        if (jawab.statusCode == 403 && !_sementara(teks)) {
          throw berbagi ? const BerbagiDitolak() : const IzinDriveDitolak();
        }
        throw HttpException('Drive $metode ${jawab.statusCode}');
      }()
          .timeout(const Duration(minutes: 2));
    } finally {
      klien.close(force: true);
    }
  }

  /// 403 juga dipakai Drive untuk "terlalu banyak permintaan".
  static bool _sementara(String teks) =>
      teks.contains('rateLimitExceeded') || teks.contains('userRateLimitExceeded');
}
