import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/format/format.dart';

const int panjangNamaLahanMaks = 40;

/// Satu sawah milik petani (PRD P02). Hanya [nama] yang wajib.
class Lahan {
  const Lahan({
    required this.id,
    required this.nama,
    this.varietas,
    this.luasM2,
    this.tanggalTanam,
    this.catatan,
    this.foto,
  });

  final String id;
  final String nama;
  final String? varietas;
  final double? luasM2;
  final DateTime? tanggalTanam;
  final String? catatan;
  final File? foto;

  /// "Hari ke-45", atau null bila belum ditanam atau tanggalnya kosong.
  String? umur(DateTime kini) {
    final hari = tanggalTanam == null ? 0 : hariKe(tanggalTanam!, kini);
    return hari >= 1 ? 'Hari ke-$hari' : null;
  }
}

abstract interface class LahanRepository {
  /// Dari yang pertama didaftarkan.
  Future<List<Lahan>> semua();

  /// Menambah lahan, atau mengubahnya bila [Lahan.id] sudah ada. Foto dari luar
  /// aplikasi disalin; bila gagal, tidak ada yang tersisa.
  Future<void> simpan(Lahan l);

  /// Menghapus lahan dan fotonya. Pemeriksaannya tetap ada, tanpa lahan.
  Future<void> hapus(Lahan l);
}

class LahanSqlite implements LahanRepository {
  LahanSqlite(this._db, this._folderFoto);

  final Database _db;
  final Directory _folderFoto;

  File _berkas(String nama) => File(join(_folderFoto.path, nama));

  @override
  Future<List<Lahan>> semua() async => [
        for (final b in await _db.query('lahan', orderBy: 'rowid'))
          Lahan(
            id: b['id']! as String,
            nama: b['nama']! as String,
            varietas: b['varietas'] as String?,
            luasM2: b['luas_m2'] as double?,
            tanggalTanam: switch (b['tanggal_tanam']) {
              final String s => DateTime.parse(s),
              _ => null,
            },
            catatan: b['catatan'] as String?,
            foto: switch (b['foto']) { final String s => _berkas(s), _ => null },
          ),
      ];

  @override
  Future<void> simpan(Lahan l) async {
    final lama = (await _db.query('lahan', where: 'id = ?', whereArgs: [l.id])).firstOrNull;
    String? nama;
    File? salinan;
    if (l.foto case final f?) {
      if (equals(dirname(f.path), _folderFoto.path)) {
        nama = basename(f.path);
      } else {
        // Nama baru tiap ganti foto, supaya gambar lama tidak tampil dari cache.
        nama = 'lahan-${l.id}-${DateTime.now().microsecondsSinceEpoch}${extension(f.path)}';
        await _folderFoto.create(recursive: true);
        salinan = _berkas(nama);
      }
    }
    final isi = {
      'nama': l.nama,
      'varietas': l.varietas,
      'luas_m2': l.luasM2,
      'tanggal_tanam': l.tanggalTanam?.toIso8601String().substring(0, 10),
      'catatan': l.catatan,
      'foto': nama,
    };
    try {
      if (salinan != null) await l.foto!.copy(salinan.path);
      if (lama == null) {
        await _db.insert('lahan', {'id': l.id, ...isi});
      } else {
        await _db.update('lahan', isi, where: 'id = ?', whereArgs: [l.id]);
      }
    } catch (_) {
      if (salinan != null && await salinan.exists()) await salinan.delete();
      rethrow;
    }
    if (lama?['foto'] case final String f when f != nama) await _hapusFoto(_berkas(f));
  }

  @override
  Future<void> hapus(Lahan l) async {
    await _db.transaction((t) async {
      await t.update('pemeriksaan', {'lahan_id': null},
          where: 'lahan_id = ?', whereArgs: [l.id]);
      await t.delete('lahan', where: 'id = ?', whereArgs: [l.id]);
    });
    if (l.foto case final f?) await _hapusFoto(f);
  }

  Future<void> _hapusFoto(File f) async {
    try {
      await f.delete();
    } on FileSystemException catch (e) {
      // Datanya sudah tersimpan; foto yang tersisa tidak tampil di mana pun.
      debugPrint('Foto lahan tidak terhapus: $e');
    }
  }
}

/// Di-override di `main` dengan [LahanSqlite] dan di tes dengan repositori memori.
final lahanRepositoryProvider =
    Provider<LahanRepository>((_) => throw UnimplementedError('lahanRepositoryProvider'));

final lahanProvider = FutureProvider<List<Lahan>>(
    (ref) => ref.watch(lahanRepositoryProvider).semua(),
    // Layarnya punya tombol "Coba lagi" sendiri.
    retry: (_, _) => null);

/// Lahan untuk pemeriksaan berikutnya. Diingat selama aplikasi terbuka, supaya
/// memeriksa beberapa daun di satu sawah tidak perlu memilih berulang kali.
class PilihanLahan extends Notifier<String?> {
  @override
  String? build() => null;

  void pilih(String? id) => state = id;
}

final pilihanLahanProvider =
    NotifierProvider<PilihanLahan, String?>(PilihanLahan.new);

/// Null bila belum memilih atau lahannya sudah dihapus.
final lahanTerpilihProvider = Provider<Lahan?>((ref) {
  final id = ref.watch(pilihanLahanProvider);
  return (ref.watch(lahanProvider).value ?? const []).where((l) => l.id == id).firstOrNull;
});
