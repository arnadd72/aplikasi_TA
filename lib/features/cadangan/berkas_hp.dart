import 'dart:io';

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pemilih berkas Android. Tidak memerlukan izin penyimpanan.
abstract interface class BerkasHp {
  /// False bila petani membatalkan pemilihan lokasi.
  Future<bool> simpan(File f, {required String nama, required String mime});

  /// Salinan berkas pilihan di cache, atau null bila dibatalkan.
  Future<File?> bukaZip();
}

class BerkasHpAndroid implements BerkasHp {
  const BerkasHpAndroid();

  @override
  Future<bool> simpan(File f, {required String nama, required String mime}) async =>
      await FlutterFileDialog.saveFile(
          params: SaveFileDialogParams(
              sourceFilePath: f.path, fileName: nama, mimeTypesFilter: [mime])) !=
      null;

  @override
  Future<File?> bukaZip() async {
    final jalur = await FlutterFileDialog.pickFile(
        // Sebagian pengelola berkas memberi jenis umum pada ZIP.
        params: const OpenFileDialogParams(mimeTypesFilter: [
      'application/zip',
      'application/x-zip-compressed',
      'application/octet-stream',
    ]));
    return jalur == null ? null : File(jalur);
  }
}

final berkasHpProvider = Provider<BerkasHp>((_) => const BerkasHpAndroid());
