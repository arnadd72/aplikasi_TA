import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../deteksi/kelas_daun.dart';
import '../deteksi/layar_hasil.dart';
import '../deteksi/pemeriksaan.dart';
import '../panduan/layar_info_penyakit.dart' show PanduanGagal;
import '../panduan/panduan.dart';

/// Tag `Hero` foto hasil, dari baris Riwayat ke kepala layar ini.
String tagFotoRiwayat(String id) => 'riwayat-$id';

final _panduanVersiProvider = FutureProvider.autoDispose.family<Panduan, (KelasDaun, int)>(
    (ref, k) => ref.watch(panduanRepositoryProvider).versi(k.$1, k.$2));

/// S05 versi tersimpan, dengan panduan yang dilihat petani saat itu.
/// Ditutup dengan `true` bila petani memilih menghapusnya.
class LayarDetailRiwayat extends ConsumerWidget {
  const LayarDetailRiwayat(this.hasil, {super.key});

  final Pemeriksaan hasil;

  Future<void> _tanyaHapus(BuildContext context) async {
    final hapus = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus hasil ini?'),
        content: const Text('Hasil dan salinan fotonya dihapus dari aplikasi. '
            'Foto di galeri HP tidak ikut terhapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: Warna.galat),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (hapus == true && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => KerangkaFoto(
        key: const Key('layar-detail-riwayat'),
        foto: FileImage(hasil.foto),
        labelFoto: 'Foto daun yang diperiksa',
        tagHero: tagFotoRiwayat(hasil.id),
        judul: hasil.kelas.nama,
        aksi: TombolBulat(
            ikon: Ikon.delete, label: 'Hapus hasil', ketuk: () => _tanyaHapus(context)),
        anak: [
          switch (ref.watch(_panduanVersiProvider((hasil.kelas, hasil.versiPanduan)))) {
            AsyncData(value: final p) => IsiHasil(
                kelas: hasil.kelas, skor: hasil.skor, waktu: hasil.waktu, panduan: p),
            AsyncError() => const PanduanGagal(),
            _ => const SizedBox(),
          },
        ],
      );
}
