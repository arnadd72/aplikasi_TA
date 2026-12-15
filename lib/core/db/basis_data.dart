import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Versi skema. Rencana berikutnya menaikkan angka ini dan menambah tabel
/// lewat `onUpgrade` (PRD bagian 7).
const int versiSkema = 1;

Future<Database> bukaBasisData({String? path, DatabaseFactory? pabrik}) async {
  final f = pabrik ?? databaseFactory;
  final lokasi = path ?? join(await f.getDatabasesPath(), 'sipadi.db');
  return f.openDatabase(
    lokasi,
    options: OpenDatabaseOptions(
      version: versiSkema,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE profil (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            nama TEXT NOT NULL DEFAULT 'Petani',
            sudah_sambutan INTEGER NOT NULL DEFAULT 0 CHECK (sudah_sambutan IN (0, 1))
          )''');
        await db.insert('profil', {'id': 1});
      },
    ),
  );
}
