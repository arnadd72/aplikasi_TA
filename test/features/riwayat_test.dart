import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart';
import 'package:padi_scan/features/deteksi/alur_periksa.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/pemeriksaan.dart';
import 'package:padi_scan/features/lahan/lahan.dart';

import '../bantu/pasang.dart';
import 'aksesibilitas_test.dart' show periksa;
import 'deteksi/layar_periksa_test.dart' show AlurTetap, dikenali;

Pemeriksaan hasil(String id, KelasDaun kelas, double skor, DateTime waktu,
        {int versi = 0, String? lahan}) =>
    Pemeriksaan(
        id: id,
        kelas: kelas,
        versiPanduan: versi,
        foto: File('assets/panduan/gambar/bercak.webp'),
        skor: skor,
        waktu: waktu,
        lahanId: lahan);

/// Lima hasil dilihat pada 15 Des 2026 pukul 09.05.
List<Pemeriksaan> contohRiwayat() => [
      hasil('a', KelasDaun.blasDaun, .92, DateTime(2026, 12, 15, 8, 14), versi: 3),
      hasil('b', KelasDaun.daunSehat, .97, DateTime(2026, 12, 15, 7, 30)),
      hasil('c', KelasDaun.bercakCokelat, .88, DateTime(2026, 12, 14, 16, 40)),
      hasil('d', KelasDaun.blasDaun, .79, DateTime(2026, 12, 10, 7, 5)),
      hasil('e', KelasDaun.hawarDaun, .95, DateTime(2026, 11, 2, 10, 22)),
    ];

final Override jamRiwayat =
    jamProvider.overrideWithValue(() => DateTime(2026, 12, 15, 9, 5));

void main() {
  late PemeriksaanMemori simpanan;
  late PanduanMemori panduan;

  Future<void> pasang(WidgetTester t,
      {List<Pemeriksaan>? isi,
      bool gagal = false,
      double skala = 1,
      Size ukuran = const Size(360, 760)}) async {
    simpanan = PemeriksaanMemori(isi ?? contohRiwayat())..gagal = gagal;
    panduan = PanduanMemori();
    await pasangAplikasi(t,
        lokasiAwal: Rute.riwayat,
        pemeriksaan: simpanan,
        panduan: panduan,
        skalaTeks: skala,
        ukuran: ukuran,
        overrides: [jamRiwayat]);
  }

  Finder baris(String id) => find.byKey(Key('riwayat-$id'));

  Future<void> saring(WidgetTester t, String saringan, String pilihan) async {
    await t.tap(find.widgetWithText(OutlinedButton, saringan));
    await t.pumpAndSettle();
    await t.tap(find.descendant(of: find.byType(BottomSheet), matching: find.text(pilihan)));
    await t.pumpAndSettle();
  }

  Future<void> hapus(WidgetTester t, String id, {String jawab = 'Hapus'}) async {
    await t.tap(baris(id));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Hapus hasil'));
    await t.pumpAndSettle();
    expect(find.text('Hapus hasil ini?'), findsOneWidget);
    await t.tap(find.widgetWithText(TextButton, jawab));
    await t.pumpAndSettle();
  }

  testWidgets('hasil dikelompokkan per hari dari yang terbaru', (t) async {
    await pasang(t);
    double atas(Finder f) => t.getTopLeft(f).dy;
    final urut = [
      find.text('Hari ini'),
      baris('a'),
      baris('b'),
      find.text('Kemarin'),
      baris('c'),
      find.text('10 Des 2026'),
      baris('d'),
      find.text('2 Nov 2026'),
      baris('e'),
    ];
    for (var i = 1; i < urut.length; i++) {
      expect(atas(urut[i]), greaterThan(atas(urut[i - 1])));
    }
    for (final s in ['Blas daun', 'Pukul 08.14', '92%']) {
      expect(find.descendant(of: baris('a'), matching: find.text(s)), findsOneWidget);
    }
  });

  testWidgets('belum ada hasil: tombol Periksa daun membuka kamera', (t) async {
    await pasang(t, isi: []);
    expect(find.text('Belum ada pemeriksaan tersimpan'), findsOneWidget);
    expect(find.text('Kondisi'), findsNothing);
    await t.tap(find.text('Periksa daun'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-periksa')), findsOneWidget);
  });

  testWidgets('saringan kondisi, lalu dihapus dengan mengetuk chipnya', (t) async {
    await pasang(t);
    await saring(t, 'Kondisi', 'Blas daun');
    expect(baris('a'), findsOneWidget);
    expect(baris('d'), findsOneWidget);
    for (final id in ['b', 'c', 'e']) {
      expect(baris(id), findsNothing);
    }
    expect(find.text('Kemarin'), findsNothing);
    await t.tap(find.widgetWithText(OutlinedButton, 'Blas daun'));
    await t.pumpAndSettle();
    expect(baris('c'), findsOneWidget);
    expect(find.text('Kondisi'), findsOneWidget);
  });

  testWidgets('saringan tanggal', (t) async {
    await pasang(t);
    await saring(t, 'Tanggal', '7 hari terakhir');
    expect(baris('d'), findsOneWidget);
    expect(baris('e'), findsNothing);
  });

  testWidgets('saringan tanpa hasil bisa dihapus sekaligus', (t) async {
    await pasang(t);
    await saring(t, 'Kondisi', 'Hawar Daun');
    await saring(t, 'Tanggal', 'Hari ini');
    expect(find.text('Tidak ada hasil untuk saringan ini'), findsOneWidget);
    await t.tap(find.text('Hapus saringan'));
    await t.pumpAndSettle();
    expect(baris('a'), findsOneWidget);
    expect(baris('e'), findsOneWidget);
  });

  testWidgets('menutup lembar saringan tidak mengubah daftar', (t) async {
    await pasang(t);
    await t.tap(find.text('Kondisi'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(baris('e'), findsOneWidget);
    expect(find.text('Kondisi'), findsOneWidget);
  });

  testWidgets('membuka hasil lama memakai versi panduan saat disimpan', (t) async {
    await pasang(t);
    await t.tap(baris('a'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-detail-riwayat')), findsOneWidget);
    expect(find.text('Dugaan penyakit'), findsOneWidget);
    expect(find.text('15 Des 2026, 08.14'), findsOneWidget);
    expect(panduan.diminta, (KelasDaun.blasDaun, 3));
    expect(find.text('Simpan hasil'), findsNothing);
    await t.tap(find.byTooltip('Kembali'));
    await t.pumpAndSettle();
    expect(baris('a'), findsOneWidget);
  });

  testWidgets('hapus meminta konfirmasi; Batal tidak menghapus', (t) async {
    await pasang(t);
    await hapus(t, 'a', jawab: 'Batal');
    expect(simpanan.isi, hasLength(5));
    expect(find.byKey(const Key('layar-detail-riwayat')), findsOneWidget);
  });

  testWidgets('hapus: kembali ke daftar tanpa baris itu', (t) async {
    await pasang(t);
    await hapus(t, 'c');
    expect(simpanan.isi.keys, isNot(contains('c')));
    expect(baris('c'), findsNothing);
    expect(find.text('Kemarin'), findsNothing);
    expect(baris('a'), findsOneWidget);
    expect(find.text('Hasil dihapus'), findsOneWidget);
  });

  testWidgets('hasil yang dihapus tampil lagi setelah data dipulihkan', (t) async {
    await pasang(t);
    await hapus(t, 'c');
    simpanan.isi['c'] = contohRiwayat()[2];
    ProviderScope.containerOf(t.element(find.byKey(const Key('layar-riwayat'))))
        .invalidate(riwayatProvider);
    await t.pumpAndSettle();
    expect(baris('c'), findsOneWidget);
  });

  testWidgets('menghapus hasil terakhir menampilkan keadaan kosong', (t) async {
    await pasang(t, isi: contohRiwayat().sublist(0, 1));
    await hapus(t, 'a');
    expect(find.text('Belum ada pemeriksaan tersimpan'), findsOneWidget);
  });

  testWidgets('gagal menghapus: baris tetap ada dan ada pesan', (t) async {
    await pasang(t);
    simpanan.gagal = true;
    await hapus(t, 'a');
    expect(baris('a'), findsOneWidget);
    expect(find.text('Gagal menghapus. Coba lagi.'), findsOneWidget);
  });

  testWidgets('riwayat gagal dibaca: pesan dan Coba lagi', (t) async {
    await pasang(t, gagal: true);
    expect(find.text('Riwayat tidak bisa dibuka'), findsOneWidget);
    expect(find.text('Belum ada pemeriksaan tersimpan'), findsNothing);
    simpanan.gagal = false;
    await t.tap(find.text('Coba lagi'));
    await t.pumpAndSettle();
    expect(baris('a'), findsOneWidget);
  });

  group('dengan lahan', () {
    Future<void> pasangLahan(WidgetTester t, {double skala = 1}) async {
      simpanan = PemeriksaanMemori([
        hasil('a', KelasDaun.blasDaun, .92, DateTime(2026, 12, 15, 8, 14), lahan: 'lor'),
        hasil('b', KelasDaun.daunSehat, .97, DateTime(2026, 12, 15, 7, 30), lahan: 'kidul'),
        hasil('c', KelasDaun.bercakCokelat, .88, DateTime(2026, 11, 14, 16, 40)),
        hasil('d', KelasDaun.blasDaun, .8, DateTime(2026, 11, 13, 16), lahan: 'sudah-dihapus'),
      ]);
      await pasangAplikasi(t,
          lokasiAwal: Rute.riwayat,
          pemeriksaan: simpanan,
          lahan: LahanMemori(const [
            Lahan(id: 'lor', nama: 'Sawah Lor'),
            Lahan(id: 'kidul', nama: 'Sawah Kidul'),
          ]),
          skalaTeks: skala,
          ukuran: const Size(360, 900),
          overrides: [jamRiwayat]);
    }

    void hanya(List<String> id) {
      for (final i in ['a', 'b', 'c', 'd']) {
        expect(baris(i), id.contains(i) ? findsOneWidget : findsNothing, reason: i);
      }
    }

    Future<void> cari(WidgetTester t, String isi) async {
      await t.enterText(find.byType(TextField), isi);
      await t.pumpAndSettle();
    }

    testWidgets('nama lahan tampil di baris', (t) async {
      await pasangLahan(t);
      expect(find.text('Sawah Lor · 08.14'), findsOneWidget);
      expect(find.text('Tanpa lahan · 16.40'), findsOneWidget);
      expect(find.text('Tanpa lahan · 16.00'), findsOneWidget);
    });

    testWidgets('saringan lahan dan tanpa lahan', (t) async {
      await pasangLahan(t);
      await saring(t, 'Lahan', 'Sawah Kidul');
      hanya(['b']);
      await t.tap(find.widgetWithText(OutlinedButton, 'Sawah Kidul'));
      await t.pumpAndSettle();
      await saring(t, 'Lahan', 'Tanpa lahan');
      hanya(['c', 'd']);
    });

    testWidgets('cari nama lahan, kondisi atau tanggal; Kembali menutup pencarian', (t) async {
      await pasangLahan(t);
      await t.tap(find.byTooltip('Cari'));
      await t.pumpAndSettle();
      await cari(t, 'KIDUL');
      hanya(['b']);
      await cari(t, 'blas lor');
      hanya(['a']);
      await cari(t, 'nov 2026');
      hanya(['c', 'd']);
      await cari(t, 'jagung');
      expect(find.text('Tidak ada hasil untuk "jagung"'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const Key('layar-riwayat')), findsOneWidget);
      hanya(['a', 'b', 'c', 'd']);
    });

    testWidgets('hasil dikaitkan ke lahan lain dari detail', (t) async {
      await pasangLahan(t);
      await t.tap(baris('c'));
      await t.pumpAndSettle();
      await t.tap(find.text('Kaitkan ke lahan'));
      await t.pumpAndSettle();
      await t.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('Sawah Lor')));
      await t.pumpAndSettle();
      expect(simpanan.isi['c']!.lahanId, 'lor');
      expect(find.text('Sawah Lor · 14 Nov 2026, 16.40'), findsOneWidget);
      expect(find.text('Ganti lahan'), findsOneWidget);
      await t.tap(find.byTooltip('Kembali'));
      await t.pumpAndSettle();
      expect(find.text('Sawah Lor · 16.40'), findsOneWidget);
    });

    testWidgets('gagal mengaitkan: pesan, lahan tidak berubah', (t) async {
      await pasangLahan(t);
      await t.tap(baris('c'));
      await t.pumpAndSettle();
      simpanan.gagal = true;
      await t.tap(find.text('Kaitkan ke lahan'));
      await t.pumpAndSettle();
      await t.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('Sawah Lor')));
      await t.pumpAndSettle();
      expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
      expect(find.text('Kaitkan ke lahan'), findsOneWidget);
    });

    for (final skala in [1.0, 2.0]) {
      testWidgets('pencarian memenuhi pedoman pada teks $skala', (t) async {
        await pasangLahan(t, skala: skala);
        await t.tap(find.byTooltip('Cari'));
        await t.pumpAndSettle();
        await cari(t, 'lor');
        t.view.physicalSize = const Size(360, 3000);
        await t.pumpAndSettle();
        await periksa(t, kontras: skala == 2);
      });
    }
  });

  testWidgets('hasil baru muncul lewat tombol Lihat walau Riwayat sudah pernah dibuka',
      (t) async {
    simpanan = PemeriksaanMemori(contohRiwayat());
    await pasangAplikasi(t, lokasiAwal: Rute.riwayat, pemeriksaan: simpanan, overrides: [
      jamRiwayat,
      alurPeriksaProvider.overrideWith(() => AlurTetap(dikenali(KelasDaun.hawarDaun))),
    ]);
    final router = GoRouter.of(t.element(baris('a')));
    router.push(Rute.periksa);
    await t.pumpAndSettle();
    router.push(Rute.hasil);
    await t.pumpAndSettle();
    await t.tap(find.text('Simpan hasil'));
    await t.pumpAndSettle();
    await t.tap(find.text('Lihat'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('layar-periksa')), findsNothing);
    expect(find.text('31 Des 2026'), findsOneWidget);
    expect(simpanan.isi, hasLength(6));
  });

  testWidgets('pesan Hasil tersimpan hilang sendiri', (t) async {
    simpanan = PemeriksaanMemori();
    await pasangAplikasi(t, lokasiAwal: Rute.hasil, pemeriksaan: simpanan, overrides: [
      alurPeriksaProvider.overrideWith(() => AlurTetap(dikenali(KelasDaun.hawarDaun))),
    ]);
    await t.tap(find.text('Simpan hasil'));
    await t.pumpAndSettle();
    expect(find.text('Lihat'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    expect(find.text('Lihat'), findsNothing);
  });

  for (final skala in [1.0, 2.0]) {
    testWidgets('Riwayat, saringan dan detail memenuhi pedoman pada teks $skala', (t) async {
      await pasang(t, skala: skala, ukuran: const Size(360, 640));
      expect(t.takeException(), isNull);
      // Layar tinggi: target yang terpotong tepi gulir terukur lebih kecil.
      t.view.physicalSize = const Size(360, 3000);
      await t.pumpAndSettle();
      await periksa(t, kontras: skala == 2);
      await saring(t, 'Kondisi', 'Blas daun');
      await periksa(t, kontras: skala == 2);
      await t.tap(find.text('Tanggal'));
      await t.pumpAndSettle();
      await periksa(t, kontras: skala == 2);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.tap(baris('a'));
      await t.pumpAndSettle();
      await periksa(t, kontras: skala == 2);
    });

    testWidgets('Riwayat kosong memenuhi pedoman pada teks $skala', (t) async {
      await pasang(t, isi: [], skala: skala, ukuran: const Size(360, 640));
      await periksa(t, kontras: skala == 2);
    });
  }
}
