import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show join;
import 'package:sqflite/sqflite.dart';

import '../deteksi/kelas_daun.dart';

const String asetPanduan = 'assets/panduan/panduan.json';

class Sumber {
  Sumber.dariJson(Map<String, dynamic> j)
      : judul = j['judul'] as String,
        lembaga = j['lembaga'] as String,
        tahun = j['tahun'] as int?,
        tautan = j['tautan'] as String,
        resmi = j['resmi'] as bool? ?? false;

  final String judul;
  final String lembaga;
  final int? tahun;
  final String tautan;

  /// Terbitan lembaga resmi, misalnya Dinas Pertanian. Wajib untuk pengendalian kimia.
  final bool resmi;
}

/// Yang ditunjukkan gambar referensi.
enum JenisGambar {
  gejala,
  penanganan;

  String label(KelasDaun k) => switch ((this, k)) {
        (gejala, KelasDaun.daunSehat) => 'Ciri sehat',
        (gejala, _) => 'Gejala',
        (penanganan, KelasDaun.daunSehat) => 'Pemeliharaan',
        (penanganan, _) => 'Penanganan',
      };
}

class GambarPanduan {
  const GambarPanduan(
      {required this.berkas, this.jenis = JenisGambar.gejala, this.fileId, this.kunci});

  /// Panduan bawaan hanya menulis alamat asetnya.
  factory GambarPanduan.dariJson(Object? j) => j is String
      ? GambarPanduan(berkas: j)
      : GambarPanduan(
          berkas: (j! as Map<String, dynamic>)['berkas'] as String,
          jenis: JenisGambar.values.byName((j as Map<String, dynamic>)['jenis'] as String),
          fileId: j['fileId'] as String?,
          kunci: j['kunci'] as String?,
        );

  /// Aset aplikasi, atau nama berkas unduhan: sidik SHA-256 isinya.
  final String berkas;
  final JenisGambar jenis;

  /// Berkas di Google Drive dan kunci sumber dayanya. Kosong bila belum diunggah.
  final String? fileId;
  final String? kunci;

  bool get bawaan => berkas.startsWith('assets/');

  Map<String, dynamic> keJson() =>
      {'berkas': berkas, 'jenis': jenis.name, 'fileId': ?fileId, 'kunci': ?kunci};

  GambarPanduan salin({JenisGambar? jenis, String? fileId, String? kunci}) => GambarPanduan(
      berkas: berkas,
      jenis: jenis ?? this.jenis,
      fileId: fileId ?? this.fileId,
      kunci: kunci ?? this.kunci);
}

class Langkah {
  Langkah.dariJson(Map<String, dynamic> j)
      : judul = j['judul'] as String,
        isi = j['isi'] as String?,
        sumber = j['sumber'] as int?;

  final String judul;
  final String? isi;

  /// Indeks ke [Panduan.sumber]. Kosong hanya pada daun sehat.
  final int? sumber;
}

/// Satu versi panduan untuk satu kondisi daun.
class Panduan {
  Panduan.dariJson(Map<String, dynamic> j, {required this.versi, required this.terbit})
      : kelas = KelasDaun.dariId(j['kelas'] as String),
        ciri = j['ciri'] as String,
        gejala = j['gejala'] as String,
        catatan = j['catatan'] as String?,
        penyebab = j['penyebab'] as String?,
        penanganan = _langkah(j['penanganan']),
        pengantarPencegahan = j['pengantar_pencegahan'] as String?,
        pencegahan = _langkah(j['pencegahan']),
        kapanMintaBantuan = j['minta_bantuan'] as String?,
        kimia = _langkah(j['kimia'] ?? const []),
        sumber = [
          for (final s in j['sumber'] as List) Sumber.dariJson(s as Map<String, dynamic>)
        ],
        gambar = (j['gambar'] as List).map(GambarPanduan.dariJson).toList(),
        kreditGambar = j['kredit_gambar'] as String;

  final KelasDaun kelas;
  final int versi;
  final DateTime terbit;
  final String ciri;
  final String gejala;
  final String? catatan;
  final String? penyebab;
  final List<Langkah> penanganan;
  final String? pengantarPencegahan;
  final List<Langkah> pencegahan;
  final String? kapanMintaBantuan;

  /// Hanya ada bila admin mengisinya, selalu dengan sumber resmi.
  final List<Langkah> kimia;
  final List<Sumber> sumber;

  /// Satu sampai tiga, urut tampil.
  final List<GambarPanduan> gambar;

  /// Foto kepala layar dan kartu.
  GambarPanduan get sampul =>
      gambar.firstWhere((g) => g.jenis == JenisGambar.gejala, orElse: () => gambar.first);

  /// Wajib tampil: sebagian foto berlisensi CC BY dan CC BY-SA.
  final String kreditGambar;

  /// Kalimat untuk dibacakan, urut seperti di layar. Sumber tidak dibacakan.
  List<String> bacaan({bool gejalaDulu = false}) {
    List<String> langkah(List<Langkah> l) =>
        [for (final (i, s) in l.indexed) '${i + 1}. ${s.judul}. ${s.isi ?? ''}'.trim()];
    final g = ['Gejala.', gejala];
    return [
      '${kelas.nama}.',
      ?catatan,
      if (gejalaDulu) ...g,
      kelas == KelasDaun.daunSehat ? 'Pemeliharaan.' : 'Penanganan.',
      ...langkah(penanganan),
      if (pencegahan.isNotEmpty) ...['Pencegahan.', ?pengantarPencegahan, ...langkah(pencegahan)],
      if (kimia.isNotEmpty) ...['Pengendalian kimia.', ...langkah(kimia)],
      if (!gejalaDulu) ...g,
      if (penyebab case final s?) ...['Kemungkinan penyebab.', s],
      if (kapanMintaBantuan case final s?) ...['Kapan minta bantuan penyuluh.', s],
    ];
  }

  static List<Langkah> _langkah(Object? j) =>
      [for (final l in j! as List) Langkah.dariJson(l as Map<String, dynamic>)];
}

/// Isi aset per kelas, urut sesuai [KelasDaun].
/// Melempar bila ada kelas yang hilang atau ganda.
(DateTime, List<Map<String, dynamic>>) _uraiAset(String json) {
  final akar = jsonDecode(json) as Map<String, dynamic>;
  final isi = (akar['panduan'] as List).cast<Map<String, dynamic>>();
  return (
    DateTime.parse(akar['terbit'] as String),
    [for (final k in KelasDaun.values) isi.singleWhere((p) => p['kelas'] == k.id)],
  );
}

/// Panduan versi 0 dari aset.
List<Panduan> bacaPanduanAwal(String json) {
  final (terbit, isi) = _uraiAset(json);
  return [for (final p in isi) Panduan.dariJson(p, versi: 0, terbit: terbit)];
}

Future<void> isiPanduanAwal(DatabaseExecutor db, String json) async {
  bacaPanduanAwal(json); // Isi yang tidak terbaca ditolak sebelum disimpan.
  final (terbit, isi) = _uraiAset(json);
  for (final p in isi) {
    await db.insert('panduan', {
      'kelas': p['kelas'],
      'versi': 0,
      'aktif': 1,
      'terbit_ms': terbit.millisecondsSinceEpoch,
      'isi_json': jsonEncode(p),
    });
  }
}

abstract interface class PanduanRepository {
  /// Panduan aktif, urut sesuai [KelasDaun].
  Future<List<Panduan>> semuaAktif();
  Future<Panduan> aktif(KelasDaun k);

  /// Versi tertentu, walau sudah tidak aktif.
  Future<Panduan> versi(KelasDaun k, int versi);

  /// Mengaktifkan versi terbit. Versi lama tetap tersimpan untuk riwayat.
  Future<void> pasang(PanduanTerbit p);
}

/// Panduan dari server yang belum diperiksa.
class PanduanTerbit {
  const PanduanTerbit(
      {required this.kelas, required this.versi, required this.terbit, required this.isi});

  final KelasDaun kelas;
  final int versi;
  final DateTime terbit;
  final Map<String, dynamic> isi;
}

class PanduanSqlite implements PanduanRepository {
  PanduanSqlite(this._db);

  final Database _db;

  @override
  Future<List<Panduan>> semuaAktif() async {
    final baris = await _db.query('panduan', where: 'aktif = 1');
    return baris.map(_baca).toList()
      ..sort((a, b) => a.kelas.index.compareTo(b.kelas.index));
  }

  @override
  Future<Panduan> aktif(KelasDaun k) async => _baca((await _db
          .query('panduan', where: 'aktif = 1 AND kelas = ?', whereArgs: [k.id]))
      .single);

  @override
  Future<Panduan> versi(KelasDaun k, int versi) async => _baca((await _db.query('panduan',
          where: 'kelas = ? AND versi = ?', whereArgs: [k.id, versi]))
      .single);

  // shortcut: versi lama yang tidak dirujuk riwayat ikut tersimpan. Pangkas bila
  // penerbitan menjadi sering; satu versi paling besar sekitar 1 MB.
  @override
  Future<void> pasang(PanduanTerbit p) => _db.transaction((t) async {
        await t.update('panduan', {'aktif': 0}, where: 'kelas = ?', whereArgs: [p.kelas.id]);
        await t.insert(
            'panduan',
            {
              'kelas': p.kelas.id,
              'versi': p.versi,
              'aktif': 1,
              'terbit_ms': p.terbit.millisecondsSinceEpoch,
              'isi_json': jsonEncode({...p.isi, 'kelas': p.kelas.id}),
            },
            conflictAlgorithm: ConflictAlgorithm.replace);
      });

  Panduan _baca(Map<String, Object?> b) => Panduan.dariJson(
        jsonDecode(b['isi_json']! as String) as Map<String, dynamic>,
        versi: b['versi']! as int,
        terbit: DateTime.fromMillisecondsSinceEpoch(b['terbit_ms']! as int),
      );
}

/// Di-override di `main` dengan [PanduanSqlite] dan di tes dengan repositori memori.
final panduanRepositoryProvider =
    Provider<PanduanRepository>((_) => throw UnimplementedError('panduanRepositoryProvider'));

final semuaPanduanProvider =
    FutureProvider<List<Panduan>>((ref) => ref.watch(panduanRepositoryProvider).semuaAktif());

/// Folder gambar panduan yang diunduh. Di-override di `main`.
final folderPanduanProvider =
    Provider<Directory>((_) => throw UnimplementedError('folderPanduanProvider'));

/// Gambar dari aset, atau dari [folderPanduanProvider].
final gambarPanduanProvider = Provider<ImageProvider Function(GambarPanduan)>((ref) => (g) =>
    g.bawaan
        ? AssetImage(g.berkas)
        : FileImage(File(join(ref.read(folderPanduanProvider).path, g.berkas))));
