import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/panduan/panduan.dart';
import '../../features/profil/profil.dart' show Avatar, UkuranTeks;

/// Versi skema. Rencana berikutnya menaikkan angka ini dan menambah tabel
/// lewat `onUpgrade` (PRD bagian 7).
const int versiSkema = 6;

/// [panduanAwal] adalah isi aset [asetPanduan], dipakai saat tabelnya dibuat.
Future<Database> bukaBasisData({
  required String panduanAwal,
  String? path,
  DatabaseFactory? pabrik,
}) async {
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
        await _skema2(db, panduanAwal);
        await _skema3(db);
        await _skema4(db);
        await _skema5(db);
        await _skema6(db);
      },
      onUpgrade: (db, lama, _) async {
        if (lama < 2) await _skema2(db, panduanAwal);
        if (lama < 3) await _skema3(db);
        if (lama < 4) await _skema4(db);
        if (lama < 5) await _skema5(db);
        if (lama < 6) await _skema6(db);
      },
    ),
  );
}

/// Pilihan ukuran teks. Nilainya nama [UkuranTeks].
Future<void> _skema3(Database db) => db.execute(
    "ALTER TABLE profil ADD COLUMN ukuran_teks TEXT NOT NULL DEFAULT 'normal' "
    "CHECK (ukuran_teks IN ('normal', 'besar', 'terbesar'))");

/// Avatar yang dipilih. Nilainya nama [Avatar].
Future<void> _skema4(Database db) =>
    db.execute("ALTER TABLE profil ADD COLUMN avatar TEXT NOT NULL DEFAULT 'caping'");

/// Lahan petani. `pemeriksaan.lahan_id` menunjuk ke sini tanpa kunci asing,
/// karena SQLite tidak bisa menambahkannya ke kolom yang sudah ada.
Future<void> _skema5(Database db) => db.execute('''
    CREATE TABLE lahan (
      id TEXT PRIMARY KEY,
      nama TEXT NOT NULL CHECK (trim(nama) <> ''),
      varietas TEXT,
      luas_m2 REAL CHECK (luas_m2 > 0),
      tanggal_tanam TEXT,
      catatan TEXT,
      foto TEXT
    )''');

/// Cuaca tersimpan dan pengaturan kecil. Kondisi kini dan prakiraan dipisah
/// karena batas simpannya berbeda (PRD bagian 7).
Future<void> _skema6(Database db) async {
  await db.execute('''
    CREATE TABLE cache_cuaca (
      lokasi_id TEXT NOT NULL,
      jenis TEXT NOT NULL CHECK (jenis IN ('kini', 'prakiraan')),
      isi_json TEXT NOT NULL,
      diambil_ms INTEGER NOT NULL,
      PRIMARY KEY (lokasi_id, jenis)
    )''');
  await db.execute('CREATE TABLE pengaturan (kunci TEXT PRIMARY KEY, nilai TEXT NOT NULL)');
}

/// Panduan dan hasil pemeriksaan. `onCreate` dan `onUpgrade` berjalan dalam
/// transaksi, jadi isi yang gagal dibaca membatalkan semuanya.
Future<void> _skema2(Database db, String panduanAwal) async {
  await db.execute('''
    CREATE TABLE panduan (
      kelas TEXT NOT NULL,
      versi INTEGER NOT NULL,
      aktif INTEGER NOT NULL CHECK (aktif IN (0, 1)),
      terbit_ms INTEGER NOT NULL,
      isi_json TEXT NOT NULL,
      PRIMARY KEY (kelas, versi)
    )''');
  await db.execute(
      'CREATE UNIQUE INDEX panduan_satu_aktif ON panduan (kelas) WHERE aktif = 1');
  await db.execute('''
    CREATE TABLE pemeriksaan (
      id TEXT PRIMARY KEY,
      lahan_id TEXT,
      kelas TEXT NOT NULL,
      versi_panduan INTEGER NOT NULL,
      foto TEXT NOT NULL,
      skor REAL NOT NULL CHECK (skor BETWEEN 0 AND 1),
      model_id TEXT NOT NULL,
      waktu_ms INTEGER NOT NULL,
      FOREIGN KEY (kelas, versi_panduan) REFERENCES panduan (kelas, versi)
    )''');
  await isiPanduanAwal(db, panduanAwal);
}
