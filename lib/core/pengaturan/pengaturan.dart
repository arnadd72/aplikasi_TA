import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

/// Nilai kecil yang harus diingat antarpembukaan, selain isi profil.
/// Nama kunci tersimpan di basis data; jangan diubah.
enum Kunci { wilayahCuaca, kecepatanSuara, cadanganTerakhir, kontenTerakhir, kontenTertunda }

abstract interface class PengaturanRepository {
  Future<String?> baca(Kunci k);

  /// Null menghapus nilainya.
  Future<void> tulis(Kunci k, String? nilai);
}

class PengaturanSqlite implements PengaturanRepository {
  PengaturanSqlite(this._db);

  final Database _db;

  @override
  Future<String?> baca(Kunci k) async {
    final b = await _db.query('pengaturan', where: 'kunci = ?', whereArgs: [k.name]);
    return b.firstOrNull?['nilai'] as String?;
  }

  @override
  Future<void> tulis(Kunci k, String? nilai) => nilai == null
      ? _db.delete('pengaturan', where: 'kunci = ?', whereArgs: [k.name])
      : _db.insert('pengaturan', {'kunci': k.name, 'nilai': nilai},
          conflictAlgorithm: ConflictAlgorithm.replace);
}

/// Di-override di `main` dengan [PengaturanSqlite] dan di tes dengan repositori memori.
final pengaturanRepositoryProvider = Provider<PengaturanRepository>(
    (_) => throw UnimplementedError('pengaturanRepositoryProvider'));
