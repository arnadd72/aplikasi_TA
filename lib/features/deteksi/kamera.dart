import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Petani menolak izin kamera.
class KameraDitolak implements Exception {
  const KameraDitolak();
}

abstract interface class Kamera {
  /// Pratinjau yang memenuhi layar.
  Widget get pratinjau;

  Future<File> ambil();

  Future<void> lampu(bool nyala);

  Future<void> tutup();
}

/// Membuka kamera, atau null bila `perlu` sudah tidak benar saat siap.
typedef BukaKamera = Future<Kamera?> Function(bool Function() perlu);

final bukaKameraProvider = Provider<BukaKamera>((_) => KameraHp.buka);

class KameraHp implements Kamera {
  KameraHp._(this._kendali);

  final CameraController _kendali;

  /// CameraX hanya punya satu kamera aktif, dan menutup kendali lama ikut
  /// mematikan yang baru. Karena itu buka dan tutup berjalan bergiliran.
  static Future<void> _antre = Future.value();

  static Future<Kamera?> buka(bool Function() perlu) {
    final hasil = _antre.then((_) => _buka(perlu));
    _antre = hasil.then((_) {}, onError: (_) {});
    return hasil;
  }

  static Future<Kamera?> _buka(bool Function() perlu) async {
    if (!perlu()) return null;
    final semua = await availableCameras();
    if (semua.isEmpty) throw CameraException('TidakAdaKamera', null);
    final kendali = CameraController(
      semua.firstWhere((k) => k.lensDirection == CameraLensDirection.back,
          orElse: () => semua.first),
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await kendali.initialize();
    } on CameraException catch (e) {
      await kendali.dispose();
      if (e.code.startsWith('CameraAccess')) throw const KameraDitolak();
      rethrow;
    }
    try {
      await kendali.setFlashMode(FlashMode.off);
    } on CameraException catch (e) {
      debugPrint('Kamera tanpa lampu kilat: $e');
    }
    if (!perlu()) {
      await kendali.dispose();
      return null;
    }
    return KameraHp._(kendali);
  }

  @override
  Widget get pratinjau {
    final ukuran = _kendali.value.previewSize!;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        // Ukuran dari sensor selalu mendatar, aplikasi selalu tegak.
        child: SizedBox(
          width: ukuran.shortestSide,
          height: ukuran.longestSide,
          child: CameraPreview(_kendali),
        ),
      ),
    );
  }

  @override
  Future<File> ambil() async => File((await _kendali.takePicture()).path);

  @override
  Future<void> lampu(bool nyala) =>
      _kendali.setFlashMode(nyala ? FlashMode.torch : FlashMode.off);

  @override
  Future<void> tutup() => _antre = _antre
      .then((_) => _kendali.dispose())
      .catchError((Object e) => debugPrint('Kamera gagal ditutup: $e'));
}

abstract interface class SumberFoto {
  /// Null bila petani membatalkan.
  Future<File?> dariGaleri();

  /// Lewat aplikasi kamera HP. Null bila petani membatalkan.
  Future<File?> dariKamera();

  /// Foto galeri yang belum sempat diterima karena Android mematikan
  /// aplikasi selama galeri terbuka.
  Future<File?> fotoTertinggal();
}

final sumberFotoProvider = Provider<SumberFoto>((_) => const SumberFotoHp());

class SumberFotoHp implements SumberFoto {
  const SumberFotoHp();

  static const double _sisi = 1600;

  @override
  Future<File?> dariGaleri() => _pilih(ImageSource.gallery);

  @override
  Future<File?> dariKamera() => _pilih(ImageSource.camera);

  Future<File?> _pilih(ImageSource sumber) async {
    final x = await ImagePicker().pickImage(
      source: sumber,
      maxWidth: _sisi,
      maxHeight: _sisi,
      requestFullMetadata: false,
    );
    return x == null ? null : File(x.path);
  }

  // shortcut: foto dari form lahan yang tertinggal juga dibuka di Periksa;
  // simpan asalnya bila Android sering mematikan aplikasi di form itu.
  @override
  Future<File?> fotoTertinggal() async {
    try {
      final x = (await ImagePicker().retrieveLostData()).file;
      return x == null ? null : File(x.path);
    } catch (e) {
      debugPrint('Foto tertinggal tidak terbaca: $e');
      return null;
    }
  }
}

/// Halaman pengaturan aplikasi ini di Android, untuk mengizinkan kamera.
Future<void> bukaPengaturanAplikasi() =>
    const MethodChannel('sipadi/pengaturan').invokeMethod('buka');
