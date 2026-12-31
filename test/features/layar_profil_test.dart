import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/profil/profil.dart';

import '../bantu/pasang.dart';

void main() {
  const darto = Profil(nama: 'Darto', sudahSambutan: true);

  Future<ProfilMemori> pasang(WidgetTester t,
      {Profil profil = darto, double skala = 1, Size ukuran = const Size(360, 760)}) async {
    final repo = ProfilMemori(profil);
    await pasangAplikasi(t,
        repo: repo, lokasiAwal: Rute.profil, skalaTeks: skala, ukuran: ukuran);
    return repo;
  }

  double skalaLayar(WidgetTester t) =>
      MediaQuery.textScalerOf(t.element(find.byKey(const Key('layar-profil')))).scale(10) / 10;

  testWidgets('menampilkan nama dan isi pengaturan', (t) async {
    await pasang(t, ukuran: const Size(360, 1400));
    for (final s in [
      'Darto', 'Tersimpan di HP ini saja, tanpa akun', 'Ubah nama', 'Ukuran teks',
      'Contoh: periksa daun padi pagi ini.', 'Perbarui konten', 'Cadangkan data',
      'Pulihkan data', 'Tentang aplikasi',
    ]) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    // Suara belum dibuat, jadi tidak ditawarkan.
    expect(find.text('Coba suara'), findsNothing);
  });

  testWidgets('ubah nama tersimpan dan tampil di Beranda', (t) async {
    final repo = await pasang(t);
    await t.tap(find.text('Ubah nama'));
    await t.pumpAndSettle();
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, 'Darto');
    await t.enterText(find.byType(TextField), '  Sari   Dewi ');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Sari Dewi'), findsOneWidget);
    expect(repo.profil.nama, 'Sari Dewi');
    await t.tap(find.text('Beranda'));
    await t.pumpAndSettle();
    expect(find.text('Sari Dewi'), findsOneWidget);
  });

  testWidgets('nama kosong kembali menjadi Petani, bidangnya lalu kosong', (t) async {
    final repo = await pasang(t);
    await t.tap(find.text('Ubah nama'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), ' ');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(repo.profil.nama, 'Petani');
    await t.tap(find.text('Ubah nama'));
    await t.pumpAndSettle();
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, '');
  });

  testWidgets('Batal tidak mengubah nama', (t) async {
    final repo = await pasang(t);
    await t.tap(find.text('Ubah nama'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Sari');
    await t.tap(find.text('Batal'));
    await t.pumpAndSettle();
    expect(repo.profil.nama, 'Darto');
    expect(find.text('Darto'), findsOneWidget);
  });

  testWidgets('gagal menyimpan nama: lembar tetap terbuka dengan pesan', (t) async {
    final repo = await pasang(t);
    repo.gagal = true;
    await t.tap(find.text('Ubah nama'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Sari');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, 'Sari');
    repo.gagal = false;
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(repo.profil.nama, 'Sari');
  });

  testWidgets('pilih avatar: tersimpan, tampil di Profil dan Beranda', (t) async {
    final s = t.ensureSemantics();
    final repo = await pasang(t);
    await t.tap(find.bySemanticsLabel('Ganti avatar'));
    await t.pumpAndSettle();
    expect(find.text('Pilih avatar'), findsOneWidget);
    for (final a in Avatar.values) {
      expect(t.getSemantics(find.byKey(Key('avatar-${a.name}'))),
          isSemantics(
              label: a.label,
              isButton: true,
              isInMutuallyExclusiveGroup: true,
              isSelected: a == Avatar.caping));
    }
    await t.tap(find.byKey(const Key('avatar-peci')));
    await t.pumpAndSettle();
    expect(find.text('Pilih avatar'), findsNothing);
    expect(repo.profil.avatar, Avatar.peci);
    expect(repo.profil.nama, 'Darto');
    Finder gambar(String kunci) => find.descendant(
        of: find.byKey(Key(kunci)),
        matching: find.byWidgetPredicate((w) => w is AvatarPetani && w.avatar == Avatar.peci));
    expect(gambar('layar-profil'), findsWidgets);
    await t.tap(find.text('Beranda'));
    await t.pumpAndSettle();
    expect(gambar('avatar-beranda'), findsOneWidget);
    s.dispose();
  });

  testWidgets('gagal menyimpan avatar: pesan di dalam lembar', (t) async {
    final repo = await pasang(t);
    repo.gagal = true;
    await t.tap(find.bySemanticsLabel('Ganti avatar'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('avatar-topi')));
    await t.pumpAndSettle();
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    expect(find.text('Pilih avatar'), findsOneWidget);
    expect(repo.profil.avatar, Avatar.caping);
  });

  testWidgets('lembar avatar muat di layar kecil, teks 2x', (t) async {
    await pasang(t, skala: 2, ukuran: const Size(320, 568));
    await t.tap(find.bySemanticsLabel('Ganti avatar'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('tombol lembar tetap terlihat di atas papan ketik, teks 2x', (t) async {
    await pasang(t, skala: 2, ukuran: const Size(360, 640));
    await t.ensureVisible(find.text('Ubah nama'));
    await t.tap(find.text('Ubah nama'));
    await t.pumpAndSettle();
    t.view.viewInsets = const FakeViewPadding(bottom: 280);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await t.ensureVisible(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(t.getRect(find.widgetWithText(FilledButton, 'Simpan')).bottom,
        lessThanOrEqualTo(640 - 280));
  });

  testWidgets('ukuran teks berlaku di seluruh aplikasi, tersimpan, dan terpilih', (t) async {
    final s = t.ensureSemantics();
    final repo = await pasang(t);
    expect(skalaLayar(t), 1);
    await t.tap(find.text('Besar'));
    await t.pumpAndSettle();
    expect(skalaLayar(t), closeTo(1.2, .001));
    expect(repo.profil.ukuranTeks, UkuranTeks.besar);
    expect(t.getSemantics(find.text('Besar')),
        isSemantics(isButton: true, isSelected: true, isInMutuallyExclusiveGroup: true));
    expect(t.getSemantics(find.text('Normal')), isSemantics(isSelected: false));
    await t.tap(find.text('Beranda'));
    await t.pumpAndSettle();
    final beranda = t.element(find.byKey(const Key('layar-beranda')));
    expect(MediaQuery.textScalerOf(beranda).scale(10), closeTo(12, .01));
    s.dispose();
  });

  testWidgets('ukuran teks dikalikan skala HP, paling besar 2,0', (t) async {
    const besar = Profil(ukuranTeks: UkuranTeks.terbesar, sudahSambutan: true);
    await pasang(t, profil: besar, skala: 1.2);
    expect(skalaLayar(t), closeTo(1.68, .001));
    await pasang(t, profil: besar, skala: 1.6);
    expect(skalaLayar(t), 2);
  });

  testWidgets('gagal menyimpan ukuran teks: ada pesan, pilihan tetap', (t) async {
    final repo = await pasang(t);
    repo.gagal = true;
    await t.tap(find.text('Terbesar'));
    await t.pumpAndSettle();
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    expect(skalaLayar(t), 1);
  });

  testWidgets('saat digulir, nama pindah ke bilah atas', (t) async {
    await pasang(t);
    double bilah() =>
        t.widget<AnimatedOpacity>(find.byKey(const Key('bilah-profil'))).opacity;
    expect(bilah(), 0);
    await t.drag(find.byKey(const Key('gulir-profil')), const Offset(0, -900));
    await t.pumpAndSettle();
    expect(bilah(), 1);
    // Baris terakhir tidak tertutup navigasi bawah.
    expect(t.getRect(find.text('Tentang aplikasi')).bottom,
        lessThan(t.getRect(find.byKey(const Key('navigasi-bawah'))).top));
  });

  testWidgets('nama tidak pernah tampil dua kali saat digulir', (t) async {
    await pasang(t);
    final gulir = t
        .widget<SingleChildScrollView>(find.byKey(const Key('gulir-profil')))
        .controller!;
    // Nama di isi masih terlihat tepat di bawah bilah atas.
    gulir.jumpTo(112);
    await t.pumpAndSettle();
    expect(t.widget<AnimatedOpacity>(find.byKey(const Key('bilah-profil'))).opacity, 1);
    expect(find.text('Darto'), findsOneWidget);
    gulir.jumpTo(145);
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('bilah-profil')), matching: find.text('Darto')),
        findsOneWidget);
  });

  for (final judul in ['Perbarui konten', 'Cadangkan data', 'Pulihkan data', 'Tentang aplikasi']) {
    testWidgets('$judul membuka layarnya, Kembali ke Profil', (t) async {
      await pasang(t, ukuran: const Size(360, 1400));
      await t.tap(find.text(judul));
      await t.pumpAndSettle();
      expect(find.widgetWithText(AppBar, judul), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byKey(const Key('layar-profil')), findsOneWidget);
    });
  }

  for (final (ukuran, skala) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(412, 915), 1.4),
  ]) {
    testWidgets('nama panjang muat di $ukuran, teks $skala', (t) async {
      await pasang(t,
          profil: Profil(nama: 'W' * 30, sudahSambutan: true), ukuran: ukuran, skala: skala);
      await t.drag(find.byKey(const Key('gulir-profil')), const Offset(0, -2000));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
}
