import 'dart:convert';

import '../deteksi/kelas_daun.dart';
import 'panduan.dart';

const int gambarMaks = 3;

enum BagianDraf {
  gambar('Gambar'),
  ciri('Deskripsi'),
  gejala('Gejala'),
  penanganan('Langkah penanganan'),
  pencegahan('Pencegahan'),
  kimia('Pengendalian kimia'),
  penyebab('Kemungkinan penyebab'),
  bantuan('Kapan minta bantuan penyuluh'),
  sumber('Sumber');

  const BagianDraf(this.judul);

  final String judul;
}

class SumberDraf {
  SumberDraf(
      {this.judul = '', this.lembaga = '', this.tahun, this.tautan = '', this.resmi = false});

  SumberDraf.dariJson(Map<String, dynamic> j)
      : judul = j['judul'] as String,
        lembaga = j['lembaga'] as String,
        tahun = j['tahun'] as int?,
        tautan = j['tautan'] as String,
        resmi = j['resmi'] as bool? ?? false;

  String judul;
  String lembaga;
  int? tahun;
  String tautan;
  bool resmi;

  bool get lengkap {
    final u = Uri.tryParse(tautan.trim());
    return judul.trim().isNotEmpty &&
        lembaga.trim().isNotEmpty &&
        u != null &&
        (u.isScheme('https') || u.isScheme('http')) &&
        u.host.isNotEmpty;
  }

  Map<String, dynamic> keJson() => {
        'judul': judul.trim(),
        'lembaga': lembaga.trim(),
        'tahun': tahun,
        'tautan': tautan.trim(),
        'resmi': resmi,
      };
}

class LangkahDraf {
  LangkahDraf({this.judul = '', this.isi = '', this.sumber});

  String judul;
  String isi;
  SumberDraf? sumber;
}

/// Isi panduan yang sedang disunting admin. Langkah memegang sumbernya
/// langsung, supaya tidak salah tunjuk saat urutannya berubah.
///
/// Aturannya juga dipakai HP petani untuk menolak terbitan yang tidak lengkap.
class DrafPanduan {
  DrafPanduan.dariJson(Map<String, dynamic> j)
      : kelas = KelasDaun.dariId(j['kelas'] as String),
        ciri = j['ciri'] as String,
        gejala = j['gejala'] as String,
        catatan = j['catatan'] as String? ?? '',
        penyebab = j['penyebab'] as String? ?? '',
        pengantarPencegahan = j['pengantar_pencegahan'] as String? ?? '',
        bantuan = j['minta_bantuan'] as String? ?? '',
        kreditGambar = j['kredit_gambar'] as String,
        gambar = (j['gambar'] as List).map(GambarPanduan.dariJson).toList(),
        sumber = [
          for (final s in j['sumber'] as List) SumberDraf.dariJson(s as Map<String, dynamic>)
        ] {
    List<LangkahDraf> langkah(Object? l) => [
          for (final b in (l as List?) ?? const [])
            LangkahDraf(
              judul: (b as Map<String, dynamic>)['judul'] as String,
              isi: b['isi'] as String? ?? '',
              sumber: switch (b['sumber'] as int?) { final i? => sumber[i], null => null },
            ),
        ];
    penanganan = langkah(j['penanganan']);
    pencegahan = langkah(j['pencegahan']);
    kimia = langkah(j['kimia']);
  }

  final KelasDaun kelas;
  String ciri;
  String gejala;
  String catatan;
  String penyebab;
  String pengantarPencegahan;
  String bantuan;
  String kreditGambar;
  final List<GambarPanduan> gambar;
  final List<SumberDraf> sumber;
  late final List<LangkahDraf> penanganan;
  late final List<LangkahDraf> pencegahan;
  late final List<LangkahDraf> kimia;

  void hapusSumber(SumberDraf s) {
    sumber.remove(s);
    for (final l in [...penanganan, ...pencegahan, ...kimia]) {
      if (identical(l.sumber, s)) l.sumber = null;
    }
  }

  Map<String, dynamic> keJson() {
    String? isi(String s) => s.trim().isEmpty ? null : s.trim();
    List<Map<String, dynamic>> langkah(List<LangkahDraf> l) => [
          for (final b in l)
            {
              'judul': b.judul.trim(),
              'isi': isi(b.isi),
              'sumber': b.sumber == null ? null : sumber.indexOf(b.sumber!),
            },
        ];
    return {
      'kelas': kelas.id,
      'ciri': ciri.trim(),
      'gejala': gejala.trim(),
      'catatan': isi(catatan),
      'penyebab': isi(penyebab),
      'penanganan': langkah(penanganan),
      'pengantar_pencegahan': isi(pengantarPencegahan),
      'pencegahan': langkah(pencegahan),
      'minta_bantuan': isi(bantuan),
      'kimia': langkah(kimia),
      'sumber': [for (final s in sumber) s.keJson()],
      'gambar': [for (final g in gambar) g.keJson()],
      'kredit_gambar': kreditGambar.trim(),
    };
  }

  static final _unduhan = RegExp(r'^[0-9a-f]{64}\.jpg$');
  static final _bawaan = RegExp(r'^assets/panduan/gambar/[a-z0-9_-]+\.webp$');

  /// Bagian yang membuat panduan belum boleh terbit (PRD 3.2), dengan sebabnya.
  Map<BagianDraf, String> kekurangan() {
    final sehat = kelas == KelasDaun.daunSehat;
    String? langkah(List<LangkahDraf> l, {bool wajibSumber = true}) =>
        l.any((b) => b.judul.trim().isEmpty)
            ? 'ada yang belum diisi'
            : wajibSumber && l.any((b) => b.sumber == null)
                ? 'sumber kurang'
                : null;
    String? teks(String s) => s.trim().isEmpty ? 'belum diisi' : null;
    final hasil = {
      BagianDraf.gambar: gambar.isEmpty
          ? 'belum ada'
          : gambar.length > gambarMaks
              ? 'paling banyak $gambarMaks'
              : gambar.any((g) => !(g.bawaan ? _bawaan : _unduhan).hasMatch(g.berkas))
                  ? 'gambar tidak dikenal'
                  : kreditGambar.trim().isEmpty
                      ? 'asal foto belum diisi'
                      : null,
      BagianDraf.ciri: teks(ciri),
      BagianDraf.gejala: teks(gejala),
      BagianDraf.penanganan:
          penanganan.isEmpty ? 'belum diisi' : langkah(penanganan, wajibSumber: !sehat),
      BagianDraf.pencegahan: langkah(pencegahan, wajibSumber: !sehat),
      BagianDraf.kimia: kimia.isEmpty
          ? null
          : sehat
              ? 'tidak berlaku untuk daun sehat'
              : langkah(kimia) ??
                  (kimia.any((b) => !b.sumber!.resmi) ? 'perlu sumber resmi' : null),
      BagianDraf.penyebab: sehat ? null : teks(penyebab),
      BagianDraf.sumber: sumber.any((s) => !s.lengkap) ? 'belum lengkap' : null,
    };
    return {
      for (final MapEntry(:key, :value) in hasil.entries) key: ?value,
    };
  }

  /// Yang berbeda dari [lama], untuk ringkasan sebelum menerbitkan.
  List<String> perubahan(DrafPanduan lama) {
    final (a, b) = (lama.keJson(), keJson());
    bool beda(String k) => jsonEncode(a[k]) != jsonEncode(b[k]);
    // Sumber dibandingkan isinya, bukan nomor urutnya.
    List<String> langkah(DrafPanduan d, List<LangkahDraf> l) => [
          for (final s in l)
            jsonEncode([s.judul.trim(), s.isi.trim(), s.sumber?.keJson()]),
        ];
    final gambarLama = {for (final g in lama.gambar) g.berkas};
    final gambarBaru = gambar.where((g) => !gambarLama.contains(g.berkas)).length;
    final (pa, pb) = (langkah(lama, lama.penanganan), langkah(this, penanganan));
    return [
      if (gambarBaru > 0)
        '$gambarBaru gambar baru'
      else if ([for (final g in gambar) (g.berkas, g.jenis)].join() !=
          [for (final g in lama.gambar) (g.berkas, g.jenis)].join())
        'Gambar'
      else if (beda('kredit_gambar'))
        'Asal foto',
      if (beda('ciri')) 'Deskripsi',
      if (beda('gejala')) 'Gejala',
      if (beda('catatan')) 'Catatan',
      for (final (i, s) in pb.indexed)
        if (i >= pa.length || pa[i] != s) 'Langkah ${i + 1}',
      if (pb.length < pa.length) '${pa.length - pb.length} langkah dihapus',
      if (beda('pengantar_pencegahan') ||
          langkah(lama, lama.pencegahan).join() != langkah(this, pencegahan).join())
        'Pencegahan',
      if (langkah(lama, lama.kimia).join() != langkah(this, kimia).join()) 'Pengendalian kimia',
      if (beda('penyebab')) 'Kemungkinan penyebab',
      if (beda('minta_bantuan')) 'Kapan minta bantuan penyuluh',
      if (beda('sumber')) 'Sumber',
    ];
  }
}
