import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/app/rute.dart';
import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/cadangan/cadangan.dart';

import '../../bantu/cadangan.dart';
import '../../bantu/cuaca.dart';
import '../../bantu/pasang.dart';

void main() {
  late CadanganPalsu cadangan;
  late BerkasHpPalsu hp;
  late PengaturanMemori pengaturan;
  setUp(() {
    cadangan = CadanganPalsu();
    hp = BerkasHpPalsu();
    pengaturan = PengaturanMemori();
  });

  Future<void> buka(WidgetTester t, {double skala = 1}) => pasangAplikasi(t,
      lokasiAwal: Rute.profil,
      ukuran: const Size(360, 1400),
      skalaTeks: skala,
      cadangan: cadangan,
      berkasHp: hp,
      pengaturan: pengaturan);

  Future<void> tekan(WidgetTester t, String s) async {
    await t.ensureVisible(find.text(s));
    await t.tap(find.text(s));
    await t.pumpAndSettle();
  }

  testWidgets('cadangkan: peringatan, simpan, ringkasan, waktu tercatat', (t) async {
    await buka(t);
    expect(find.text('Belum pernah dicadangkan'), findsOneWidget);
    await tekan(t, 'Cadangkan data');
    expect(find.textContaining('ZIP ini tidak dienkripsi.'), findsOneWidget);
    await tekan(t, 'Batal');
    expect(cadangan.dibuat, 0);
    await tekan(t, 'Cadangkan data');
    await tekan(t, 'Lanjutkan');
    expect(hp.nama, 'SIPADI_Backup_2026-12-14.zip');
    expect(find.textContaining('14 Des 2026, 09.05\n14 pemeriksaan · 3,2 MB'), findsOneWidget);
    await tekan(t, 'Selesai');
    expect(find.text('Terakhir 14 Des 2026, 09.05'), findsOneWidget);
  });

  testWidgets('cadangkan batal atau gagal: waktu terakhir tetap', (t) async {
    await buka(t);
    hp.dipilih = false;
    await tekan(t, 'Cadangkan data');
    await tekan(t, 'Lanjutkan');
    expect(find.text('Cadangan tersimpan'), findsNothing);
    cadangan.galat = const FileSystemException('', '', OSError('', 28));
    await tekan(t, 'Cadangkan data');
    await tekan(t, 'Lanjutkan');
    expect(find.textContaining('Penyimpanan HP penuh'), findsOneWidget);
    expect(pengaturan.isi[Kunci.cadanganTerakhir], isNull);
    expect(find.text('Belum pernah dicadangkan'), findsOneWidget);
  });

  testWidgets('pulihkan: ringkasan dulu, baru diganti setelah disetujui', (t) async {
    await buka(t);
    await tekan(t, 'Pulihkan data');
    await tekan(t, 'Pilih berkas cadangan');
    expect(find.text('Cadangan valid'), findsOneWidget);
    expect(find.text('2 lahan · 12 pemeriksaan · 12 foto'), findsOneWidget);
    expect(find.text('2 lahan · 14 pemeriksaan'), findsOneWidget);
    await tekan(t, 'Pulihkan data ini');
    await tekan(t, 'Batal');
    expect(cadangan.dipulihkan, isNull);
    await tekan(t, 'Pulihkan data ini');
    await tekan(t, 'Ganti dan Pulihkan');
    expect(cadangan.dipulihkan, isNotNull);
    expect(find.text('Data sudah dipulihkan.'), findsOneWidget);
    expect(find.byKey(const Key('layar-profil')), findsOneWidget);
  });

  testWidgets('pulihkan: batal memilih, ditolak, dan gagal memberi pesan', (t) async {
    await buka(t);
    hp.dipilih = false;
    await tekan(t, 'Pulihkan data');
    await tekan(t, 'Pilih berkas cadangan');
    expect(find.text('Cadangan valid'), findsNothing);
    hp.dipilih = true;
    cadangan.galat = const CadanganDitolak('Berkas ini bukan cadangan SIPADI.');
    await tekan(t, 'Pilih berkas cadangan');
    expect(find.text('Berkas ini bukan cadangan SIPADI.'), findsOneWidget);
    cadangan.galat = null;
    await tekan(t, 'Pilih berkas cadangan');
    cadangan.galat = StateError('rusak');
    await tekan(t, 'Pulihkan data ini');
    await tekan(t, 'Ganti dan Pulihkan');
    expect(find.textContaining('Data di HP ini tidak berubah'), findsOneWidget);
    expect(find.text('Pilih berkas cadangan'), findsOneWidget);
  });

  testWidgets('teks 2x tetap muat', (t) async {
    await buka(t, skala: 2);
    await tekan(t, 'Pulihkan data');
    await tekan(t, 'Pilih berkas cadangan');
    await tekan(t, 'Pulihkan data ini');
    expect(t.takeException(), isNull);
  });
}
