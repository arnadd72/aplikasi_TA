import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../deteksi/kelas_daun.dart';
import '../panduan/panduan.dart';

class SesiAdmin {
  const SesiAdmin({required this.email, this.nama});

  final String email;
  final String? nama;
}

/// Draf bersama semua admin, satu per kelas (PRD bagian 8).
class DrafTersimpan {
  const DrafTersimpan({required this.isi, required this.versiDasar, required this.waktu});

  final Map<String, dynamic> isi;

  /// Versi terbit yang dipakai saat draf ini dimulai.
  final int versiDasar;
  final DateTime waktu;
}

/// Arsip satu penerbitan. Tidak pernah diubah atau dihapus.
class VersiArsip {
  const VersiArsip(
      {required this.id, required this.panduan, required this.oleh, this.dipulihkanDari});

  final String id;
  final PanduanTerbit panduan;
  final String oleh;
  final int? dipulihkanDari;
}

class Aktivitas {
  const Aktivitas(
      {required this.waktu,
      required this.oleh,
      required this.kelas,
      required this.versi,
      this.dipulihkanDari});

  final DateTime waktu;
  final String oleh;
  final KelasDaun kelas;
  final int versi;
  final int? dipulihkanDari;

  String get tindakan => dipulihkanDari == null
      ? 'menerbitkan ${kelas.nama} v$versi'
      : 'memulihkan ${kelas.nama} v$dipulihkanDari menjadi v$versi';
}

/// Email atau kata sandi tidak cocok.
class SandiSalah implements Exception {
  const SandiSalah();
}

/// Terlalu sering mencoba masuk.
class TerlaluSering implements Exception {
  const TerlaluSering();
}

/// Server menolak: sesi berakhir atau hak admin dicabut.
class HakDicabut implements Exception {
  const HakDicabut();
}

/// Admin lain sudah menerbitkan [versi] sejak draf ini dimulai.
class VersiBerubah implements Exception {
  const VersiBerubah(this.versi);

  final int versi;
}

/// Akun dan data pengelolaan di Firebase. Galat selain yang disebut di atas
/// berarti server tidak terjangkau. Hak sebenarnya dijaga aturan Firestore.
abstract interface class LayananAdmin {
  Future<SesiAdmin?> sesi();
  Future<void> masuk(String email, String sandi);

  /// Ditanyakan ke server, bukan cache.
  Future<bool> periksaHak();
  Future<void> lupaSandi(String email);
  Future<void> ubahNama(String nama);
  Future<void> keluar();

  Future<Map<KelasDaun, DrafTersimpan>> draf();
  Future<void> simpanDraf(KelasDaun kelas, Map<String, dynamic> isi, int versiDasar);

  /// Menulis konten aktif, arsip [id] dan log sekaligus, lalu menghapus draf
  /// kecuali pada pemulihan. Melempar [VersiBerubah] bila versi aktif bukan [versiDasar].
  Future<PanduanTerbit> terbitkan(
      {required String id,
      required KelasDaun kelas,
      required Map<String, dynamic> isi,
      required int versiDasar,
      int? dipulihkanDari});

  Future<VersiArsip?> arsip(String id);

  /// Terbaru lebih dulu.
  Future<List<VersiArsip>> semuaVersi();
  Future<List<Aktivitas>> aktivitas(int batas);
}

/// Null bila aplikasi dibangun tanpa alamat Firebase.
final layananAdminProvider = Provider<LayananAdmin?>((_) => null);
