import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/deteksi/alur_periksa.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/mutu_foto.dart';
import 'package:padi_scan/features/deteksi/pemeriksaan.dart';
import 'package:padi_scan/features/lahan/lahan.dart';

import '../../bantu/pasang.dart';
import '../aksesibilitas_test.dart' show periksa;
import '../deteksi/layar_periksa_test.dart' show AlurTetap, dikenali;
import '../riwayat_test.dart' show jamRiwayat;

final fotoUji = File('assets/panduan/gambar/sehat.webp');

List<Lahan> contohLahan() => [
      Lahan(
          id: 'lor',
          nama: 'Sawah Lor',
          varietas: 'IR64',
          luasM2: 3000,
          tanggalTanam: DateTime(2026, 11, 1),
          catatan: 'Dekat saluran irigasi utama.'),
      const Lahan(id: 'sungai', nama: 'Petak dekat sungai'),
    ];

Pemeriksaan hasilDi(String? lahan, String id, KelasDaun kelas, DateTime waktu) => Pemeriksaan(
    id: id,
    kelas: kelas,
    versiPanduan: 0,
    foto: File('assets/panduan/gambar/bercak.webp'),
    skor: .92,
    waktu: waktu,
    lahanId: lahan);

/// Dua hasil di Sawah Lor dan satu tanpa lahan, dilihat pada 15 Des 2026.
List<Pemeriksaan> contohHasil() => [
      hasilDi('lor', '1', KelasDaun.blasDaun, DateTime(2026, 12, 15, 8, 14)),
      hasilDi('lor', '2', KelasDaun.daunSehat, DateTime(2026, 12, 1, 7, 30)),
      hasilDi(null, '3', KelasDaun.hawarDaun, DateTime(2026, 12, 14, 9)),
    ];

void main() {
  late LahanMemori lahan;
  late PemeriksaanMemori hasil;
  late SumberFotoPalsu foto;
  late AlurTetap alurTetap;

  Future<void> pasang(WidgetTester t,
      {List<Lahan>? isi,
      List<Pemeriksaan>? riwayat,
      String lokasi = Rute.lahan,
      StatusPeriksa? alur,
      double skala = 1,
      Size ukuran = const Size(360, 760)}) async {
    lahan = LahanMemori(isi ?? contohLahan());
    hasil = PemeriksaanMemori(riwayat ?? contohHasil());
    foto = SumberFotoPalsu();
    await pasangAplikasi(t,
        lokasiAwal: lokasi,
        lahan: lahan,
        pemeriksaan: hasil,
        sumberFoto: foto,
        skalaTeks: skala,
        ukuran: ukuran,
        overrides: [
          jamRiwayat,
          if (alur != null) alurPeriksaProvider.overrideWith(() => alurTetap = AlurTetap(alur)),
        ]);
  }

  Finder kartu(String id) => find.byKey(Key('lahan-$id'));
  Finder dalam(String id, String teks) =>
      find.descendant(of: kartu(id), matching: find.text(teks));
  Finder bidang(String kunci) => find.byKey(Key('isian-$kunci'));
  Future<void> ketuk(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> menu(WidgetTester t, String id, String butir) async {
    await ketuk(t, kartu(id));
    await ketuk(t, find.byTooltip('Menu lahan'));
    await ketuk(t, find.text(butir));
  }

  group('S17 daftar', () {
    testWidgets('kartu berisi varietas, luas, umur dan jumlah pemeriksaan', (t) async {
      await pasang(t);
      for (final s in ['Sawah Lor', 'IR64', '3.000 m²', 'Hari ke-45 · 2 pemeriksaan']) {
        expect(dalam('lor', s), findsOneWidget, reason: s);
      }
      expect(dalam('sungai', 'Belum ada varietas'), findsOneWidget);
      expect(dalam('sungai', 'Tanggal tanam belum diisi'), findsOneWidget);
    });

    testWidgets('kosong: satu tombol menuju form', (t) async {
      await pasang(t, isi: []);
      expect(find.text('Belum ada lahan'), findsOneWidget);
      await ketuk(t, find.text('Tambah lahan'));
      expect(find.byKey(const Key('layar-form-lahan')), findsOneWidget);
    });

    testWidgets('tombol Tambah lahan berada di atas navigasi bawah', (t) async {
      await pasang(t);
      expect(t.getRect(find.byType(FloatingActionButton)).bottom,
          lessThan(t.getRect(find.byKey(const Key('navigasi-bawah'))).top));
    });
  });

  group('S19 form', () {
    testWidgets('hanya nama yang wajib', (t) async {
      await pasang(t, isi: []);
      await ketuk(t, find.text('Tambah lahan'));
      await ketuk(t, find.text('Simpan lahan'));
      expect(find.text('Nama lahan wajib diisi'), findsOneWidget);
      expect(lahan.isi, isEmpty);
      await t.enterText(bidang('nama'), '  Sawah Lor ');
      await t.pumpAndSettle();
      expect(find.text('Nama lahan wajib diisi'), findsNothing);
      await ketuk(t, find.text('Simpan lahan'));
      final l = lahan.isi.values.single;
      expect((l.nama, l.varietas, l.luasM2, l.tanggalTanam, l.catatan, l.foto),
          ('Sawah Lor', null, null, null, null, null));
      expect(find.byKey(const Key('layar-form-lahan')), findsNothing);
      expect(kartu(l.id), findsOneWidget);
    });

    testWidgets('semua isian: luas dalam ha, saran varietas, tanggal, foto, catatan', (t) async {
      await pasang(t, isi: []);
      foto.galeri = fotoUji;
      await ketuk(t, find.text('Tambah lahan'));
      await t.enterText(bidang('nama'), 'Sawah Kidul');
      await ketuk(t, find.text('Tambah foto'));
      await ketuk(t, find.text('Pilih dari galeri'));
      expect(find.text('Ganti foto'), findsOneWidget);
      await t.enterText(bidang('luas'), '1,2');
      await ketuk(t, find.text('ha'));
      await ketuk(t, find.text('Ciherang'));
      await ketuk(t, find.byKey(const Key('isian-tanggal')));
      await ketuk(t, find.text('1'));
      await ketuk(t, find.text('Pilih'));
      expect(find.text('1 Des 2026'), findsOneWidget);
      await t.ensureVisible(bidang('catatan'));
      await t.enterText(bidang('catatan'), 'Dekat jalan');
      await ketuk(t, find.text('Simpan lahan'));
      final l = lahan.isi.values.single;
      expect((l.varietas, l.luasM2, l.tanggalTanam, l.catatan, l.foto?.path),
          ('Ciherang', 12000.0, DateTime(2026, 12, 1), 'Dekat jalan', fotoUji.path));
    });

    testWidgets('memilih tanggal atau foto tidak memunculkan papan ketik lagi', (t) async {
      await pasang(t, isi: []);
      await ketuk(t, find.text('Tambah lahan'));
      await ketuk(t, bidang('luas'));
      expect(t.testTextInput.isVisible, isTrue);
      await ketuk(t, find.byKey(const Key('isian-tanggal')));
      await ketuk(t, find.text('Pilih'));
      expect(t.testTextInput.isVisible, isFalse);

      await ketuk(t, bidang('luas'));
      await ketuk(t, find.text('Tambah foto'));
      await t.tapAt(const Offset(10, 10));
      await t.pumpAndSettle();
      expect(t.testTextInput.isVisible, isFalse);
    });

    testWidgets('luas bukan angka ditolak di bidangnya', (t) async {
      await pasang(t, isi: []);
      await ketuk(t, find.text('Tambah lahan'));
      await t.enterText(bidang('nama'), 'Lor');
      await t.enterText(bidang('luas'), 'luas');
      await ketuk(t, find.text('Simpan lahan'));
      expect(find.text('Isi dengan angka, misalnya 3000'), findsOneWidget);
      expect(lahan.isi, isEmpty);
    });

    testWidgets('gagal menyimpan: isian tetap ada dan bisa dicoba lagi', (t) async {
      await pasang(t, isi: []);
      await ketuk(t, find.text('Tambah lahan'));
      await t.enterText(bidang('nama'), 'Lor');
      lahan.gagal = true;
      await ketuk(t, find.text('Simpan lahan'));
      expect(find.textContaining('Belum tersimpan'), findsOneWidget);
      expect(find.text('Lor'), findsOneWidget);
      lahan.gagal = false;
      await ketuk(t, find.text('Simpan lahan'));
      expect(lahan.isi, hasLength(1));
    });

    testWidgets('menutup form yang sudah diisi bertanya dulu', (t) async {
      await pasang(t, isi: []);
      await ketuk(t, find.text('Tambah lahan'));
      await t.enterText(bidang('nama'), 'Lor');
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Buang isian ini?'), findsOneWidget);
      await ketuk(t, find.text('Batal'));
      expect(find.text('Lor'), findsOneWidget);
      await ketuk(t, find.byTooltip('Tutup'));
      await ketuk(t, find.text('Buang'));
      expect(find.byKey(const Key('layar-form-lahan')), findsNothing);
      expect(lahan.isi, isEmpty);
    });

    testWidgets('form tanpa isian langsung tertutup', (t) async {
      await pasang(t, isi: []);
      await ketuk(t, find.text('Tambah lahan'));
      await ketuk(t, find.byTooltip('Tutup'));
      expect(find.byKey(const Key('layar-form-lahan')), findsNothing);
    });

    testWidgets('tombol simpan tetap terlihat di atas papan ketik', (t) async {
      await pasang(t, isi: []);
      await ketuk(t, find.text('Tambah lahan'));
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      expect(t.getRect(find.widgetWithText(FilledButton, 'Simpan lahan')).bottom,
          lessThanOrEqualTo(460));
    });
  });

  group('S18 detail', () {
    testWidgets('isi lahan dan pemeriksaannya saja', (t) async {
      await pasang(t);
      await ketuk(t, kartu('lor'));
      expect(find.text('Ditanam 1 Nov 2026 · Hari ke-45'), findsOneWidget);
      expect(find.text('Dekat saluran irigasi utama.'), findsOneWidget);
      expect(find.text('15 Des 2026 · 08.14'), findsOneWidget);
      expect(find.text('1 Des 2026 · 07.30', skipOffstage: false), findsOneWidget);
      expect(find.text('Hawar Daun', skipOffstage: false), findsNothing);
      await ketuk(t, find.text('15 Des 2026 · 08.14'));
      expect(find.byKey(const Key('layar-detail-riwayat')), findsOneWidget);
    });

    testWidgets('lahan tanpa pemeriksaan', (t) async {
      await pasang(t);
      await ketuk(t, kartu('sungai'));
      expect(find.text('Belum ada pemeriksaan di lahan ini.'), findsOneWidget);
    });

    testWidgets('Ubah: form terisi, luas tidak berubah, judul ikut berganti', (t) async {
      await pasang(t);
      await menu(t, 'lor', 'Ubah');
      expect(find.text('Ubah lahan'), findsOneWidget);
      expect(find.text('3000'), findsOneWidget);
      await t.enterText(bidang('nama'), 'Sawah Wetan');
      await ketuk(t, find.text('Simpan lahan'));
      expect(find.text('Sawah Wetan'), findsOneWidget);
      final l = lahan.isi['lor']!;
      expect((l.nama, l.luasM2, l.tanggalTanam),
          ('Sawah Wetan', 3000.0, DateTime(2026, 11, 1)));
    });

    testWidgets('Hapus: Batal tidak menghapus; Hapus kembali ke daftar', (t) async {
      await pasang(t);
      await menu(t, 'lor', 'Hapus');
      expect(find.textContaining('Riwayat pemeriksaan tetap disimpan.'), findsOneWidget);
      await ketuk(t, find.text('Batal'));
      expect(lahan.isi, contains('lor'));
      await ketuk(t, find.byTooltip('Menu lahan'));
      await ketuk(t, find.text('Hapus'));
      await ketuk(t, find.widgetWithText(TextButton, 'Hapus'));
      expect(lahan.isi, isNot(contains('lor')));
      expect(kartu('lor'), findsNothing);
      expect(kartu('sungai'), findsOneWidget);
      expect(find.text('Lahan dihapus'), findsOneWidget);
      expect(hasil.isi, hasLength(3));
    });

    testWidgets('gagal menghapus: lahan tetap terbuka dan ada pesan', (t) async {
      await pasang(t);
      lahan.gagal = true;
      await menu(t, 'lor', 'Hapus');
      await ketuk(t, find.widgetWithText(TextButton, 'Hapus'));
      expect(find.text('Gagal menghapus. Coba lagi.'), findsOneWidget);
      expect(find.byTooltip('Menu lahan'), findsOneWidget);
    });
  });

  group('Beranda', () {
    testWidgets('kartu lahan membuka detail', (t) async {
      await pasang(t, lokasi: Rute.beranda);
      await ketuk(t, find.byKey(const Key('kartu-lahan-0')));
      expect(find.text('Ditanam 1 Nov 2026 · Hari ke-45'), findsOneWidget);
    });

    testWidgets('Tambah lahan membuka form dan lahan baru langsung tampil', (t) async {
      await pasang(t, isi: [], lokasi: Rute.beranda);
      await ketuk(t, find.text('Tambah lahan'));
      await t.enterText(bidang('nama'), 'Sawah Lor');
      await ketuk(t, find.text('Simpan lahan'));
      expect(find.byKey(const Key('layar-beranda')), findsOneWidget);
      expect(find.text('Sawah Lor'), findsOneWidget);
    });
  });

  group('memeriksa daun', () {
    Finder pilihan(String s) =>
        find.descendant(of: find.byType(BottomSheet), matching: find.text(s));

    testWidgets('tanpa lahan terdaftar, pratinjau tidak menawarkan lahan', (t) async {
      await pasang(t, isi: [], lokasi: Rute.pratinjau, alur: Siap(fotoUji, MutuFoto.baik));
      expect(find.text('Simpan ke lahan (opsional)'), findsNothing);
    });

    testWidgets('lahan dipilih di pratinjau, bisa dilepas lagi', (t) async {
      await pasang(t, lokasi: Rute.pratinjau, alur: Siap(fotoUji, MutuFoto.baik));
      expect(find.text('Simpan ke lahan (opsional)'), findsOneWidget);
      expect(find.text('Tanpa lahan'), findsOneWidget);
      await ketuk(t, find.text('Pilih'));
      await ketuk(t, pilihan('Sawah Lor'));
      expect(find.text('IR64 · Hari ke-45'), findsOneWidget);
      await ketuk(t, find.text('Ganti'));
      await ketuk(t, pilihan('Tanpa lahan'));
      expect(find.text('IR64 · Hari ke-45'), findsNothing);
    });
  });

  for (final skala in [1.0, 2.0]) {
    testWidgets('hasil menampilkan varietas dan umur saat diperiksa pada teks $skala', (t) async {
      await pasang(t,
          lokasi: Rute.riwayat, skala: skala, ukuran: const Size(360, 2000));
      await ketuk(t, find.textContaining('07.30'));
      Finder kotak(String s) =>
          find.descendant(of: find.byKey(const Key('kotak-hasil')), matching: find.text(s));
      expect(kotak('IR64'), findsOneWidget);
      expect(kotak('Hari 31'), findsOneWidget);
      await periksa(t, kontras: skala == 2);
      expect(t.takeException(), isNull);
    });
  }

  for (final (varietas, skala) in [('Ciherang', 1.15), ('Inpari 32 HDB', 1.0)]) {
    testWidgets('varietas $varietas tidak terpotong pada teks $skala', (t) async {
      await pasang(t,
          isi: [Lahan(id: 'lor', nama: 'Lor', varietas: varietas, tanggalTanam: DateTime(2026, 11))],
          lokasi: Rute.riwayat,
          skala: skala,
          ukuran: const Size(360, 2000));
      await ketuk(t, find.textContaining('07.30'));
      // Dua baris tingginya lebih dari 45.
      expect(t.getSize(find.text(varietas)).height, lessThan(40));
    });
  }

  testWidgets('hasil tanpa lahan hanya menampilkan skor', (t) async {
    await pasang(t, lokasi: Rute.riwayat);
    await ketuk(t, find.textContaining('09.00'));
    expect(find.text('Skor'), findsOneWidget);
    expect(find.text('Varietas'), findsNothing);
    expect(find.text('Umur'), findsNothing);
  });

  testWidgets('hasil tersimpan membawa lahan yang dipilih', (t) async {
    await pasang(t, lokasi: Rute.pratinjau, alur: Siap(fotoUji, MutuFoto.baik));
    await ketuk(t, find.text('Pilih'));
    await ketuk(t, find.text('Sawah Lor').last);
    await t.tap(find.text('Periksa daun ini'));
    alurTetap.ubah(dikenali(KelasDaun.blasDaun, foto: fotoUji));
    await t.pumpAndSettle();
    expect(find.text('Sawah Lor · 31 Des 2026, 08.14'), findsOneWidget);
    await ketuk(t, find.text('Simpan hasil'));
    expect(hasil.isi.values.last.lahanId, 'lor');
  });

  for (final skala in [1.0, 2.0]) {
    testWidgets('daftar, detail dan form memenuhi pedoman pada teks $skala', (t) async {
      await pasang(t, skala: skala, ukuran: const Size(360, 640));
      expect(t.takeException(), isNull);
      t.view.physicalSize = const Size(360, 3000);
      await t.pumpAndSettle();
      await periksa(t, kontras: skala == 2);
      await ketuk(t, kartu('lor'));
      await periksa(t, kontras: skala == 2);
      await ketuk(t, find.byTooltip('Menu lahan'));
      await ketuk(t, find.text('Ubah'));
      await periksa(t, kontras: skala == 2);
      t.view.physicalSize = const Size(360, 640);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });

    testWidgets('pratinjau dengan lahan memenuhi pedoman pada teks $skala', (t) async {
      await pasang(t,
          lokasi: Rute.pratinjau,
          alur: Siap(fotoUji, MutuFoto.baik),
          skala: skala,
          ukuran: const Size(360, 3000));
      await periksa(t, kontras: skala == 2);
      await ketuk(t, find.text('Pilih'));
      await periksa(t, kontras: skala == 2);
    });
  }
}
