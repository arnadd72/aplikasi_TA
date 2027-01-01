import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path/path.dart';

import '../../core/format/format.dart';
import '../../core/tema/warna.dart';
import '../../core/widget/tunggu.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import '../cadangan/berkas_hp.dart';
import '../cadangan/cadangkan.dart' show pesanGagalBerkas;
import '../deteksi/kelas_daun.dart';
import '../deteksi/layar_hasil.dart' show warnaKelas;
import '../deteksi/pemeriksaan.dart';
import '../panduan/panduan.dart';
import '../profil/profil.dart';

/// Lebar foto di PDF dalam piksel; cukup tajam untuk cetakan 2 cm.
const _sisiFoto = 180;

/// Menyimpan [hasil] sebagai PDF di lokasi pilihan petani. [saringan] adalah
/// saringan yang sedang aktif di layar.
Future<void> eksporPdf(
  BuildContext context,
  WidgetRef ref, {
  required List<Pemeriksaan> hasil,
  required Map<String, String> namaLahan,
  required List<String> saringan,
}) async {
  final pesan = ScaffoldMessenger.of(context);
  final kini = ref.read(jamProvider)();
  File? sementara;
  try {
    final profil = await ref.read(profilProvider.future);
    if (!context.mounted) return;
    final berkas = await denganTunggu(context, 'Membuat PDF…', () async {
      final panduan = ref.read(panduanRepositoryProvider);
      final versi = {for (final p in hasil) (p.kelas, p.versiPanduan)}.toList()
        ..sort((a, b) => a.$1.index.compareTo(b.$1.index));
      final bita = await susunPdf(
        nama: profil.nama,
        kini: kini,
        saringan: saringan,
        hasil: hasil,
        namaLahan: namaLahan,
        panduan: [for (final (k, v) in versi) await panduan.versi(k, v)],
      );
      final f = File(join(
          Directory.systemTemp.path, 'riwayat-${DateTime.now().microsecondsSinceEpoch}.pdf'));
      return sementara = await f.writeAsBytes(bita);
    });
    final tersimpan = await ref.read(berkasHpProvider).simpan(berkas,
        nama: 'SIPADI_Riwayat_${kini.toIso8601String().substring(0, 10)}.pdf',
        mime: 'application/pdf');
    if (tersimpan) pesan.showSnackBar(const SnackBar(content: Text('PDF tersimpan')));
  } catch (e) {
    debugPrint('PDF gagal: $e');
    pesan.showSnackBar(
        SnackBar(content: Text(pesanGagalBerkas(e, 'PDF gagal dibuat. Coba lagi.'))));
  } finally {
    sementara?.delete().ignore();
  }
}

typedef _Baris = ({String kondisi, int warna, String waktu, String lahan, String skor, _Foto? foto});
typedef _Foto = ({Uint8List bita, int lebar, int tinggi});

/// Foto kecil yang sudah tegak sesuai EXIF, atau null bila berkasnya hilang.
Future<_Foto?> _foto(File f) async {
  try {
    final codec = await ui.instantiateImageCodecFromBuffer(
        await ui.ImmutableBuffer.fromFilePath(f.path),
        targetWidth: _sisiFoto);
    final gambar = (await codec.getNextFrame()).image;
    final data = await gambar.toByteData(format: ui.ImageByteFormat.rawRgba);
    final hasil =
        (bita: data!.buffer.asUint8List(), lebar: gambar.width, tinggi: gambar.height);
    gambar.dispose();
    codec.dispose();
    return hasil;
  } catch (e) {
    debugPrint('Foto tidak masuk PDF: $e');
    return null;
  }
}

Future<Uint8List> susunPdf({
  required String nama,
  required DateTime kini,
  required List<String> saringan,
  required List<Pemeriksaan> hasil,
  required Map<String, String> namaLahan,
  required List<Panduan> panduan,
}) async {
  final [biasa, tebal] = [
    for (final b in ['Regular', 'Bold']) await rootBundle.load('assets/fonts/PlusJakartaSans-$b.ttf'),
  ];
  final baris = <_Baris>[
    for (final p in hasil)
      (
        kondisi: p.kelas.nama,
        warna: warnaKelas(p.kelas).teks.toARGB32(),
        waktu: '${formatTanggal(p.waktu)}, ${formatJam(p.waktu)}',
        lahan: namaLahan[p.lahanId] ?? 'Tanpa lahan',
        skor: formatSkor(p.skor),
        foto: await _foto(p.foto),
      ),
  ];
  final kepala = [
    'Nama: $nama',
    'Dibuat: ${formatTanggal(kini)}, ${formatJam(kini)}',
    'Jumlah: ${hasil.length} pemeriksaan',
    if (saringan.isNotEmpty) 'Saringan: ${saringan.join(', ')}',
  ];
  return Isolate.run(() => _susun(kepala, baris, panduan, biasa, tebal));
}

Future<Uint8List> _susun(List<String> kepala, List<_Baris> baris, List<Panduan> panduan,
    ByteData biasa, ByteData tebal) {
  final hijau = PdfColor.fromInt(Warna.primer.toARGB32());
  final pudar = PdfColor.fromInt(Warna.tintaLembut.toARGB32());
  final garis = PdfColor.fromInt(Warna.garis.toARGB32());
  final dok = pw.Document(
      title: 'Riwayat pemeriksaan SIPADI',
      theme: pw.ThemeData.withFont(base: pw.Font.ttf(biasa), bold: pw.Font.ttf(tebal)));
  final kecil = pw.TextStyle(fontSize: 9, color: pudar);

  pw.Widget daftar(List<Langkah> l, List<Sumber> sumber) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          for (final (i, s) in l.indexed)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Text('${i + 1}. ${s.judul}'
                  '${s.isi == null ? '' : '${s.judul.endsWith('.') ? '' : '.'} ${s.isi}'}'
                  '${s.sumber == null ? '' : ' [${s.sumber! + 1}]'}'),
            ),
        ],
      );
  pw.Widget sub(String s) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 6, bottom: 3),
      child: pw.Text(s, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)));

  dok.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(40),
    // Bawaannya 20 halaman, terlalu sedikit untuk riwayat satu musim.
    maxPages: 10000,
    footer: (c) => pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text('SIPADI · dugaan dari foto, bukan diagnosis pasti', style: kecil),
        pw.Text('${c.pageNumber} / ${c.pagesCount}', style: kecil),
      ],
    ),
    build: (_) => [
      pw.Text('Riwayat pemeriksaan daun padi',
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: hijau)),
      pw.SizedBox(height: 6),
      for (final k in kepala) pw.Text(k, style: pw.TextStyle(fontSize: 10, color: pudar)),
      pw.SizedBox(height: 12),
      for (final b in baris)
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 7),
          decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: garis))),
          child: pw.Row(children: [
            pw.Container(
              width: 58,
              height: 58,
              color: garis,
              child: switch (b.foto) {
                final f? => pw.Image(
                    pw.RawImage(bytes: f.bita, width: f.lebar, height: f.tinggi),
                    fit: pw.BoxFit.cover),
                null => pw.Center(child: pw.Text('Foto hilang', style: kecil)),
              },
            ),
            pw.SizedBox(width: 12),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(b.kondisi,
                      style: pw.TextStyle(
                          fontSize: 13,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromInt(b.warna))),
                  pw.Text('${b.lahan} · ${b.waktu}', style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            ),
            pw.Text('Skor ${b.skor}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          ]),
        ),
      pw.SizedBox(height: 8),
      pw.Text('Skor menunjukkan keyakinan model terhadap foto, bukan tingkat keparahan.',
          style: kecil),
      for (final p in panduan) ...[
        pw.SizedBox(height: 18),
        pw.Text('Panduan: ${p.kelas.nama}',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: hijau)),
        if (p.catatan case final s?) pw.Text(s),
        sub(p.kelas == KelasDaun.daunSehat ? 'Pemeliharaan' : 'Penanganan'),
        daftar(p.penanganan, p.sumber),
        if (p.pencegahan.isNotEmpty) ...[
          sub('Pencegahan'),
          if (p.pengantarPencegahan case final s?) pw.Text(s),
          daftar(p.pencegahan, p.sumber),
        ],
        for (final (i, s) in p.sumber.indexed)
          pw.Text(
              '[${i + 1}] ${s.lembaga}, ${s.tahun ?? 'tanpa tahun'}. ${s.judul}. ${s.tautan}',
              style: kecil),
      ],
    ],
  ));
  return dok.save();
}
