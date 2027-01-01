import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/admin/data_admin.dart';
import 'package:padi_scan/features/admin/drive.dart';
import 'package:padi_scan/features/admin/layanan_admin.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart' show jamProvider;
import 'package:padi_scan/features/deteksi/gambar_model.dart' show FotoTidakTerbaca;
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/panduan/panduan.dart';
import 'package:padi_scan/features/panduan/sinkron.dart';

import '../../bantu/admin.dart';
import '../../bantu/konten.dart';
import '../../bantu/pasang.dart';
import '../aksesibilitas_test.dart' show periksa;

const blas = KelasDaun.blasDaun;

class Uji {
  Uji({bool masuk = true})
      : folder = Directory.systemTemp.createTempSync('admin'),
        konten = SumberKontenPalsu() {
    addTearDown(() {
      try {
        folder.deleteSync(recursive: true);
      } on FileSystemException {
        // Windows: foto yang dibaca di waktu tiruan masih terbuka sampai proses tes selesai.
      }
    });
    layanan = LayananAdminPalsu(konten,
        akun: masuk ? const SesiAdmin(email: 'admin@contoh.id', nama: 'Admin A') : null);
    drive = PenyimpanPalsu(konten);
  }

  final Directory folder;
  final SumberKontenPalsu konten;
  late final LayananAdminPalsu layanan;
  late final PenyimpanPalsu drive;
  final galeri = SumberFotoPalsu()..galeri = File('test/bantu/exif6.jpg');

  /// Isi foto berikutnya yang dipilih admin.
  Uint8List foto = Uint8List.fromList([1]);
  bool fotoRusak = false;

  Future<void> pasang(WidgetTester t,
          {double skala = 1, Size ukuran = const Size(360, 760), String? dari}) =>
      pasangAplikasi(t,
          lokasiAwal: dari ?? Rute.admin,
          skalaTeks: skala,
          ukuran: ukuran,
          sumberFoto: galeri,
          folderPanduan: folder,
          overrides: [
            jamProvider.overrideWithValue(() => DateTime(2027, 1, 2, 9)),
            layananAdminProvider.overrideWithValue(layanan),
            sumberKontenProvider.overrideWithValue(konten),
            penyimpanGambarProvider.overrideWithValue(drive),
            siapkanGambarProvider.overrideWithValue(
                (_) async => fotoRusak ? throw const FotoTidakTerbaca() : foto),
          ]);
}

Future<void> ketuk(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

/// Membiarkan baca-tulis berkas sungguhan selesai di sela waktu tiruan.
Future<void> tungguBerkas(WidgetTester t, Finder f) async {
  for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump(const Duration(milliseconds: 100));
  }
  expect(f, findsOneWidget);
  await t.pumpAndSettle();
}

final dasbor = find.byKey(const Key('layar-dasbor'));
final editor = find.byKey(const Key('layar-editor'));
Finder isian(String kunci) =>
    find.descendant(of: find.byKey(Key(kunci)), matching: find.byType(TextField));
Finder bagian(String judul) => find.textContaining(judul).first;

void main() {
  group('pintu admin', () {
    testWidgets('tanpa konfigurasi server memberi tahu belum tersedia', (t) async {
      await pasangAplikasi(t, lokasiAwal: Rute.admin);
      expect(find.text('Mode admin belum tersedia'), findsOneWidget);
    });

    testWidgets('sandi salah, lalu benar membuka dasbor', (t) async {
      final u = Uji(masuk: false);
      await u.pasang(t);
      expect(find.byKey(const Key('layar-masuk-admin')), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await t.pumpAndSettle();
      expect(find.text('Isi dengan alamat email'), findsOneWidget);
      expect(find.text('Kata sandi belum diisi'), findsOneWidget);

      await t.enterText(isian('email-admin'), 'admin@contoh.id');
      await t.enterText(isian('sandi-admin'), 'salah');
      await t.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await t.pumpAndSettle();
      expect(find.text('Email atau kata sandi salah'), findsOneWidget);

      await t.enterText(isian('sandi-admin'), 'benar');
      await t.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await t.pumpAndSettle();
      expect(dasbor, findsOneWidget);
    });

    testWidgets('lupa sandi tidak membocorkan email terdaftar', (t) async {
      final u = Uji(masuk: false)..layanan.galat = const SandiSalah();
      await u.pasang(t);
      await t.enterText(isian('email-admin'), 'siapa@contoh.id');
      await ketuk(t, find.text('Lupa kata sandi?'));
      expect(find.textContaining('Jika email ini terdaftar'), findsOneWidget);
    });

    testWidgets('akun tanpa hak ditolak dan bisa berganti akun', (t) async {
      final u = Uji()..layanan.berhak = false;
      await u.pasang(t);
      expect(find.text('Akun ini tidak memiliki akses admin.'), findsOneWidget);
      expect(dasbor, findsNothing);
      await ketuk(t, find.text('Masuk dengan akun lain'));
      expect(find.byKey(const Key('layar-masuk-admin')), findsOneWidget);
    });

    testWidgets('server putus menawarkan coba lagi', (t) async {
      final u = Uji()..layanan.galat = putus;
      await u.pasang(t);
      expect(find.text('Belum bisa memeriksa akses'), findsOneWidget);
      u.layanan.galat = null;
      await ketuk(t, find.text('Coba lagi'));
      expect(dasbor, findsOneWidget);
    });

    Future<void> kembaliKeAplikasi(WidgetTester t) async {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      await t.pumpAndSettle();
    }

    testWidgets('hak dicabut saat aplikasi di latar menutup pengelolaan', (t) async {
      final u = Uji();
      await u.pasang(t);
      u.layanan.berhak = false;
      await kembaliKeAplikasi(t);
      expect(find.text('Akun ini tidak memiliki akses admin.'), findsOneWidget);
      expect(find.byKey(const Key('layar-dasbor'), skipOffstage: false), findsNothing);
    });

    testWidgets('server putus di tengah suntingan tidak menghapus suntingan', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      await ketuk(t, bagian('Deskripsi'));
      await t.enterText(find.byType(TextField).hitTestable().first, 'Bercak belah ketupat');
      u.layanan.galat = putus;
      await kembaliKeAplikasi(t);
      expect(find.textContaining('Suntingan Anda masih ada'), findsOneWidget);
      expect(editor, findsNothing);
      u.layanan.galat = null;
      await ketuk(t, find.text('Coba lagi'));
      expect(editor, findsOneWidget);
      expect(find.text('Bercak belah ketupat'), findsOneWidget);
    });

    testWidgets('keluar kembali ke Beranda dan tombol kembali tidak membuka admin', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.byTooltip('Akun admin'));
      expect(find.text('admin@contoh.id'), findsOneWidget);
      await ketuk(t, find.text('Keluar'));
      expect(u.layanan.akun, isNull);
      expect(find.text('Menu utama'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(dasbor, findsNothing);
    });

    testWidgets('meninggalkan dasbor mengingatkan bahwa akun admin masih masuk', (t) async {
      final u = Uji();
      await u.pasang(t, dari: Rute.tentang);
      Future<void> bukaAdmin() async {
        for (var i = 0; i < 5; i++) {
          await t.tap(find.text('Versi'));
          await t.pump(const Duration(milliseconds: 50));
        }
        await t.pumpAndSettle();
        expect(dasbor, findsOneWidget);
      }

      final peringatan = find.text('Anda masih masuk sebagai admin');
      await bukaAdmin();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(peringatan, findsOneWidget);

      // Menutup peringatan saja tidak meninggalkan dasbor.
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(peringatan, findsNothing);
      expect(dasbor, findsOneWidget);

      await ketuk(t, find.byTooltip('Kembali ke mode petani'));
      await ketuk(t, find.text('Tetap masuk'));
      expect(dasbor, findsNothing);
      expect(find.text('Versi'), findsOneWidget);
      expect(u.layanan.akun, isNotNull);

      await bukaAdmin();
      await ketuk(t, find.byTooltip('Kembali ke mode petani'));
      await ketuk(t, find.text('Keluar'));
      expect(u.layanan.akun, isNull);
      expect(find.text('Menu utama'), findsOneWidget);
    });
  });

  group('dasbor', () {
    testWidgets('menampilkan versi, draf, bawaan dan aktivitas', (t) async {
      final u = Uji();
      u.layanan.catat(terbitan(blas, 3));
      u.layanan.isiDraf[KelasDaun.hawarDaun] = DrafTersimpan(
          isi: isiBawaan(KelasDaun.hawarDaun), versiDasar: 0, waktu: DateTime(2027));
      await u.pasang(t);
      expect(find.textContaining('Terbit v3'), findsOneWidget);
      expect(find.text('Draf belum terbit'), findsOneWidget);
      expect(find.text('Panduan bawaan'), findsNWidgets(2));
      expect(find.textContaining('Admin A'), findsOneWidget);
    });

    testWidgets('nama admin bisa diubah', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.byTooltip('Akun admin'));
      await t.enterText(isian('nama-admin'), 'Bu Sri');
      await ketuk(t, find.text('Simpan nama'));
      expect(u.layanan.akun!.nama, 'Bu Sri');
      expect(dasbor, findsOneWidget);
    });
  });

  group('editor', () {
    testWidgets('draf tersimpan tidak mengubah panduan petani', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      expect(t.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Simpan draf')).enabled,
          isFalse);
      await ketuk(t, bagian('Deskripsi'));
      await t.enterText(find.byType(TextField).hitTestable().first, 'Ciri baru');
      await t.pump();
      await ketuk(t, find.text('Simpan draf'));
      expect(u.layanan.isiDraf[blas]!.isi['ciri'], 'Ciri baru');
      expect(u.konten.isi, isEmpty);
      await ketuk(t, find.byTooltip('Tutup'));
      expect(dasbor, findsOneWidget);
      expect(find.text('Draf belum terbit'), findsOneWidget);
    });

    testWidgets('menutup dengan perubahan bertanya dulu', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      await ketuk(t, bagian('Deskripsi'));
      await t.enterText(find.byType(TextField).hitTestable().first, 'Ciri baru');
      await t.pump();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Buang perubahan?'), findsOneWidget);
      await ketuk(t, find.text('Batal'));
      expect(editor, findsOneWidget);
      await ketuk(t, find.byTooltip('Tutup'));
      await ketuk(t, find.text('Buang'));
      expect(editor, findsNothing);
      expect(u.layanan.isiDraf, isEmpty);
    });

    testWidgets('bagian kosong ditandai dan menahan pratinjau', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      await ketuk(t, bagian('Deskripsi'));
      await t.enterText(find.byType(TextField).hitTestable().first, '');
      await t.pump();
      expect(find.text('Deskripsi · belum diisi'), findsOneWidget);
      await ketuk(t, find.text('Pratinjau'));
      expect(find.byKey(const Key('layar-terbitkan')), findsNothing);
      expect(find.textContaining('1 bagian perlu dilengkapi'), findsOneWidget);
    });

    testWidgets('foto: tambah sampai tiga, kembar ditolak, ganti jenis, geser, hapus',
        (t) async {
      final u = Uji();
      u.konten.isi = [
        terbitan(blas, 1, gambar: [
          (isiBawaan(blas)['gambar'] as List).first as Object,
        ])
      ];
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      expect(find.textContaining('Gambar (1 dari 3)'), findsOneWidget);

      await ketuk(t, find.byKey(const Key('tambah-gambar')));
      await ketuk(t, find.widgetWithText(ListTile, 'Penanganan'));
      expect(find.textContaining('Gambar (2 dari 3)'), findsOneWidget);

      await ketuk(t, find.byKey(const Key('tambah-gambar')));
      expect(find.text('Foto ini sudah ada di panduan.'), findsOneWidget);
      expect(find.textContaining('Gambar (2 dari 3)'), findsOneWidget);

      u.foto = Uint8List.fromList([2]);
      await ketuk(t, find.byKey(const Key('tambah-gambar')));
      await ketuk(t, find.widgetWithText(ListTile, 'Gejala').last);
      expect(find.byKey(const Key('tambah-gambar')), findsNothing);
      expect(find.textContaining('Sudah 3 foto'), findsOneWidget);

      await ketuk(t, find.byKey(const Key('gambar-2')));
      await ketuk(t, find.text('Jadikan foto penanganan'));
      await ketuk(t, find.byKey(const Key('gambar-2')));
      await ketuk(t, find.text('Pindah ke kiri'));
      await ketuk(t, find.byKey(const Key('gambar-0')));
      await ketuk(t, find.text('Hapus gambar'));
      await ketuk(t, find.text('Simpan draf'));
      final g = [
        for (final j in u.layanan.isiDraf[blas]!.isi['gambar'] as List) GambarPanduan.dariJson(j)
      ];
      expect(g.length, 2);
      expect(g.map((g) => g.jenis), everyElement(JenisGambar.penanganan));
      expect(File('${u.folder.path}/${g.first.berkas}').readAsBytesSync(), [2]);
      expect(u.drive.catatan, isEmpty, reason: 'foto draf belum diunggah');
    });

    testWidgets('bilah tombol tetap terlihat di atas papan ketik', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.widgetWithText(FilledButton, 'Pratinjau')).dy,
          lessThanOrEqualTo(460));
    });

    testWidgets('foto rusak ditolak dengan pesan', (t) async {
      final u = Uji();
      u.konten.isi = [
        terbitan(blas, 1, gambar: [(isiBawaan(blas)['gambar'] as List).first as Object])
      ];
      u.fotoRusak = true;
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      await ketuk(t, find.byKey(const Key('tambah-gambar')));
      expect(find.text('Foto ini tidak bisa dipakai. Pilih foto lain.'), findsOneWidget);
      expect(find.textContaining('Gambar (1 dari 3)'), findsOneWidget);
    });

    testWidgets('langkah: ubah, turunkan, tambah tanpa sumber ditandai', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      final awal = (isiBawaan(blas)['penanganan'] as List).cast<Map<String, dynamic>>();
      await ketuk(t, find.text('1. ${awal[0]['judul']}'));
      await t.enterText(isian('judul-langkah'), 'Cabut daun sakit');
      await ketuk(t, find.text('Turunkan'));
      expect(find.text('2. Cabut daun sakit'), findsOneWidget);
      expect(find.text('1. ${awal[1]['judul']}'), findsOneWidget);

      await ketuk(t, find.text('Tambah langkah'));
      await ketuk(t, find.text('Selesai'));
      expect(find.text('Anjuran belum diisi'), findsOneWidget);
      await t.enterText(isian('judul-langkah'), 'Langkah tambahan');
      await ketuk(t, find.text('Selesai'));
      expect(find.text('Langkah penanganan · sumber kurang'), findsOneWidget);
    });

    testWidgets('menghapus sumber yang dipakai bertanya dan menandai anjurannya', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      final langkah = (isiBawaan(blas)['penanganan'] as List).first as Map;
      final s = (isiBawaan(blas)['sumber'] as List)[langkah['sumber'] as int] as Map;
      await ketuk(t, find.text('Sumber').first);
      await ketuk(t, find.text(s['judul'] as String).last);
      await ketuk(t, find.text('Hapus sumber'));
      expect(find.text('Hapus sumber ini?'), findsOneWidget);
      await ketuk(t, find.widgetWithText(TextButton, 'Hapus'));
      expect(find.text('Langkah penanganan · sumber kurang'), findsOneWidget);
    });

    testWidgets('sumber baru diperiksa isinya', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      await ketuk(t, find.text('Sumber').first);
      await ketuk(t, find.text('Tambah sumber'));
      await t.enterText(isian('judul-sumber'), 'Pedoman blas');
      await t.enterText(isian('tahun-sumber'), '20');
      await t.enterText(isian('tautan-sumber'), 'contoh');
      await ketuk(t, find.text('Selesai'));
      expect(find.text('Belum diisi'), findsOneWidget);
      expect(find.text('Isi dengan tahun, misalnya 2024'), findsOneWidget);
      expect(find.text('Isi dengan alamat https://…'), findsOneWidget);
      await t.enterText(isian('lembaga-sumber'), 'Dinas Pertanian');
      await t.enterText(isian('tahun-sumber'), '2024');
      await t.enterText(isian('tautan-sumber'), 'https://contoh.id/blas');
      await ketuk(t, find.text('Selesai'));
      expect(find.text('Pedoman blas'), findsOneWidget);
    });
  });

  group('terbitkan', () {
    Future<void> ubahCiri(WidgetTester t, String ciri) async {
      await ketuk(t, find.text('Blas daun'));
      await ketuk(t, bagian('Deskripsi'));
      await t.enterText(find.byType(TextField).hitTestable().first, ciri);
      await t.pump();
    }

    testWidgets('tanpa perubahan tidak bisa dipublikasikan', (t) async {
      await Uji().pasang(t);
      await ketuk(t, find.text('Blas daun'));
      await ketuk(t, find.text('Pratinjau'));
      expect(find.textContaining('belum ada yang berbeda'), findsOneWidget);
      expect(t.widget<FilledButton>(find.widgetWithText(FilledButton, 'Publikasikan')).enabled,
          isFalse);
    });

    testWidgets('teks terbit sebagai versi 1 dan sampai ke petani', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ubahCiri(t, 'Ciri baru');
      await ketuk(t, find.text('Pratinjau'));
      expect(find.textContaining('Diubah: Deskripsi.', findRichText: true), findsOneWidget);
      await ketuk(t, find.text('Publikasikan'));
      expect(find.textContaining('Versi 1 terbit'), findsOneWidget);
      expect(u.konten.isi.single.isi['ciri'], 'Ciri baru');
      await ketuk(t, find.text('Selesai'));
      expect(dasbor, findsOneWidget);
      expect(find.textContaining('Terbit v1'), findsOneWidget);
      expect(find.text('Draf belum terbit'), findsNothing);
    });

    testWidgets('foto baru diunggah lalu dibuka; berbagi ditolak bisa dicoba lagi',
        (t) async {
      final u = Uji();
      u.konten.isi = [
        terbitan(blas, 1, gambar: [(isiBawaan(blas)['gambar'] as List).first as Object])
      ];
      u.drive.galatBagi = const BerbagiDitolak();
      await u.pasang(t);
      await ketuk(t, find.text('Blas daun'));
      await ketuk(t, find.byKey(const Key('tambah-gambar')));
      await ketuk(t, find.widgetWithText(ListTile, 'Penanganan'));
      await ketuk(t, find.text('Pratinjau'));
      await t.tap(find.text('Publikasikan'));
      await tungguBerkas(t, find.textContaining('Periksa pengaturan berbagi'));
      expect(u.konten.isi.single.versi, 1);

      u.drive.galatBagi = null;
      await t.tap(find.text('Coba lagi'));
      await tungguBerkas(t, find.textContaining('Versi 2 terbit'));
      expect(u.drive.berkas.length, 1, reason: 'tidak diunggah dua kali');
    });

    testWidgets('admin lain terbit lebih dulu: draf aman, tombol terbit mati', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ubahCiri(t, 'Ciri saya');
      u.layanan.catat(terbitan(blas, 1, ciri: 'Ciri admin lain'), oleh: 'Admin B');
      await ketuk(t, find.text('Pratinjau'));
      await ketuk(t, find.text('Publikasikan'));
      expect(find.textContaining('Admin lain sudah menerbitkan versi 1'), findsOneWidget);
      expect(t.widget<FilledButton>(find.byType(FilledButton).last).enabled, isFalse);
      expect(u.konten.isi.single.isi['ciri'], 'Ciri admin lain');
      await ketuk(t, find.text('Kembali mengedit'));
      await ketuk(t, find.byTooltip('Tutup'));
      if (find.text('Buang').evaluate().isNotEmpty) await ketuk(t, find.text('Buang'));
      await ketuk(t, find.text('Blas daun'));
      expect(find.textContaining('Versi 1 sudah terbit setelah draf ini'), findsOneWidget);
      expect(u.layanan.isiDraf[blas]!.isi['ciri'], 'Ciri saya');
    });

    testWidgets('hak dicabut saat menerbitkan menutup admin', (t) async {
      final u = Uji();
      await u.pasang(t);
      await ubahCiri(t, 'Ciri');
      await ketuk(t, find.text('Pratinjau'));
      u.layanan
        ..galat = const HakDicabut()
        ..berhak = false;
      await ketuk(t, find.text('Publikasikan'));
      expect(u.konten.isi, isEmpty);
      expect(find.text('Akun ini tidak memiliki akses admin.'), findsOneWidget);
      expect(find.byKey(const Key('layar-terbitkan'), skipOffstage: false), findsNothing);
    });
  });

  group('riwayat', () {
    Future<Uji> duaVersi(WidgetTester t) async {
      final u = Uji();
      u.layanan
        ..catat(terbitan(blas, 1, ciri: 'Ciri lama'))
        ..catat(terbitan(blas, 2, ciri: 'Ciri kini'), oleh: 'Admin B');
      await u.pasang(t);
      await ketuk(t, find.text('Riwayat versi'));
      return u;
    }

    testWidgets('memulihkan versi lama menjadi versi baru', (t) async {
      final u = await duaVersi(t);
      expect(find.text('Aktif'), findsOneWidget);
      await ketuk(t, find.text('Pulihkan'));
      expect(find.text('Pulihkan versi 1'), findsOneWidget);
      await ketuk(t, find.text('Terbitkan versi 3'));
      expect(u.konten.isi.single.versi, 3);
      expect(u.konten.isi.single.isi['ciri'], 'Ciri lama');
      await ketuk(t, find.text('Selesai'));
      expect(find.textContaining('dari versi 1'), findsOneWidget);
      expect(find.text('Pulihkan'), findsNWidgets(2));
      await ketuk(t, find.text('Aktivitas'));
      expect(find.textContaining('Admin B'), findsOneWidget);
    });

    testWidgets('versi aktif hanya bisa dilihat', (t) async {
      await duaVersi(t);
      await ketuk(t, find.text('Pratinjau'));
      expect(find.text('Ciri kini'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });
  });

  for (final (skala, lebar) in [(1.0, 320.0), (2.0, 360.0)]) {
    testWidgets('semua layar admin memenuhi pedoman pada teks $skala lebar $lebar', (t) async {
      final u = Uji(masuk: false);
      u.layanan
        ..catat(terbitan(blas, 1, ciri: 'Ciri lama'))
        ..catat(terbitan(blas, 2, ciri: 'Ciri kini'));
      await u.pasang(t, skala: skala, ukuran: Size(lebar, 6000));
      Future<void> cek() => periksa(t, kontras: skala == 2);
      await cek();
      await t.enterText(isian('email-admin'), 'admin@contoh.id');
      await t.enterText(isian('sandi-admin'), 'benar');
      await ketuk(t, find.widgetWithText(FilledButton, 'Masuk'));
      await cek();
      await ketuk(t, find.byTooltip('Kembali ke mode petani'));
      await cek();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await ketuk(t, find.byTooltip('Akun admin'));
      await cek();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await ketuk(t, find.text('Riwayat versi'));
      await cek();
      await ketuk(t, find.text('Pulihkan'));
      await cek();
      await ketuk(t, find.text('Batal'));
      await ketuk(t, find.byTooltip('Kembali').last);
      await ketuk(t, find.text('Blas daun'));
      for (final j in ['Deskripsi', 'Pencegahan', 'Pengendalian kimia', 'Sumber']) {
        await ketuk(t, find.text(j).first);
      }
      await cek();
      await ketuk(t, find.textContaining('1. ').first);
      await cek();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await ketuk(t, find.text('Tambah sumber'));
      await cek();
    });
  }

  test('foto panduan dikecilkan, ditegakkan, dan kehilangan data kamera', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final hasil = await siapkanGambar(File('test/bantu/exif6.jpg'));
    final g = img.decodeJpg(hasil)!;
    expect((g.width, g.height), (30, 40));
    expect(g.exif.isEmpty, isTrue);
  });
}
