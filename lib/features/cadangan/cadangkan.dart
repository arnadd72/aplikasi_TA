import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/format.dart';
import '../../core/pengaturan/pengaturan.dart';
import '../../core/tema/ikon.dart';
import '../../core/widget/tanya.dart';
import '../../core/widget/tunggu.dart';
import 'berkas_hp.dart';
import 'cadangan.dart';

/// Waktu cadangan terakhir yang berhasil, atau null.
final cadanganTerakhirProvider = FutureProvider<DateTime?>((ref) async {
  final ms = int.tryParse(
      await ref.watch(pengaturanRepositoryProvider).baca(Kunci.cadanganTerakhir) ?? '');
  return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
});

/// 28: penyimpanan Android penuh.
String pesanGagalBerkas(Object e, String biasa) =>
    e is FileSystemException && e.osError?.errorCode == 28
        ? 'Penyimpanan HP penuh. Kosongkan sebagian, lalu coba lagi.'
        : biasa;

/// S21: peringatan privasi, membuat ZIP, memilih lokasi, lalu ringkasannya.
Future<void> cadangkanData(BuildContext context, WidgetRef ref) async {
  final pesan = ScaffoldMessenger.of(context);
  final setuju = await tanya(
    context,
    ikon: Ikon.lockOpen,
    judul: 'Cadangan tidak dienkripsi',
    isi: 'ZIP ini tidak dienkripsi. Siapa pun yang memiliki berkas ini dapat membaca '
        'foto, catatan dan lokasi lahan yang tersimpan. Simpan di tempat pribadi.',
    aksi: 'Lanjutkan',
  );
  if (!setuju || !context.mounted) return;
  File? zip;
  try {
    final hasil = await denganTunggu(
        context, 'Membuat cadangan…', () => ref.read(cadanganProvider).buat());
    zip = hasil.zip;
    final ukuran = await zip.length();
    final tersimpan = await ref.read(berkasHpProvider).simpan(zip,
        nama: 'SIPADI_Backup_${hasil.dibuat.toIso8601String().substring(0, 10)}.zip',
        mime: 'application/zip');
    if (!tersimpan) return;
    await ref
        .read(pengaturanRepositoryProvider)
        .tulis(Kunci.cadanganTerakhir, '${hasil.dibuat.millisecondsSinceEpoch}');
    ref.invalidate(cadanganTerakhirProvider);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cadangan tersimpan'),
        content: Text('${formatTanggal(hasil.dibuat)}, ${formatJam(hasil.dibuat)}\n'
            '${hasil.pemeriksaan} pemeriksaan · ${formatUkuran(ukuran)}\n\n'
            'Simpan juga salinannya di luar HP ini, di tempat pribadi. Bila HP hilang, '
            'datanya masih bisa dipulihkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Selesai')),
        ],
      ),
    );
  } catch (e) {
    debugPrint('Cadangan gagal: $e');
    pesan.showSnackBar(SnackBar(
        content: Text(pesanGagalBerkas(e, 'Cadangan gagal dibuat. Coba lagi.'))));
  } finally {
    zip?.delete().ignore();
  }
}
