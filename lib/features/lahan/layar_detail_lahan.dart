import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/tanya.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import '../deteksi/pemeriksaan.dart';
import '../riwayat/baris_riwayat.dart';
import 'kartu_lahan.dart';
import 'lahan.dart';
import 'layar_form_lahan.dart';

/// Tag `Hero` foto lahan, dari kartu di layar [asal] ke detail.
String tagFotoLahan(String asal, String id) => 'lahan-$asal-$id';

Future<void> bukaDetailLahan(BuildContext context, Lahan l, {required String asal}) =>
    Navigator.of(context, rootNavigator: true)
        .push<void>(MaterialPageRoute(builder: (_) => LayarDetailLahan(l, asal: asal)));

/// S18 Detail lahan.
class LayarDetailLahan extends ConsumerStatefulWidget {
  const LayarDetailLahan(this.lahan, {super.key, required this.asal});

  final Lahan lahan;
  final String asal;

  @override
  ConsumerState<LayarDetailLahan> createState() => _LayarDetailLahanState();
}

class _LayarDetailLahanState extends ConsumerState<LayarDetailLahan> {
  /// Tetap digambar selama layar ini menutup setelah lahannya dihapus.
  late Lahan _lahan = widget.lahan;

  Future<void> _hapus() async {
    final yakin = await tanya(context,
        judul: 'Hapus ${_lahan.nama}?',
        isi: 'Data dan foto lahan ini dihapus dari aplikasi. '
            'Riwayat pemeriksaan tetap disimpan.',
        aksi: 'Hapus',
        bahaya: true);
    if (!yakin || !mounted) return;
    final pesan = ScaffoldMessenger.of(context);
    try {
      await ref.read(lahanRepositoryProvider).hapus(_lahan);
    } catch (e) {
      debugPrint('Lahan gagal dihapus: $e');
      pesan.showSnackBar(const SnackBar(content: Text('Gagal menghapus. Coba lagi.')));
      return;
    }
    pesan.showSnackBar(const SnackBar(content: Text('Lahan dihapus')));
    if (!mounted) return;
    ref.invalidate(lahanProvider);
    ref.invalidate(riwayatProvider);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final semua = ref.watch(lahanProvider).value ?? const [];
    final l = _lahan = semua.where((l) => l.id == _lahan.id).firstOrNull ?? _lahan;
    final tanam = [
      if (l.tanggalTanam case final t?) 'Ditanam ${formatTanggal(t)}',
      ?l.umur(ref.watch(jamProvider)()),
    ].join(' · ');
    return Scaffold(
      key: const Key('layar-detail-lahan'),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Kembali',
          icon: const Icon(Ikon.arrowBack),
        ),
        titleSpacing: 0,
        title: Text(l.nama),
        actions: [
          PopupMenuButton<VoidCallback>(
            tooltip: 'Menu lahan',
            icon: const Icon(Ikon.moreVert),
            onSelected: (f) => f(),
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: () => bukaFormLahan(context, l),
                  child: Text('Ubah', style: teks.bodyLarge)),
              PopupMenuItem(
                  value: _hapus,
                  child: Text('Hapus', style: teks.bodyLarge!.copyWith(color: Warna.galat))),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            Bentuk.margin, 4, Bentuk.margin, MediaQuery.paddingOf(context).bottom + 24),
        children: [
          GambarLahan(l.foto,
              lebar: double.infinity,
              tinggi: 170,
              radius: Bentuk.kartu,
              besar: true,
              tag: tagFotoLahan(widget.asal, l.id)),
          const SizedBox(height: 12),
          ChipLahan(l, tandaiKosong: true),
          const SizedBox(height: 8),
          Text(tanam.isEmpty ? 'Tanggal tanam belum diisi' : tanam, style: teks.titleMedium),
          if (l.catatan case final c?) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                  color: Warna.kartu, borderRadius: BorderRadius.circular(Bentuk.kartu)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Catatan',
                      style: teks.labelMedium!.copyWith(color: Warna.tintaLembut)),
                  Text(c, style: teks.bodyLarge),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Semantics(
              header: true, child: Text('Pemeriksaan di lahan ini', style: teks.titleLarge)),
          const SizedBox(height: 4),
          ..._pemeriksaan(teks),
        ],
      ),
    );
  }

  List<Widget> _pemeriksaan(TextTheme teks) {
    final riwayat = ref.watch(riwayatProvider);
    final milik = riwayat.value?.where((p) => p.lahanId == _lahan.id);
    if (milik != null && milik.isNotEmpty) {
      return [
        for (final p in milik)
          BarisRiwayat(p,
              keterangan: '${formatTanggal(p.waktu)} · ${formatJam(p.waktu)}',
              asal: 'lahan',
              ketuk: () => bukaHasil(context, ref, p, asal: 'lahan')),
      ];
    }
    return [
      if (milik != null || riwayat.hasError)
        Text(
            milik == null
                ? 'Pemeriksaan belum bisa dimuat.'
                : 'Belum ada pemeriksaan di lahan ini.',
            style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
    ];
  }
}
