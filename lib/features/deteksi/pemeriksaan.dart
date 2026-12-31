import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'kelas_daun.dart';
import 'pengenal.dart';

/// Satu hasil yang disimpan petani.
class Pemeriksaan {
  const Pemeriksaan({
    required this.id,
    required this.kelas,
    required this.versiPanduan,
    required this.foto,
    required this.skor,
    required this.waktu,
    this.lahanId,
  });

  final String id;
  final KelasDaun kelas;

  /// Panduan yang dilihat petani saat itu, walau kemudian ada versi baru.
  final int versiPanduan;

  /// Salinan foto di folder aplikasi.
  final File foto;
  final double skor;
  final DateTime waktu;

  /// Null bila tidak dikaitkan ke lahan.
  final String? lahanId;
}

abstract interface class PemeriksaanRepository {
  /// Menyalin [foto] lalu mencatat hasilnya. Bila gagal, tidak ada yang tersisa.
  /// [id] yang sudah tersimpan tidak ditulis ulang.
  Future<Pemeriksaan> simpan({
    required String id,
    required File foto,
    required KelasDaun kelas,
    required int versiPanduan,
    required double skor,
    required DateTime waktu,
    String? lahanId,
  });

  /// Mengaitkan hasil ke lahan, atau melepasnya bila [lahanId] null.
  Future<void> aturLahan(Pemeriksaan p, String? lahanId);

  /// Dari yang terbaru.
  Future<List<Pemeriksaan>> semua();

  /// Menghapus hasil beserta salinan fotonya. Foto asli di galeri tidak disentuh.
  Future<void> hapus(Pemeriksaan p);
}

class PemeriksaanSqlite implements PemeriksaanRepository {
  PemeriksaanSqlite(this._db, this._folderFoto);

  final Database _db;
  final Directory _folderFoto;

  @override
  Future<Pemeriksaan> simpan({
    required String id,
    required File foto,
    required KelasDaun kelas,
    required int versiPanduan,
    required double skor,
    required DateTime waktu,
    String? lahanId,
  }) async {
    final ada = await _db.query('pemeriksaan', where: 'id = ?', whereArgs: [id]);
    if (ada.isNotEmpty) return _baca(ada.single);
    final nama = '$id.jpg';
    await _folderFoto.create(recursive: true);
    final salinan = File(join(_folderFoto.path, nama));
    try {
      await foto.copy(salinan.path);
      await _db.insert('pemeriksaan', {
        'id': id,
        'lahan_id': lahanId,
        'kelas': kelas.id,
        'versi_panduan': versiPanduan,
        'foto': nama,
        'skor': skor,
        'model_id': idModel,
        'waktu_ms': waktu.millisecondsSinceEpoch,
      });
    } catch (_) {
      if (await salinan.exists()) await salinan.delete();
      rethrow;
    }
    return Pemeriksaan(
        id: id,
        kelas: kelas,
        versiPanduan: versiPanduan,
        foto: salinan,
        skor: skor,
        waktu: waktu,
        lahanId: lahanId);
  }

  @override
  Future<void> aturLahan(Pemeriksaan p, String? lahanId) => _db.update(
      'pemeriksaan', {'lahan_id': lahanId},
      where: 'id = ?', whereArgs: [p.id]);

  @override
  Future<List<Pemeriksaan>> semua() async =>
      (await _db.query('pemeriksaan', orderBy: 'waktu_ms DESC')).map(_baca).toList();

  @override
  Future<void> hapus(Pemeriksaan p) async {
    await _db.delete('pemeriksaan', where: 'id = ?', whereArgs: [p.id]);
    try {
      await p.foto.delete();
    } on FileSystemException catch (e) {
      // Hasilnya sudah terhapus; foto yang tersisa tidak tampil di mana pun.
      debugPrint('Foto tidak terhapus: $e');
    }
  }

  Pemeriksaan _baca(Map<String, Object?> b) => Pemeriksaan(
        id: b['id']! as String,
        kelas: KelasDaun.dariId(b['kelas']! as String),
        versiPanduan: b['versi_panduan']! as int,
        foto: File(join(_folderFoto.path, b['foto']! as String)),
        skor: b['skor']! as double,
        waktu: DateTime.fromMillisecondsSinceEpoch(b['waktu_ms']! as int),
        lahanId: b['lahan_id'] as String?,
      );
}

/// Di-override di `main` dengan [PemeriksaanSqlite] dan di tes dengan repositori memori.
final pemeriksaanRepositoryProvider = Provider<PemeriksaanRepository>(
    (_) => throw UnimplementedError('pemeriksaanRepositoryProvider'));

/// Semua hasil tersimpan dari yang terbaru.
final riwayatProvider = FutureProvider.autoDispose<List<Pemeriksaan>>(
    (ref) => ref.watch(pemeriksaanRepositoryProvider).semua(),
    // Layar Riwayat punya tombol "Coba lagi" sendiri.
    retry: (_, _) => null);
