import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';

import '../bantu/pasang.dart';
import 'beranda_test.dart' show isi;

/// Pedoman aksesibilitas bawaan Flutter: target sentuh 48 dp, label TalkBack
/// dan kontras teks. Kontras hanya diukur pada teks 2×: pada layar tes 1×,
/// tepi huruf kecil kabur sehingga warnanya terbaca lebih pucat dari aslinya.
Future<void> periksa(WidgetTester t, {bool kontras = false}) async {
  final s = t.ensureSemantics();
  await expectLater(t, meetsGuideline(androidTapTargetGuideline));
  await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
  if (kontras) await expectLater(t, meetsGuideline(textContrastGuideline));
  s.dispose();
}

void main() {
  for (final skala in [1.0, 2.0]) {
    testWidgets('Beranda memenuhi pedoman pada teks $skala', (t) async {
      await pasangAplikasi(t, overrides: isi(), skalaTeks: skala);
      await periksa(t, kontras: skala == 2);
    });

    testWidgets('Beranda instalasi baru memenuhi pedoman pada teks $skala', (t) async {
      await pasangAplikasi(t, skalaTeks: skala, offline: true);
      await periksa(t, kontras: skala == 2);
    });

    testWidgets('Sambutan memenuhi pedoman pada teks $skala', (t) async {
      await pasangAplikasi(t, lokasiAwal: Rute.sambutan, skalaTeks: skala);
      await periksa(t, kontras: skala == 2);
    });
  }

  for (final skala in [1.0, 2.0]) {
    testWidgets('Profil, Ubah nama dan Pilih avatar memenuhi pedoman pada teks $skala', (t) async {
      // Layar tinggi: target yang terpotong tepi gulir terukur lebih kecil.
      await pasangAplikasi(t,
          lokasiAwal: Rute.profil, skalaTeks: skala, ukuran: const Size(360, 2400));
      await periksa(t, kontras: skala == 2);
      await t.tap(find.text('Ubah nama'));
      await t.pumpAndSettle();
      await periksa(t, kontras: skala == 2);
      await t.tap(find.text('Batal'));
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Ganti avatar'));
      await t.pumpAndSettle();
      await periksa(t, kontras: skala == 2);
    });
  }

  testWidgets('Lembar Lainnya memenuhi pedoman', (t) async {
    await pasangAplikasi(t, overrides: isi());
    await t.tap(find.byKey(const Key('menu-lainnya')));
    await t.pumpAndSettle();
    await periksa(t);
  });

  testWidgets('judul bagian ditandai sebagai heading, kartu cuaca sebagai tombol', (t) async {
    final s = t.ensureSemantics();
    await pasangAplikasi(t, overrides: isi());
    expect(t.getSemantics(find.text('Menu utama')), isSemantics(isHeader: true));
    expect(t.getSemantics(find.byKey(const Key('kartu-cuaca'))), isSemantics(isButton: true));
    s.dispose();
  });
}
