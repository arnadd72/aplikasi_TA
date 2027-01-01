import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/main.dart' show siapkanAplikasi;

import '../bantu/cadangan.dart';
import '../bantu/cuaca.dart';
import '../bantu/pasang.dart';

void main() {
  testWidgets('basis data gagal dibuka: tampil pesan, tidak macet di splash', (t) async {
    final app = await siapkanAplikasi(bukaData: () async => throw Exception('disk penuh'));
    await t.pumpWidget(app);
    expect(find.textContaining('tidak bisa membuka data'), findsOneWidget);
  });

  testWidgets('basis data terbuka: pemasangan pertama mulai di Sambutan', (t) async {
    final app = await siapkanAplikasi(
        bukaData: () async => (profil: ProfilMemori(), panduan: PanduanMemori(), pemeriksaan: PemeriksaanMemori(), lahan: LahanMemori(), pengaturan: PengaturanMemori(), cuaca: SimpananCuacaMemori(), cadangan: CadanganPalsu(), folderPanduan: Directory.systemTemp));
    await t.pumpWidget(app);
    await t.pumpAndSettle();
    expect(find.text('Daun sehat, panen selamat.'), findsOneWidget);
  });
}
