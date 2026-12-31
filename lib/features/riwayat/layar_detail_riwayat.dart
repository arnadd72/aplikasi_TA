import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/ikon.dart';
import '../../core/widget/kerangka_foto.dart';
import '../../core/widget/tanya.dart';
import '../deteksi/kelas_daun.dart';
import '../deteksi/layar_hasil.dart';
import '../deteksi/pemeriksaan.dart';
import '../lahan/lahan.dart';
import '../lahan/pilih_lahan.dart';
import '../panduan/layar_info_penyakit.dart' show PanduanGagal;
import '../panduan/panduan.dart';

/// Tag `Hero` foto hasil, dari baris di layar [asal] ke kepala layar ini.
/// [asal] membedakan baris yang sama di Riwayat dan di detail lahan.
String tagFotoRiwayat(String asal, String id) => 'riwayat-$asal-$id';

final _panduanVersiProvider = FutureProvider.autoDispose.family<Panduan, (KelasDaun, int)>(
    (ref, k) => ref.watch(panduanRepositoryProvider).versi(k.$1, k.$2));

/// S05 versi tersimpan, dengan panduan yang dilihat petani saat itu.
/// Ditutup dengan `true` bila petani memilih menghapusnya.
class LayarDetailRiwayat extends ConsumerWidget {
  const LayarDetailRiwayat(this.hasil, {super.key, required this.asal});

  final Pemeriksaan hasil;
  final String asal;

  Future<void> _tanyaHapus(BuildContext context) async {
    final hapus = await tanya(context,
        judul: 'Hapus hasil ini?',
        isi: 'Hasil dan salinan fotonya dihapus dari aplikasi. '
            'Foto di galeri HP tidak ikut terhapus.',
        aksi: 'Hapus',
        bahaya: true);
    if (hapus && context.mounted) Navigator.pop(context, true);
  }

  Future<void> _aturLahan(
      BuildContext context, WidgetRef ref, List<Lahan> lahan, String? kini) async {
    final id = await tampilkanPilihLahan(context, lahan, terpilih: kini ?? tanpaLahan);
    if (id == null || !context.mounted) return;
    try {
      await ref
          .read(pemeriksaanRepositoryProvider)
          .aturLahan(hasil, id == tanpaLahan ? null : id);
    } catch (e) {
      debugPrint('Lahan hasil gagal diubah: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')));
      return;
    }
    if (context.mounted) ref.invalidate(riwayatProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semua = ref.watch(lahanProvider).value ?? const [];
    // Lahannya bisa berganti selama layar ini terbuka.
    final kini = (ref.watch(riwayatProvider).value ?? const [])
            .where((p) => p.id == hasil.id)
            .firstOrNull ??
        hasil;
    final lahan = semua.where((l) => l.id == kini.lahanId).firstOrNull;
    return KerangkaFoto(
      key: const Key('layar-detail-riwayat'),
      foto: FileImage(hasil.foto),
      labelFoto: 'Foto daun yang diperiksa',
      tagHero: tagFotoRiwayat(asal, hasil.id),
      judul: hasil.kelas.nama,
      aksi: TombolBulat(
          ikon: Ikon.delete, label: 'Hapus hasil', ketuk: () => _tanyaHapus(context)),
      anak: [
        switch (ref.watch(_panduanVersiProvider((hasil.kelas, hasil.versiPanduan)))) {
          AsyncData(value: final p) => IsiHasil(
              kelas: hasil.kelas,
              skor: hasil.skor,
              waktu: hasil.waktu,
              panduan: p,
              lahan: lahan?.nama,
              aksiLahan: semua.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () => _aturLahan(context, ref, semua, lahan?.id),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      child: Text(lahan == null ? 'Kaitkan ke lahan' : 'Ganti lahan'),
                    ),
            ),
          AsyncError() => const PanduanGagal(),
          _ => const SizedBox(),
        },
      ],
    );
  }
}
