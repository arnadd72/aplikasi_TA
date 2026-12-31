import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart';
import 'package:padi_scan/features/deteksi/alur_periksa.dart';
import 'package:padi_scan/features/deteksi/kamera.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/mutu_foto.dart';
import 'package:padi_scan/features/pembuka/layar_pembuka.dart';
import 'package:padi_scan/features/lahan/kartu_lahan.dart';
import 'package:padi_scan/features/lahan/lahan.dart';
import 'package:padi_scan/features/profil/profil.dart';

import '../bantu/pasang.dart';
import 'beranda_test.dart' show isi;
import 'deteksi/layar_periksa_test.dart' show AlurTetap, dikenali;
import 'lahan/layar_lahan_test.dart' show contohHasil;
import 'riwayat_test.dart' show contohRiwayat, jamRiwayat;

/// Pembanding visual dengan bagian "Beranda dan mulai" di mockup. Gambar ditinjau manusia;
/// perbarui dengan `flutter test --update-goldens` setelah perubahan tampilan.
void main() {
  Future<void> muatGambar(WidgetTester t) async {
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        final w = e.widget as Image;
        await precacheImage(w.image, e);
      }
    });
    await t.pumpAndSettle();
  }

  // Dimuat sebelum layar dipasang: berkas yang mulai dibaca di waktu tiruan tidak pernah selesai.
  Future<void> muatFoto(WidgetTester t, File foto, {int? lebar}) => t.runAsync(() {
        final selesai = Completer<void>();
        ResizeImage.resizeIfNeeded(lebar, null, FileImage(foto))
            .resolve(ImageConfiguration.empty)
            .addListener(ImageStreamListener((_, _) => selesai.complete(),
                onError: (e, _) => selesai.completeError(e)));
        return selesai.future;
      });

  testWidgets('beranda', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/beranda.png'));
  });

  testWidgets('sambutan', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.sambutan);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sambutan.png'));
  });

  testWidgets('beranda offline', (t) async {
    await pasangAplikasi(t,
        overrides: isi(cuaca: const CuacaTanpaLokasi(), lahan: const []), offline: true);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/beranda_offline.png'));
  });

  testWidgets('profil, digulir, dan ubah nama', (t) async {
    await pasangAplikasi(t,
        lokasiAwal: Rute.profil,
        repo: ProfilMemori(const Profil(nama: 'Darto', sudahSambutan: true)));
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/profil.png'));
    await t.tap(find.text('Ubah nama'));
    await t.pumpAndSettle();
    t.view.viewInsets = const FakeViewPadding(bottom: 236);
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/profil_ubah_nama.png'));
    t.view.viewInsets = FakeViewPadding.zero;
    await t.tap(find.text('Batal'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Ganti avatar'));
    await t.pumpAndSettle();
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/profil_avatar.png'));
    await t.tap(find.byKey(const Key('avatar-caping')));
    await t.pumpAndSettle();
    await t.drag(find.byKey(const Key('gulir-profil')), const Offset(0, -900));
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/profil_gulir.png'));
  });

  testWidgets('lembar lainnya', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await muatGambar(t);
    await t.tap(find.text('Lainnya'));
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lembar_lainnya.png'));
  });

  // Foto uji diganti gambar panduan, supaya golden tidak memuat foto dari luar aset.
  final fotoContoh = File('assets/panduan/gambar/bercak.webp');
  final keadaan = <String, (String, StatusPeriksa)>{
    'pratinjau': (Rute.pratinjau, Siap(fotoContoh, MutuFoto.baik)),
    'pratinjau_gelap': (Rute.pratinjau, Siap(fotoContoh, MutuFoto.gelap)),
    'memeriksa': (Rute.hasil, Memeriksa(fotoContoh)),
    'hasil': (Rute.hasil, dikenali(KelasDaun.bercakCokelat, foto: fotoContoh)),
    'hasil_gagal_simpan': (
      Rute.hasil,
      dikenali(KelasDaun.hawarDaun, foto: fotoContoh).denganSimpan(StatusSimpan.gagal)
    ),
    'hasil_sehat': (
      Rute.hasil,
      dikenali(KelasDaun.daunSehat, foto: fotoContoh).denganSimpan(StatusSimpan.tersimpan)
    ),
    'belum_dikenali': (Rute.hasil, BelumDikenali(fotoContoh)),
    'gagal': (Rute.hasil, Gagal(fotoContoh)),
  };
  for (final MapEntry(key: nama, value: (jalur, status)) in keadaan.entries) {
    testWidgets('periksa $nama', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await muatFoto(t, fotoContoh);
      await pasangAplikasi(t,
          lokasiAwal: jalur,
          overrides: [alurPeriksaProvider.overrideWith(() => AlurTetap(status))]);
      await muatGambar(t);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/periksa_$nama.png'));
    });
  }

  testWidgets('kamera dan lembar panduan foto', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.periksa);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/kamera.png'));
    await t.tap(find.text('Panduan'));
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/panduan_foto.png'));
  });

  testWidgets('riwayat, saringan, dan detail', (t) async {
    final contoh = contohRiwayat();
    await muatFoto(t, contoh.first.foto);
    await muatFoto(t, contoh.first.foto, lebar: 256);
    await pasangAplikasi(t,
        lokasiAwal: Rute.riwayat,
        pemeriksaan: PemeriksaanMemori(contoh),
        overrides: [jamRiwayat]);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/riwayat.png'));
    await t.tap(find.text('Kondisi'));
    await t.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/riwayat_pilih_kondisi.png'));
    await t.tap(find.text('Blas daun').last);
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/riwayat_disaring.png'));
    await t.tap(find.byKey(const Key('riwayat-a')));
    await t.pumpAndSettle();
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/riwayat_detail.png'));
  });

  testWidgets('riwayat kosong', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.riwayat);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/riwayat_kosong.png'));
  });

  /// Tiga lahan seperti mockup S17; yang terakhir tanpa foto dan data.
  Future<List<Lahan>> lahanMockup(WidgetTester t) async {
    final foto = [
      for (final n in ['lor', 'kidul']) File('docs/mockup/aset/foto/lahan-sawah-$n.webp')
    ];
    for (final f in foto) {
      await muatFoto(t, f, lebar: lebarFotoKecil);
    }
    await muatFoto(t, foto[0], lebar: 1080);
    await muatFoto(t, contohHasil().first.foto, lebar: 256);
    await muatFoto(t, contohHasil().first.foto);
    return [
      Lahan(
          id: 'lor',
          nama: 'Sawah Lor',
          varietas: 'IR64',
          luasM2: 3000,
          tanggalTanam: DateTime(2026, 11, 1),
          catatan: 'Dekat saluran irigasi utama.',
          foto: foto[0]),
      Lahan(
          id: 'kidul',
          nama: 'Sawah Kidul',
          varietas: 'Ciherang',
          luasM2: 12000,
          tanggalTanam: DateTime(2026, 12, 4),
          foto: foto[1]),
      const Lahan(id: 'sungai', nama: 'Petak dekat sungai'),
    ];
  }

  testWidgets('lahan: daftar, detail, ubah dan kalender', (t) async {
    await pasangAplikasi(t,
        lokasiAwal: Rute.lahan,
        lahan: LahanMemori(await lahanMockup(t)),
        pemeriksaan: PemeriksaanMemori(contohHasil()),
        overrides: [jamRiwayat]);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lahan.png'));
    await t.tap(find.byKey(const Key('lahan-lor')));
    await t.pumpAndSettle();
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lahan_detail.png'));
    await t.tap(find.byTooltip('Menu lahan'));
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lahan_menu.png'));
    await t.tap(find.text('Ubah'));
    await t.pumpAndSettle();
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lahan_ubah.png'));
    await t.ensureVisible(find.byKey(const Key('isian-tanggal')));
    await t.tap(find.byKey(const Key('isian-tanggal')));
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lahan_kalender.png'));
  });

  testWidgets('lahan kosong dan form dengan galat', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.lahan);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lahan_kosong.png'));
    await t.tap(find.text('Tambah lahan'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('isian-luas')), 'luas');
    await t.tap(find.text('Simpan lahan'));
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/lahan_form.png'));
  });

  testWidgets('pratinjau dan riwayat dengan lahan', (t) async {
    final foto = File('assets/panduan/gambar/bercak.webp');
    await pasangAplikasi(t,
        lokasiAwal: Rute.riwayat,
        lahan: LahanMemori(await lahanMockup(t)),
        pemeriksaan: PemeriksaanMemori(contohHasil()),
        overrides: [
          jamRiwayat,
          alurPeriksaProvider.overrideWith(() => AlurTetap(Siap(foto, MutuFoto.baik))),
        ]);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/riwayat_lahan.png'));
    await t.tap(find.byTooltip('Cari'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'lor');
    await t.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/riwayat_cari.png'));
    await t.tap(find.byKey(const Key('riwayat-1')));
    await t.pumpAndSettle();
    await muatGambar(t);
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/riwayat_detail_lahan.png'));
    ProviderScope.containerOf(t.element(find.byType(MaterialApp)))
        .read(pilihanLahanProvider.notifier)
        .pilih('lor');
    await t.tap(find.byTooltip('Kembali'));
    await t.pumpAndSettle();
    unawaited(GoRouter.of(t.element(find.byKey(const Key('layar-riwayat'))))
        .push(Rute.pratinjau));
    await t.pumpAndSettle();
    await muatGambar(t);
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/periksa_pratinjau_lahan.png'));
  });

  testWidgets('kamera ditolak', (t) async {
    await pasangAplikasi(t,
        lokasiAwal: Rute.periksa,
        kamera: KameraPalsu()..galatBuka = const KameraDitolak());
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/kamera_ditolak.png'));
  });

  testWidgets('info penyakit', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.penyakit);
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/info_penyakit.png'));
  });

  testWidgets('detail penyakit', (t) async {
    await pasangAplikasi(t, lokasiAwal: '${Rute.penyakit}/hawar_daun_bakteri');
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/detail_penyakit.png'));
    await t.drag(find.byType(CustomScrollView), const Offset(0, -420));
    await t.pumpAndSettle();
    await t.tap(find.text('Pencegahan'));
    await t.pumpAndSettle();
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/detail_penyakit_gulir.png'));
  });

  for (final ms in [900, 1700, 2600]) {
    testWidgets('pembuka $ms ms', (t) async {
      t.view.physicalSize = const Size(360, 760);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(LayarPembuka(aplikasi: Completer<Widget>().future));
      await t.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await t.pump();
      await t.pump(Duration(milliseconds: ms));
      await expectLater(find.byType(LayarPembuka), matchesGoldenFile('goldens/pembuka_$ms.png'));
    });
  }
}
