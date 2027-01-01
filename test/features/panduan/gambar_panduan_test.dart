import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/panduan/isi_panduan.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:padi_scan/features/panduan/sinkron.dart';

import '../../bantu/konten.dart';
import '../../bantu/pasang.dart';
import '../aksesibilitas_test.dart' show periksa;

void main() {
  const bercak = 'assets/panduan/gambar/bercak.webp';
  const blas = 'assets/panduan/gambar/blas.webp';
  const hawar = 'assets/panduan/gambar/hawar.webp';

  Future<PanduanMemori> tigaFoto() async {
    final repo = PanduanMemori();
    await repo.pasang(terbitan(KelasDaun.blasDaun, 1, gambar: [
      blas,
      {'berkas': bercak, 'jenis': 'penanganan'},
      {'berkas': hawar, 'jenis': 'penanganan'},
    ]));
    return repo;
  }

  final foto = find.byKey(const Key('foto-penanganan'));

  testWidgets('foto penanganan dari admin tampil di Info penyakit dan bisa diperbesar', (t) async {
    await pasangAplikasi(t,
        panduan: await tigaFoto(),
        lokasiAwal: '${Rute.penyakit}/blas_daun',
        ukuran: const Size(360, 1400));
    expect(find.bySemanticsLabel(RegExp('Perbesar foto penanganan')), findsNWidgets(2));
    // Foto gejala satu-satunya sudah menjadi kepala layar.
    expect(find.byKey(const Key('foto-gejala')), findsNothing);
    await t.tap(find.descendant(of: foto, matching: find.byType(InkWell)).first);
    await t.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await t.tap(find.byTooltip('Tutup'));
    await t.pumpAndSettle();
    expect(foto, findsOneWidget);
  });

  testWidgets('panduan hasil pemeriksaan memuat contoh foto gejala dan penanganan', (t) async {
    final p = (await tigaFoto()).semua[KelasDaun.blasDaun.index];
    await pasangAplikasi(t);
    Navigator.of(t.element(find.byType(Scaffold).first)).push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(body: SingleChildScrollView(child: IsiPanduan(p)))));
    await t.pumpAndSettle();
    expect(foto, findsOneWidget);
    await t.ensureVisible(find.text('Gejala'));
    await t.tap(find.text('Gejala'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('foto-gejala')), findsOneWidget);
  });

  testWidgets('pengendalian kimia tersembunyi bila kosong, tampil dengan sumbernya', (t) async {
    final repo = PanduanMemori();
    final isi = isiBawaan(KelasDaun.blasDaun);
    await pasangAplikasi(t,
        panduan: repo, lokasiAwal: '${Rute.penyakit}/blas_daun', ukuran: const Size(360, 1600));
    expect(find.text('Pengendalian kimia'), findsNothing);
    await repo.pasang(PanduanTerbit(
        kelas: KelasDaun.blasDaun,
        versi: 1,
        terbit: DateTime(2027),
        isi: {
          ...isi,
          'kimia': [
            {'judul': 'Ikuti anjuran dinas', 'isi': null, 'sumber': 1},
          ],
          'sumber': [
            ...isi['sumber'] as List,
            {
              'judul': 'Anjuran', 'lembaga': 'Dinas Pertanian', 'tahun': 2026, //
              'tautan': 'https://a.id', 'resmi': true,
            },
          ],
        }));
    await t.pumpWidget(const SizedBox());
    await pasangAplikasi(t,
        panduan: repo, lokasiAwal: '${Rute.penyakit}/blas_daun', ukuran: const Size(360, 1600));
    await t.tap(find.text('Pengendalian kimia'));
    await t.pumpAndSettle();
    expect(find.text('Ikuti anjuran dinas'), findsOneWidget);
    expect(find.text('Dinas Pertanian, 2026'), findsOneWidget);
  });

  for (final skala in [1.0, 2.0]) {
    testWidgets('tiga foto muat di layar kecil, teks $skala', (t) async {
      await pasangAplikasi(t,
          panduan: await tigaFoto(),
          lokasiAwal: '${Rute.penyakit}/blas_daun',
          ukuran: const Size(320, 568),
          skalaTeks: skala);
      await t.scrollUntilVisible(foto, 120, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      await periksa(t);
    });
  }

  group('Perbarui konten di Profil', () {
    final baris = find.ancestor(of: find.text('Perbarui konten'), matching: find.byType(InkWell));
    Future<void> buka(WidgetTester t, SumberKontenPalsu? s, {PanduanMemori? repo}) =>
        pasangAplikasi(t,
            panduan: repo,
            lokasiAwal: Rute.profil,
            ukuran: const Size(360, 1400),
            overrides: [sumberKontenProvider.overrideWithValue(s)]);

    testWidgets('panduan diperiksa sendiri saat aplikasi dibuka', (t) async {
      final s = SumberKontenPalsu()..isi = [terbitan(KelasDaun.blasDaun, 1, ciri: 'Baru')];
      final repo = PanduanMemori();
      await buka(t, s, repo: repo);
      expect(s.diperiksa, 1);
      expect(repo.semua[KelasDaun.blasDaun.index].versi, 1);
      expect(find.textContaining('Terakhir diperiksa'), findsOneWidget);
    });

    testWidgets('ketukan memeriksa lagi dan memberi tahu hasilnya', (t) async {
      final s = SumberKontenPalsu();
      await buka(t, s);
      await t.tap(baris);
      await t.pumpAndSettle();
      expect(s.diperiksa, 2);
      expect(find.text('Panduan sudah yang terbaru'), findsOneWidget);
    });

    testWidgets('unduhan belum lengkap disebut jumlahnya', (t) async {
      final s = SumberKontenPalsu()
        ..isi = [terbitan(KelasDaun.blasDaun, 1, gambar: [gambarUji('x').$1])];
      await buka(t, s);
      expect(find.text('1 panduan menunggu unduhan'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('layanan belum ada: panduan bawaan, ketukan memberi pesan', (t) async {
      await buka(t, null);
      expect(find.text('Panduan bawaan aplikasi'), findsOneWidget);
      await t.tap(baris);
      await t.pumpAndSettle();
      expect(find.textContaining('Belum bisa memeriksa panduan'), findsOneWidget);
    });
  });
}
