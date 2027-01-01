import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' show join;

import '../panduan/draf_panduan.dart';
import '../panduan/panduan.dart';
import '../panduan/sinkron.dart';
import 'drive.dart';
import 'layanan_admin.dart';

enum TahapTerbit { unggah, periksa, terbit }

/// Gambar belum bisa dibaca tanpa akun, jadi petani juga tidak akan bisa.
class GambarTidakTerbaca implements Exception {
  const GambarTidakTerbaca();
}

/// Foto draf disimpan di HP admin yang memilihnya sampai diterbitkan.
class GambarTidakAda implements Exception {
  const GambarTidakAda();
}

/// Satu upaya menerbitkan. Objek yang sama dipakai lagi saat "Coba lagi",
/// supaya gambar tidak diunggah dua kali dan versi tidak terbit dua kali.
class Penerbitan {
  Penerbitan({
    required this.layanan,
    required this.penyimpan,
    required this.sumber,
    required this.folder,
    required this.draf,
    required this.versiDasar,
    this.dipulihkanDari,
    this.jeda = const Duration(seconds: 2),
  }) : id = _idBaru();

  final LayananAdmin layanan;
  final PenyimpanGambar penyimpan;
  final SumberKonten sumber;
  final Directory folder;
  final DrafPanduan draf;
  final int versiDasar;
  final int? dipulihkanDari;
  final Duration jeda;
  final String id;

  /// Permintaan terbit sudah dikirim, tetapi jawabannya tidak diterima.
  bool _belumPasti = false;

  /// Dibuka lewat tautan oleh upaya ini dan belum dipakai versi mana pun.
  final _terbuka = <String>{};

  /// Gambar milik versi yang pernah terbit. Aksesnya tidak boleh ditutup.
  var _terarsip = const <String>{};

  static String _idBaru() {
    final acak = Random.secure();
    return [for (var i = 0; i < 20; i++) acak.nextInt(36).toRadixString(36)].join();
  }

  Future<PanduanTerbit> jalankan(
      void Function(TahapTerbit tahap, int selesai, int semua) maju) async {
    if (draf.kekurangan() case final k when k.isNotEmpty) throw FormatException('$k');
    if (_belumPasti) {
      maju(TahapTerbit.terbit, 0, 1);
      if (await layanan.arsip(id) case final a?) return a.panduan;
      _belumPasti = false;
    }
    if (dipulihkanDari == null) {
      await layanan.simpanDraf(draf.kelas, draf.keJson(), versiDasar);
    }
    _terarsip = {
      for (final v in await layanan.semuaVersi())
        for (final g in v.panduan.isi['gambar'] as List) ?GambarPanduan.dariJson(g).fileId,
    };
    try {
      await _unggah(maju);
      await _periksa(maju);
    } catch (_) {
      await _tutup();
      rethrow;
    }
    maju(TahapTerbit.terbit, 0, 1);
    try {
      return await layanan.terbitkan(
          id: id,
          kelas: draf.kelas,
          isi: draf.keJson(),
          versiDasar: versiDasar,
          dipulihkanDari: dipulihkanDari);
    } on VersiBerubah {
      await _tutup();
      rethrow;
    } on HakDicabut {
      await _tutup();
      rethrow;
    } catch (_) {
      _belumPasti = true;
      if (await _arsipBilaTerjangkau() case final a?) return a.panduan;
      rethrow;
    }
  }

  Future<VersiArsip?> _arsipBilaTerjangkau() async {
    try {
      return await layanan.arsip(id);
    } catch (_) {
      return null;
    }
  }

  Future<void> _unggah(void Function(TahapTerbit, int, int) maju) async {
    final baru = [
      for (final (i, g) in draf.gambar.indexed)
        if (!g.bawaan && g.fileId == null) i,
    ];
    maju(TahapTerbit.unggah, 0, baru.length);
    for (final (n, i) in baru.indexed) {
      final g = draf.gambar[i];
      final f = File(join(folder.path, g.berkas));
      if (!f.existsSync()) throw const GambarTidakAda();
      final bita = await f.readAsBytes();
      if (!cocok(g, bita)) throw const GambarTidakAda();
      draf.gambar[i] = g.salin(fileId: await penyimpan.unggah(g.berkas, bita));
      // Dicatat segera, supaya upaya berikutnya tidak mengunggahnya lagi.
      await layanan.simpanDraf(draf.kelas, draf.keJson(), versiDasar);
      maju(TahapTerbit.unggah, n + 1, baru.length);
    }
  }

  Future<void> _periksa(void Function(TahapTerbit, int, int) maju) async {
    final semua = [
      for (final (i, g) in draf.gambar.indexed)
        if (!g.bawaan) i,
    ];
    maju(TahapTerbit.periksa, 0, semua.length);
    for (final (n, i) in semua.indexed) {
      final id = draf.gambar[i].fileId!;
      // Gambar yang belum pernah terbit selalu dibuka lagi: perantara masih bisa
      // menyimpan salinannya walau aksesnya sudah ditutup.
      if (!_terarsip.contains(id) || !await _terbaca(draf.gambar[i])) {
        if (!_terarsip.contains(id)) _terbuka.add(id);
        draf.gambar[i] = draf.gambar[i].salin(kunci: await penyimpan.bagikan(id));
        var bisa = false;
        // Izin baru kadang perlu beberapa detik sampai berlaku.
        for (var k = 0; k < 4 && !bisa; k++) {
          if (k > 0) await Future<void>.delayed(jeda * k);
          bisa = await _terbaca(draf.gambar[i]);
        }
        if (!bisa) throw const GambarTidakTerbaca();
      }
      maju(TahapTerbit.periksa, n + 1, semua.length);
    }
  }

  /// Lewat jalur yang sama dengan HP petani, tanpa akun admin.
  Future<bool> _terbaca(GambarPanduan g) async {
    final Uint8List bita;
    try {
      bita = await sumber.gambar(g);
    } catch (e) {
      debugPrint('Gambar panduan belum terbaca: ${e.runtimeType}');
      return false;
    }
    return cocok(g, bita);
  }

  /// Mengembalikan gambar yang batal terbit ke status privat.
  // shortcut: yang gagal ditutup hanya dicoba lagi pada upaya berikutnya.
  Future<void> _tutup() async {
    for (final id in _terbuka.toList()) {
      try {
        await penyimpan.cabut(id);
        _terbuka.remove(id);
      } catch (e) {
        debugPrint('Akses gambar belum bisa ditutup: ${e.runtimeType}');
      }
    }
  }
}
