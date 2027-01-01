import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/pengaturan/pengaturan.dart';
import '../deteksi/kelas_daun.dart';
import '../panduan/panduan.dart';
import '../profil/profil.dart';

const _format = 'sipadi-cadangan';
const _versi = 1;

/// Pengaturan yang ikut pindah. Sisanya milik HP masing-masing.
const _pengaturanPetani = [Kunci.wilayahCuaca, Kunci.kecepatanSuara];

/// Nama berkas dan id dari cadangan dipakai sebagai jalur, jadi hanya nama polos.
final _namaAman = RegExp(r'^[A-Za-z0-9_][A-Za-z0-9._-]*$');

/// Cadangan tidak bisa dipakai. [pesan] tampil ke petani.
class CadanganDitolak implements Exception {
  const CadanganDitolak(this.pesan);

  final String pesan;

  @override
  String toString() => 'CadanganDitolak: $pesan';
}

const _bukanCadangan = CadanganDitolak('Berkas ini bukan cadangan SIPADI.');
const _cadanganRusak = CadanganDitolak('Cadangan ini rusak atau tidak lengkap.');

typedef Jumlah = ({int lahan, int pemeriksaan});

/// Cadangan yang sudah lolos pemeriksaan dan siap dipulihkan.
class IsiCadangan {
  const IsiCadangan({required this.dibuat, required this.jumlah, required this.foto, this.data});

  final DateTime dibuat;
  final Jumlah jumlah;

  /// Jumlah foto pemeriksaan dan lahan.
  final int foto;
  final Map<String, dynamic>? data;
}

abstract interface class Cadangan {
  /// ZIP sementara berisi semua data petani. Pemanggil menghapusnya.
  Future<({File zip, DateTime dibuat, int pemeriksaan})> buat();

  Future<Jumlah> isiHp();

  /// Mengurai dan memeriksa [zip] tanpa menyentuh data petani.
  Future<IsiCadangan> periksa(File zip);

  /// Mengganti semua data petani dengan hasil [periksa] yang terakhir.
  Future<void> pulihkan(IsiCadangan isi);

  /// Membuang hasil [periksa] yang tidak jadi dipakai.
  Future<void> batal();
}

class CadanganSqlite implements Cadangan {
  CadanganSqlite(this._db, {required Directory data, required this.cache})
      : foto = Directory(join(data.path, 'foto')),
        panduan = Directory(join(data.path, 'panduan')),
        _olah = Directory(join(data.path, 'pulih'));

  final Database _db;
  final Directory foto;

  /// Gambar panduan yang diunduh; gambar bawaan ada di aset.
  final Directory panduan;
  final Directory cache;

  /// Isi cadangan yang sedang diperiksa. Satu penyimpanan dengan [foto], supaya
  /// pemindahannya tidak memerlukan ruang tambahan.
  final Directory _olah;

  @override
  Future<Jumlah> isiHp() async {
    Future<int> hitung(String t) async =>
        Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM $t'))!;
    return (lahan: await hitung('lahan'), pemeriksaan: await hitung('pemeriksaan'));
  }

  @override
  Future<({File zip, DateTime dibuat, int pemeriksaan})> buat() async {
    final dibuat = DateTime.now();
    final data = await _db.transaction((t) async => {
          'profil': (await t.query('profil',
                  columns: ['nama', 'ukuran_teks', 'avatar'], where: 'id = 1'))
              .single,
          'pengaturan': {
            for (final b in await t.query('pengaturan'))
              if (_pengaturanPetani.any((k) => k.name == b['kunci']))
                b['kunci']! as String: b['nilai'],
          },
          'lahan': await t.query('lahan', orderBy: 'rowid'),
          'pemeriksaan': await t.query('pemeriksaan', orderBy: 'rowid'),
          'panduan': await t.rawQuery('''
              SELECT kelas, versi, terbit_ms, isi_json FROM panduan p
              WHERE EXISTS (SELECT 1 FROM pemeriksaan x
                WHERE x.kelas = p.kelas AND x.versi_panduan = p.versi)'''),
        });
    final berkas = {
      for (final n in _namaFoto(data)) 'foto/$n': join(foto.path, n),
      for (final n in _gambarUnduhan(data)) 'panduan/$n': join(panduan.path, n),
    };
    await cache.create(recursive: true);
    final zip = File(join(cache.path, 'cadangan-${dibuat.microsecondsSinceEpoch}.zip'));
    final isi = {
      'format': _format,
      'versi': _versi,
      'dibuat_ms': dibuat.millisecondsSinceEpoch,
      'data': data,
    };
    final tujuan = zip.path;
    try {
      await Isolate.run(() => _bungkus(tujuan, isi, berkas));
    } catch (_) {
      if (await zip.exists()) await zip.delete();
      rethrow;
    }
    return (zip: zip, dibuat: dibuat, pemeriksaan: (data['pemeriksaan']! as List).length);
  }

  @override
  Future<IsiCadangan> periksa(File zip) async {
    await batal();
    final (asal, tujuan) = (zip.path, _olah.path);
    try {
      final akar = await Isolate.run(() => _bongkar(asal, tujuan));
      final data = akar['data'] as Map<String, dynamic>;
      return IsiCadangan(
        dibuat: DateTime.fromMillisecondsSinceEpoch(akar['dibuat_ms'] as int),
        jumlah: (
          lahan: (data['lahan'] as List).length,
          pemeriksaan: (data['pemeriksaan'] as List).length
        ),
        foto: _namaFoto(data).length,
        data: data,
      );
    } catch (_) {
      await batal();
      rethrow;
    }
  }

  @override
  Future<void> pulihkan(IsiCadangan isi) async {
    final data = isi.data!;
    // Nama baru, supaya foto lama tetap utuh sampai datanya benar-benar diganti
    // dan gambar lama tidak tampil dari cache.
    final awalan = 'c${DateTime.now().microsecondsSinceEpoch}-';
    String? baru(Object? n) => n == null ? null : '$awalan$n';
    try {
      await foto.create(recursive: true);
      for (final n in _namaFoto(data)) {
        final asal = File(join(_olah.path, 'foto', n));
        if (await asal.exists()) await asal.rename(join(foto.path, baru(n)));
      }
      for (final n in _gambarUnduhan(data)) {
        // Namanya sidik isinya, jadi berkas yang sudah ada pasti sama.
        await panduan.create(recursive: true);
        await File(join(_olah.path, 'panduan', n)).rename(join(panduan.path, n));
      }
      await _db.transaction((t) async {
        await t.delete('pemeriksaan');
        await t.delete('lahan');
        for (final k in _pengaturanPetani) {
          await t.delete('pengaturan', where: 'kunci = ?', whereArgs: [k.name]);
        }
        await t.update('profil', {...data['profil'] as Map<String, dynamic>, 'sudah_sambutan': 1},
            where: 'id = 1');
        for (final MapEntry(:key, :value) in {
          ...data['pengaturan'] as Map<String, dynamic>,
          // Isi HP sekarang sama dengan berkas ini.
          Kunci.cadanganTerakhir.name: '${isi.dibuat.millisecondsSinceEpoch}',
        }.entries) {
          await t.insert('pengaturan', {'kunci': key, 'nilai': value},
              conflictAlgorithm: ConflictAlgorithm.replace);
        }
        for (final l in _baris(data, 'lahan')) {
          await t.insert('lahan', {...l, 'foto': baru(l['foto'])});
        }
        for (final p in _baris(data, 'panduan')) {
          // Panduan yang aktif di HP ini dipertahankan.
          await t.insert('panduan', {...p, 'aktif': 0},
              conflictAlgorithm: ConflictAlgorithm.ignore);
        }
        for (final p in _baris(data, 'pemeriksaan')) {
          await t.insert('pemeriksaan', {...p, 'foto': baru(p['foto'])});
        }
      });
    } finally {
      // Berhasil: membuang foto lama. Gagal: membuang foto yang baru dipindah.
      await rapikan();
    }
  }

  @override
  Future<void> batal() async {
    if (await _olah.exists()) await _olah.delete(recursive: true);
  }

  /// Membersihkan pemulihan yang terputus. Datanya sendiri berada dalam satu
  /// transaksi, jadi hanya foto tanpa pemilik yang bisa tersisa.
  Future<void> rapikanBilaTerputus() async {
    if (await _olah.exists()) await rapikan();
  }

  @visibleForTesting
  Future<void> rapikan() async {
    try {
      final dipakai = {
        for (final t in ['pemeriksaan', 'lahan'])
          for (final b in await _db.query(t, columns: ['foto'])) b['foto'],
      };
      if (await foto.exists()) {
        await for (final f in foto.list()) {
          if (f is File && !dipakai.contains(basename(f.path))) await f.delete();
        }
      }
      await batal();
    } on FileSystemException catch (e) {
      debugPrint('Sisa pemulihan belum bersih: $e');
    }
  }
}

List<Map<String, dynamic>> _baris(Map<String, dynamic> data, String t) =>
    (data[t] as List).cast<Map<String, dynamic>>();

Set<String> _namaFoto(Map<String, dynamic> data) => {
      for (final t in ['pemeriksaan', 'lahan'])
        for (final b in data[t] as List) ?(b as Map)['foto'] as String?,
    };

/// Gambar panduan di luar aset aplikasi.
Set<String> _gambarUnduhan(Map<String, dynamic> data) => {
      for (final p in data['panduan'] as List)
        for (final g in (jsonDecode((p as Map)['isi_json'] as String) as Map)['gambar'] as List)
          if (GambarPanduan.dariJson(g) case final g when !g.bawaan) g.berkas,
    };

Future<String> _sidik(File f) async => '${await sha256.bind(f.openRead()).first}';

Future<void> _bungkus(
    String zip, Map<String, Object?> isi, Map<String, String> berkas) async {
  final ada = <String, Object?>{};
  for (final MapEntry(:key, :value) in berkas.entries) {
    final f = File(value);
    // Foto yang sudah hilang dari HP tidak boleh menggagalkan seluruh cadangan.
    ada[key] = f.existsSync() ? {'ukuran': f.lengthSync(), 'sha256': await _sidik(f)} : null;
  }
  final z = ZipFileEncoder()..create(zip);
  try {
    z.addArchiveFile(ArchiveFile.string('cadangan.json', jsonEncode({...isi, 'berkas': ada})));
    for (final MapEntry(:key, :value) in berkas.entries) {
      // JPG sudah padat; disimpan apa adanya supaya cepat.
      if (ada[key] != null) await z.addFile(File(value), key, ZipFileEncoder.store);
    }
  } finally {
    await z.close();
  }
}

/// Mengurai ke [tujuan] dan memeriksa semuanya. Melempar [CadanganDitolak].
Future<Map<String, dynamic>> _bongkar(String zip, String tujuan) async {
  final masuk = InputFileStream(zip);
  try {
    final Archive arsip;
    final Map<String, dynamic> akar;
    try {
      arsip = ZipDecoder().decodeStream(masuk);
      akar = jsonDecode(utf8.decode(arsip.find('cadangan.json')!.readBytes()!))
          as Map<String, dynamic>;
      if (akar['format'] != _format) throw _bukanCadangan;
    } catch (_) {
      throw _bukanCadangan;
    }
    if (akar['versi'] case final int v when v > _versi) {
      throw const CadanganDitolak(
          'Cadangan ini dari SIPADI yang lebih baru. Perbarui aplikasi dulu.');
    }
    try {
      final berkas = akar['berkas'] as Map<String, dynamic>;
      _periksaData(akar['data'] as Map<String, dynamic>, berkas);
      akar['dibuat_ms'] as int;
      for (final MapEntry(:key, :value) in berkas.entries) {
        if (value == null) continue;
        final bagian = key.split('/');
        if (bagian.length != 2 ||
            !const ['foto', 'panduan'].contains(bagian[0]) ||
            !_namaAman.hasMatch(bagian[1])) {
          throw _cadanganRusak;
        }
        final asal = arsip.find(key)!;
        // Ukuran dicek sebelum ditulis, supaya isi palsu tidak memenuhi HP.
        if (asal.size != value['ukuran']) throw _cadanganRusak;
        final f = File(join(tujuan, bagian[0], bagian[1]))..parent.createSync(recursive: true);
        final keluar = OutputFileStream(f.path);
        try {
          asal.writeContent(keluar);
        } finally {
          await keluar.close();
        }
        if (await _sidik(f) != value['sha256']) throw _cadanganRusak;
      }
    } on FileSystemException {
      rethrow;
    } on CadanganDitolak {
      rethrow;
    } catch (_) {
      // Bentuk yang tidak dikenal: salah tipe, kolom hilang, ZIP terpotong.
      throw _cadanganRusak;
    }
    return akar;
  } finally {
    await masuk.close();
  }
}

/// Memeriksa tipe, isi dan hubungan setiap baris, lalu membuang kolom asing.
void _periksaData(Map<String, dynamic> data, Map<String, dynamic> berkas) {
  void wajib(bool benar) {
    if (!benar) throw _cadanganRusak;
  }

  Map<String, dynamic> ambil(Object? b, List<String> kolom) =>
      {for (final k in kolom) k: (b! as Map<String, dynamic>)[k]};
  String id(Object? v) {
    wajib(_namaAman.hasMatch(v! as String));
    return v as String;
  }

  void foto(Object? v) => wajib(berkas.containsKey('foto/${id(v)}'));

  final profil = data['profil'] = ambil(data['profil'], ['nama', 'ukuran_teks', 'avatar']);
  profil['nama'] = normalisasiNama(profil['nama'] as String);
  UkuranTeks.values.byName(profil['ukuran_teks'] as String);
  profil['avatar'] as String;

  data['pengaturan'] = {
    for (final MapEntry(:key, :value) in (data['pengaturan'] as Map<String, dynamic>).entries)
      if (_pengaturanPetani.any((k) => k.name == key)) key: value as String,
  };

  final lahan = <String>{};
  data['lahan'] = [
    for (final b in data['lahan'] as List)
      ambil(b, ['id', 'nama', 'varietas', 'luas_m2', 'tanggal_tanam', 'catatan', 'foto']),
  ];
  for (final l in _baris(data, 'lahan')) {
    wajib(lahan.add(id(l['id'])));
    wajib((l['nama'] as String).trim().isNotEmpty);
    l['varietas'] as String?;
    l['catatan'] as String?;
    final luas = l['luas_m2'] = (l['luas_m2'] as num?)?.toDouble();
    wajib(luas == null || luas > 0);
    if (l['tanggal_tanam'] case final String t) DateTime.parse(t);
    l['tanggal_tanam'] as String?;
    if (l['foto'] != null) foto(l['foto']);
  }

  final panduan = <(String, int)>{};
  data['panduan'] = [
    for (final b in data['panduan'] as List) ambil(b, ['kelas', 'versi', 'terbit_ms', 'isi_json']),
  ];
  for (final p in _baris(data, 'panduan')) {
    final isi = Panduan.dariJson(jsonDecode(p['isi_json'] as String) as Map<String, dynamic>,
        versi: p['versi'] as int,
        terbit: DateTime.fromMillisecondsSinceEpoch(p['terbit_ms'] as int));
    wajib(isi.kelas.id == p['kelas'] && panduan.add((isi.kelas.id, isi.versi)));
    for (final g in isi.gambar) {
      if (!g.bawaan) wajib(berkas['panduan/${id(g.berkas)}'] != null);
    }
  }

  final pemeriksaan = <String>{};
  data['pemeriksaan'] = [
    for (final b in data['pemeriksaan'] as List)
      ambil(b, [
        'id', 'lahan_id', 'kelas', 'versi_panduan', 'foto', 'skor', 'model_id', 'waktu_ms', //
      ]),
  ];
  for (final p in _baris(data, 'pemeriksaan')) {
    wajib(pemeriksaan.add(id(p['id'])));
    wajib(p['lahan_id'] == null || lahan.contains(p['lahan_id']));
    KelasDaun.dariId(p['kelas'] as String);
    wajib(panduan.contains((p['kelas'], p['versi_panduan'])));
    foto(p['foto']);
    final skor = p['skor'] = (p['skor'] as num).toDouble();
    wajib(skor >= 0 && skor <= 1);
    p['model_id'] as String;
    p['waktu_ms'] as int;
  }
}

/// Di-override di `main` dengan [CadanganSqlite] dan di tes dengan tiruan.
final cadanganProvider =
    Provider<Cadangan>((_) => throw UnimplementedError('cadanganProvider'));
