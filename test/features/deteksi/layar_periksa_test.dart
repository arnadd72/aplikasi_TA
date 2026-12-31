import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/deteksi/alur_periksa.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/deteksi/mutu_foto.dart';

import '../../bantu/pasang.dart';
import '../aksesibilitas_test.dart' show periksa;

final fotoUji = File('test/bantu/exif6.jpg');

Dikenali dikenali(KelasDaun k, {double skor = .9234, File? foto}) => Dikenali(foto ?? fotoUji,
    kelas: k,
    skor: skor,
    panduan: PanduanMemori().semua[k.index],
    waktu: DateTime(2026, 12, 31, 8, 14));

/// Alur yang mulai dari keadaan tertentu tanpa membaca foto atau model.
class AlurTetap extends AlurPeriksa {
  AlurTetap(this.awal);

  final StatusPeriksa awal;
  int diperiksa = 0;

  @override
  StatusPeriksa build() => awal;

  @override
  Future<void> periksa() async {
    diperiksa++;
    state = Memeriksa(fotoUji);
  }

  void ubah(StatusPeriksa s) => state = s;
}

void main() {
  testWidgets('label tombol utama pratinjau satu baris', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.pratinjau, overrides: [
      alurPeriksaProvider.overrideWith(() => AlurTetap(Siap(fotoUji, MutuFoto.baik))),
    ]);
    expect(t.getSize(find.text('Periksa daun ini')).height, lessThan(30));
  });

  late AlurTetap alur;
  late PemeriksaanMemori simpanan;

  /// Beranda → Periksa → [jalur], seperti tumpukan di HP.
  Future<void> pasang(WidgetTester t, StatusPeriksa awal,
      {String jalur = Rute.hasil, double skala = 1, Size ukuran = const Size(360, 760)}) async {
    simpanan = PemeriksaanMemori();
    await pasangAplikasi(t, skalaTeks: skala, ukuran: ukuran, pemeriksaan: simpanan, overrides: [
      alurPeriksaProvider.overrideWith(() => alur = AlurTetap(awal)),
    ]);
    final router = GoRouter.of(t.element(find.byKey(const Key('menu-penyakit'))));
    router.push(Rute.periksa);
    await t.pumpAndSettle();
    if (jalur == Rute.hasil) {
      router.push(Rute.pratinjau);
      await t.pumpAndSettle();
    }
    router.push(jalur);
    // Skeleton berkilau terus, jadi tidak pernah tenang.
    await t.pump();
    await t.pump(const Duration(seconds: 1));
  }

  Finder tombol(String teks) =>
      find.ancestor(of: find.text(teks), matching: find.bySubtype<ButtonStyleButton>());
  bool aktif(WidgetTester t, String teks) => t.widget<ButtonStyleButton>(tombol(teks)).enabled;
  void diKamera() {
    expect(find.text('Periksa foto daun'), findsNothing);
    expect(find.byKey(const Key('layar-hasil')), findsNothing);
    expect(find.byKey(const Key('layar-periksa')), findsOneWidget);
  }

  group('S04 pratinjau', () {
    testWidgets('foto siap: konfirmasi lalu model berjalan', (t) async {
      await pasang(t, Siap(fotoUji, MutuFoto.baik), jalur: Rute.pratinjau);
      expect(find.text('Pastikan satu daun padi terlihat jelas dan memenuhi bingkai.'),
          findsOneWidget);
      expect(find.text('Cahaya cukup · Foto tidak buram'), findsOneWidget);
      expect(alur.diperiksa, 0);
      await t.tap(tombol('Periksa daun ini'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(alur.diperiksa, 1);
      expect(find.byKey(const Key('layar-hasil')), findsOneWidget);
    });

    testWidgets('foto gelap: peringatan tanpa memblokir', (t) async {
      await pasang(t, Siap(fotoUji, MutuFoto.gelap), jalur: Rute.pratinjau);
      expect(find.textContaining('agak gelap'), findsOneWidget);
      expect(aktif(t, 'Periksa daun ini'), isTrue);
    });

    testWidgets('foto masih dibaca: tombol periksa belum aktif', (t) async {
      await pasang(t, Membaca(fotoUji), jalur: Rute.pratinjau);
      expect(aktif(t, 'Periksa daun ini'), isFalse);
    });

    testWidgets('foto rusak: pesan dan tanpa tombol periksa', (t) async {
      await pasang(t, const FotoRusak(), jalur: Rute.pratinjau);
      expect(find.text('Foto tidak terbaca atau kosong. Ambil foto lain.'), findsOneWidget);
      expect(find.text('Periksa daun ini'), findsNothing);
      await t.tap(tombol('Foto ulang'));
      await t.pumpAndSettle();
      diKamera();
      expect(alur.state, isA<Kosong>());
    });
  });

  group('S05 dan S06 hasil', () {
    testWidgets('memeriksa berganti menjadi dugaan penyakit', (t) async {
      await pasang(t, Memeriksa(fotoUji));
      expect(aktif(t, 'Memeriksa daun…'), isFalse);
      alur.ubah(dikenali(KelasDaun.bercakCokelat));
      await t.pumpAndSettle();
      expect(find.text('Dugaan penyakit'), findsOneWidget);
      expect(find.text('Bercak cokelat'), findsOneWidget);
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('31 Des 2026, 08.14'), findsOneWidget);
      expect(find.textContaining('bukan diagnosis pasti'), findsOneWidget);
      await t.scrollUntilVisible(find.text('Sesuaikan pemupukan'), 100,
          scrollable: find.byType(Scrollable).last);
      expect(simpanan.isi, isEmpty);
    });

    testWidgets('simpan lalu Periksa lagi kembali ke kamera', (t) async {
      await pasang(t, dikenali(KelasDaun.blasDaun));
      await t.tap(tombol('Simpan hasil'));
      await t.pumpAndSettle();
      expect(simpanan.isi, hasLength(1));
      expect(find.text('Hasil tersimpan'), findsOneWidget);
      expect(find.text('Simpan hasil'), findsNothing);
      await t.tap(tombol('Periksa lagi'));
      await t.pumpAndSettle();
      diKamera();
    });

    testWidgets('Selesai kembali ke Beranda', (t) async {
      await pasang(t, dikenali(KelasDaun.blasDaun));
      await t.tap(tombol('Simpan hasil'));
      await t.pumpAndSettle();
      await t.tap(tombol('Selesai'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('layar-periksa')), findsNothing);
      expect(find.text('Menu utama'), findsOneWidget);
      expect(alur.state, isA<Kosong>());
    });

    testWidgets('gagal menyimpan: hasil tetap tampil dan bisa dicoba lagi', (t) async {
      await pasang(t, dikenali(KelasDaun.blasDaun));
      simpanan.gagal = true;
      await t.tap(tombol('Simpan hasil'));
      await t.pumpAndSettle();
      expect(find.textContaining('Belum tersimpan'), findsOneWidget);
      expect(find.text('Blas daun'), findsOneWidget);
      simpanan.gagal = false;
      await t.tap(tombol('Coba lagi'));
      await t.pumpAndSettle();
      expect(simpanan.isi, hasLength(1));
      expect(find.textContaining('Belum tersimpan'), findsNothing);
    });

    testWidgets('Kembali dengan hasil belum disimpan bertanya dulu', (t) async {
      await pasang(t, dikenali(KelasDaun.blasDaun));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Buang hasil ini?'), findsOneWidget);
      await t.tap(tombol('Batal'));
      await t.pumpAndSettle();
      expect(find.text('Blas daun'), findsOneWidget);
      await t.tap(find.byTooltip('Kembali'));
      await t.pumpAndSettle();
      await t.tap(tombol('Buang'));
      await t.pumpAndSettle();
      diKamera();
      expect(simpanan.isi, isEmpty);
    });

    testWidgets('Kembali saat memeriksa membatalkan tanpa bertanya', (t) async {
      await pasang(t, Memeriksa(fotoUji));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Buang hasil ini?'), findsNothing);
      diKamera();
      expect(alur.state, isA<Kosong>());
    });

    testWidgets('daun sehat: tidak tampak gejala dan Pemeliharaan', (t) async {
      await pasang(t, dikenali(KelasDaun.daunSehat));
      expect(find.text('Tidak tampak gejala'), findsOneWidget);
      expect(find.text('Dugaan penyakit'), findsNothing);
      expect(find.text('Pemeliharaan', skipOffstage: false), findsOneWidget);
    });
  });

  testWidgets('S07: tanpa skor, penanganan dan simpan', (t) async {
    await pasang(t, BelumDikenali(fotoUji));
    expect(find.text('Gambar belum dapat dikenali'), findsOneWidget);
    expect(find.textContaining('%', skipOffstage: false), findsNothing);
    expect(find.text('Penanganan', skipOffstage: false), findsNothing);
    expect(find.text('Simpan hasil'), findsNothing);
    expect(find.textContaining('bukan daun padi', skipOffstage: false), findsNothing);
    await t.tap(tombol('Foto ulang'));
    await t.pumpAndSettle();
    diKamera();
  });

  testWidgets('S08: gagal dijalankan, Coba lagi memanggil model lagi', (t) async {
    await pasang(t, Gagal(fotoUji));
    expect(find.text('Pemeriksaan gagal dijalankan'), findsOneWidget);
    expect(find.text('Simpan hasil'), findsNothing);
    await t.tap(tombol('Coba lagi'));
    await t.pump();
    expect(alur.diperiksa, 1);
  });

  for (final skala in [1.0, 2.0]) {
    final keadaan = <String, (String, StatusPeriksa)>{
      'S04 siap': (Rute.pratinjau, Siap(fotoUji, MutuFoto.buram)),
      'S04 rusak': (Rute.pratinjau, const FotoRusak()),
      'S04 memeriksa': (Rute.hasil, Memeriksa(fotoUji)),
      'S05': (Rute.hasil, dikenali(KelasDaun.hawarDaun)),
      'S05 gagal simpan':
          (Rute.hasil, dikenali(KelasDaun.hawarDaun).denganSimpan(StatusSimpan.gagal)),
      'S05 tersimpan':
          (Rute.hasil, dikenali(KelasDaun.hawarDaun).denganSimpan(StatusSimpan.tersimpan)),
      'S07': (Rute.hasil, BelumDikenali(fotoUji)),
      'S08': (Rute.hasil, Gagal(fotoUji)),
    };
    for (final MapEntry(key: nama, value: (jalur, status)) in keadaan.entries) {
      testWidgets('$nama memenuhi pedoman tanpa luapan pada teks $skala', (t) async {
        await pasang(t, status, jalur: jalur, skala: skala, ukuran: const Size(360, 640));
        await periksa(t, kontras: skala == 2);
        // Layar tinggi: isi di bawah lipatan ikut diukur utuh, tanpa terpotong gulir.
        t.view.physicalSize = const Size(360, 3000);
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        await periksa(t, kontras: skala == 2);
      });
    }
  }
}
