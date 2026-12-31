import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';

import '../../bantu/pasang.dart';
import '../aksesibilitas_test.dart' show periksa;

Future<void> gulirKe(WidgetTester t, Finder f) => t.scrollUntilVisible(f, 120,
    scrollable: find.byType(Scrollable).first);

String detail(KelasDaun k) => '${Rute.penyakit}/${k.id}';

void main() {
  testWidgets('menu Penyakit membuka empat kondisi', (t) async {
    await pasangAplikasi(t);
    await t.tap(find.byKey(const Key('menu-penyakit')));
    await t.pumpAndSettle();
    for (final nama in ['Bercak cokelat', 'Blas daun', 'Hawar Daun', 'Daun sehat']) {
      expect(find.text(nama), findsOneWidget);
    }
    expect(find.text('Panduan diperbarui 31 Des 2026'), findsOneWidget);
  });

  testWidgets('Hawar Daun: catatan dan langkah tampil, tanpa skor dan simpan', (t) async {
    await pasangAplikasi(t, lokasiAwal: Rute.penyakit);
    await t.tap(find.text('Hawar Daun'));
    await t.pumpAndSettle();
    expect(find.textContaining('Penyebab pastinya perlu diperiksa di sawah'), findsOneWidget);
    await gulirKe(t, find.text('Pastikan penyebabnya'));
    expect(find.textContaining('Skor'), findsNothing);
    expect(find.text('Simpan hasil'), findsNothing);
  });

  testWidgets('bagian Pencegahan dibuka dengan ketukan', (t) async {
    await pasangAplikasi(t, lokasiAwal: detail(KelasDaun.bercakCokelat));
    expect(find.text('Gunakan varietas tahan.'), findsNothing);
    await gulirKe(t, find.text('Pencegahan'));
    await t.ensureVisible(find.text('Pencegahan'));
    await t.pumpAndSettle();
    await t.tap(find.text('Pencegahan'));
    await t.pumpAndSettle();
    expect(find.text('Gunakan varietas tahan.'), findsOneWidget);
  });

  testWidgets('sumber saat offline: identitas terbaca, tautan nonaktif', (t) async {
    await pasangAplikasi(t, lokasiAwal: detail(KelasDaun.hawarDaun), offline: true);
    await gulirKe(t, find.textContaining('PhilRice').first);
    await t.ensureVisible(find.textContaining('PhilRice').first);
    await t.pumpAndSettle();
    await t.tap(find.textContaining('PhilRice').first);
    await t.pumpAndSettle();
    expect(find.text('Rice bacterial blight'), findsOneWidget);
    expect(find.text('PhilRice, tanpa tahun'), findsWidgets);
    expect(find.text('Perlu internet untuk membuka tautan'), findsOneWidget);
    expect(t.widget<OutlinedButton>(find.byKey(const Key('buka-tautan'))).onPressed, isNull);
  });

  testWidgets('tautan yang gagal dibuka memberi pesan', (t) async {
    await pasangAplikasi(t, lokasiAwal: detail(KelasDaun.hawarDaun));
    await gulirKe(t, find.textContaining('PhilRice').first);
    await t.ensureVisible(find.textContaining('PhilRice').first);
    await t.pumpAndSettle();
    await t.tap(find.textContaining('PhilRice').first);
    await t.pumpAndSettle();
    // HP tanpa peramban: Android menjawab tautan tidak terbuka.
    const saluran = MethodChannel('plugins.flutter.io/url_launcher');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(saluran, (_) async => false);
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(saluran, null));
    await t.tap(find.text('Buka tautan'));
    await t.pumpAndSettle();
    expect(find.text('Tautan tidak bisa dibuka'), findsOneWidget);
  });

  testWidgets('Daun sehat memakai Pemeliharaan tanpa penyebab', (t) async {
    await pasangAplikasi(t, lokasiAwal: detail(KelasDaun.daunSehat));
    await gulirKe(t, find.text('Pemeliharaan'));
    expect(find.text('Penanganan'), findsNothing);
    expect(find.text('Kemungkinan penyebab', skipOffstage: false), findsNothing);
    expect(find.text('Pencegahan', skipOffstage: false), findsNothing);
  });

  testWidgets('foto bisa diperbesar lalu ditutup', (t) async {
    await pasangAplikasi(t, lokasiAwal: detail(KelasDaun.blasDaun));
    await t.tap(find.byTooltip('Perbesar foto'));
    await t.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await t.tap(find.byTooltip('Tutup'));
    await t.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
  });

  for (final jalur in [Rute.penyakit, for (final k in KelasDaun.values) detail(k)]) {
    for (final skala in [1.0, 2.0]) {
      testWidgets('$jalur memenuhi pedoman tanpa luapan pada teks $skala', (t) async {
        await pasangAplikasi(t,
            lokasiAwal: jalur, skalaTeks: skala, ukuran: const Size(360, 640));
        await periksa(t, kontras: skala == 2);
        await t.drag(find.byType(Scrollable).first, const Offset(0, -5000));
        await t.pumpAndSettle();
        await periksa(t, kontras: skala == 2);
      });
    }
  }
}
