import 'dart:io';

import 'package:flutter/foundation.dart';

/// Menghapus salinan yang ditinggalkan kamera, galeri, dan pembuat cadangan di
/// [cache]. Tanpa ini foto yang sudah dihapus petani masih ada di aplikasi.
///
/// Isi yang umurnya di bawah satu jam dibiarkan, karena bisa jadi foto yang
/// belum sempat diterima saat Android mematikan aplikasi.
Future<void> bersihkanCache(Directory cache, {DateTime? kini}) async {
  final batas = (kini ?? DateTime.now()).subtract(const Duration(hours: 1));
  try {
    await for (final isi in cache.list()) {
      if ((await isi.stat()).modified.isBefore(batas)) await isi.delete(recursive: true);
    }
  } on FileSystemException catch (e) {
    debugPrint('Cache tidak dibersihkan: $e');
  }
}
