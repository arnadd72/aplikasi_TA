import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/admin/layanan_admin.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';

import '../../bantu/gambar.dart';
import '../../bantu/konten.dart';
import 'layar_admin_test.dart' show Uji, ketuk, blas, isian;

/// Pembanding visual dengan bagian admin di mockup (A01–A05). Gambar ditinjau manusia.
void main() {
  Future<void> cocok(WidgetTester t, String nama) async {
    await muatGambar(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../goldens/$nama.png'));
  }

  testWidgets('A01 masuk', (t) async {
    await Uji(masuk: false).pasang(t);
    await t.enterText(isian('email-admin'), 'admin@contoh.id');
    await t.enterText(isian('sandi-admin'), 'salah');
    await ketuk(t, find.widgetWithText(FilledButton, 'Masuk'));
    await cocok(t, 'admin_masuk');
  });

  testWidgets('A02 sampai A05', (t) async {
    final u = Uji();
    u.layanan
      ..catat(terbitan(KelasDaun.bercakCokelat, 1), oleh: 'Admin B')
      ..catat(terbitan(blas, 1, ciri: 'Ciri lama'))
      ..catat(terbitan(blas, 2), oleh: 'Admin B');
    u.layanan.isiDraf[KelasDaun.hawarDaun] = DrafTersimpan(
        isi: {...isiBawaan(KelasDaun.hawarDaun), 'penyebab': ''},
        versiDasar: 0,
        waktu: DateTime(2027, 1, 2));
    await u.pasang(t);
    await cocok(t, 'admin_dasbor');

    await ketuk(t, find.text('Hawar Daun'));
    await cocok(t, 'admin_editor');
    await t.drag(find.byKey(const Key('gulir-editor')), const Offset(0, -420));
    await t.pumpAndSettle();
    await cocok(t, 'admin_editor_gulir');
    await ketuk(t, find.textContaining('1. ').first);
    await cocok(t, 'admin_langkah');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await ketuk(t, find.byTooltip('Tutup'));

    await ketuk(t, find.text('Riwayat versi'));
    await cocok(t, 'admin_riwayat');
    await ketuk(t, find.text('Pulihkan'));
    await cocok(t, 'admin_pratinjau');
    await ketuk(t, find.text('Terbitkan versi 3'));
    await cocok(t, 'admin_terbit');
  });
}
