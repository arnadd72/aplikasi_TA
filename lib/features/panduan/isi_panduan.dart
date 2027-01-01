import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/jaringan/jaringan.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../deteksi/kelas_daun.dart';
import '../suara/tombol_dengarkan.dart';
import 'panduan.dart';

String _identitas(Sumber s) => '${s.lembaga}, ${s.tahun ?? 'tanpa tahun'}';

/// Isi satu panduan, dipakai hasil pemeriksaan dan Info penyakit (S05, S06, S16).
/// Bagian yang kosong tidak ditampilkan.
class IsiPanduan extends StatelessWidget {
  const IsiPanduan(this.panduan, {super.key, this.gejalaDulu = false, this.pembuka = const []});

  final Panduan panduan;

  /// Info penyakit membuka gejala lebih dulu; hasil pemeriksaan membuka penanganan.
  final bool gejalaDulu;

  /// Dibacakan sebelum isi panduan, misalnya skor hasil pemeriksaan.
  final List<String> pembuka;

  @override
  Widget build(BuildContext context) {
    final p = panduan;
    final teks = Theme.of(context).textTheme;
    Widget judul(String isi) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 4),
          child: Semantics(header: true, child: Text(isi, style: teks.titleLarge)),
        );
    // Judul pertama punya tombol di kanannya; turun sendiri pada teks besar.
    Widget judulUtama(String s) => Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(header: true, child: Text(s, style: teks.titleLarge)),
              TombolDengarkan([...pembuka, ...p.bacaan(gejalaDulu: gejalaDulu)]),
            ],
          ),
        );
    Widget isi(String s) => Align(
        alignment: AlignmentDirectional.centerStart, child: Text(s, style: teks.bodyMedium));
    // Di Info penyakit, sampulnya sudah tampil di kepala layar.
    List<Widget> foto(JenisGambar j) {
      final g = [
        for (final g in p.gambar)
          if (g.jenis == j && !(gejalaDulu && identical(g, p.sampul))) g,
      ];
      return [if (g.isNotEmpty) _BarisFoto(g, p.kelas, key: Key('foto-${j.name}'))];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (gejalaDulu) ...[
          judulUtama('Gejala'),
          isi(p.gejala),
          ...foto(JenisGambar.gejala),
        ],
        (gejalaDulu ? judul : judulUtama)(
            p.kelas == KelasDaun.daunSehat ? 'Pemeliharaan' : 'Penanganan'),
        ...foto(JenisGambar.penanganan),
        for (final (i, l) in p.penanganan.indexed) _LangkahBernomor(i + 1, l, p.sumber),
        if (p.pencegahan.isNotEmpty)
          _BukaTutup('Pencegahan', [
            if (p.pengantarPencegahan case final s?) isi(s),
            for (final l in p.pencegahan)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Ikon.check, size: 20, color: Warna.primer),
                  ),
                  Expanded(child: Text(l.judul, style: teks.bodyMedium)),
                ],
              ),
            for (final i in {for (final l in p.pencegahan) ?l.sumber}) _TombolSumber(p.sumber[i]),
          ]),
        if (p.kimia.isNotEmpty)
          _BukaTutup('Pengendalian kimia', [
            for (final (i, l) in p.kimia.indexed) _LangkahBernomor(i + 1, l, p.sumber),
          ]),
        if (!gejalaDulu)
          _BukaTutup('Gejala', [isi(p.gejala), ...foto(JenisGambar.gejala)]),
        if (p.penyebab case final s?) _BukaTutup('Kemungkinan penyebab', [isi(s)]),
        if (p.kapanMintaBantuan case final s?)
          _BukaTutup('Kapan minta bantuan penyuluh', [isi(s)]),
      ],
    );
  }
}

/// Foto referensi berjajar; ketukan memperbesarnya.
class _BarisFoto extends ConsumerWidget {
  const _BarisFoto(this.gambar, this.kelas, {super.key});

  final List<GambarPanduan> gambar;
  final KelasDaun kelas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jenis = gambar.first.jenis.label(kelas).toLowerCase();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 8,
        children: [
          for (final (i, g) in gambar.indexed)
            Expanded(
              child: AspectRatio(
                aspectRatio: gambar.length == 1 ? 16 / 9 : 1,
                child: Material(
                  color: Warna.kartuTegas,
                  borderRadius: BorderRadius.circular(Bentuk.sedang),
                  clipBehavior: Clip.antiAlias,
                  child: Ink.image(
                    image: ref.watch(gambarPanduanProvider)(g),
                    fit: BoxFit.cover,
                    onImageError: (_, _) {},
                    child: Semantics(
                      button: true,
                      label: 'Perbesar foto $jenis ${i + 1} dari ${gambar.length}',
                      child: InkWell(
                        onTap: () => perbesarFoto(context, ref.read(gambarPanduanProvider)(g),
                            'Foto $jenis ${kelas.nama}'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LangkahBernomor extends StatelessWidget {
  const _LangkahBernomor(this.nomor, this.langkah, this.sumber);

  final int nomor;
  final Langkah langkah;
  final List<Sumber> sumber;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Warna.wadahPrimer,
            child: Text('$nomor',
                textScaler: TextScaler.noScaling,
                style: teks.labelMedium!.copyWith(
                    fontSize: 14, fontWeight: FontWeight.w800, color: Warna.diAtasWadahPrimer)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(langkah.judul, style: teks.titleMedium),
                if (langkah.isi case final s?)
                  Text(s, style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
                if (langkah.sumber case final i?) _TombolSumber(sumber[i]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TombolSumber extends StatelessWidget {
  const _TombolSumber(this.sumber);

  final Sumber sumber;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => tampilkanSumber(context, sumber),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.only(right: 8),
            textStyle: Theme.of(context)
                .textTheme
                .labelMedium!
                .copyWith(fontWeight: FontWeight.w700),
          ),
          icon: const Icon(Ikon.menuBook, size: 18, color: Warna.primer),
          label: Text(_identitas(sumber)),
        ),
      );
}

class _BukaTutup extends StatefulWidget {
  const _BukaTutup(this.judul, this.anak);

  final String judul;
  final List<Widget> anak;

  @override
  State<_BukaTutup> createState() => _BukaTutupState();
}

class _BukaTutupState extends State<_BukaTutup> {
  bool _buka = false;

  @override
  Widget build(BuildContext context) {
    const garis = Border(top: BorderSide(color: Warna.garis));
    final durasi = MediaQuery.disableAnimationsOf(context) ? Duration.zero : Gerak.sedang;
    return ExpansionTile(
      title: Text(widget.judul, style: Theme.of(context).textTheme.titleMedium),
      trailing: AnimatedRotation(
        turns: _buka ? .5 : 0,
        duration: durasi,
        child: const Icon(Ikon.expandMore, color: Warna.tinta),
      ),
      onExpansionChanged: (b) => setState(() => _buka = b),
      expansionAnimationStyle: AnimationStyle(duration: durasi),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 14),
      shape: garis,
      collapsedShape: garis,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: widget.anak,
        ),
      ],
    );
  }
}

/// Lembar identitas sumber. Tautannya baru aktif saat ada jaringan.
Future<void> tampilkanSumber(BuildContext context, Sumber sumber) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _LembarSumber(sumber),
    );

class _LembarSumber extends ConsumerStatefulWidget {
  const _LembarSumber(this.sumber);

  final Sumber sumber;

  @override
  ConsumerState<_LembarSumber> createState() => _LembarSumberState();
}

class _LembarSumberState extends ConsumerState<_LembarSumber> {
  bool _gagal = false;

  Future<void> _buka() async {
    var terbuka = false;
    try {
      terbuka = await launchUrl(Uri.parse(widget.sumber.tautan),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Tautan sumber gagal dibuka: $e');
    }
    if (mounted) setState(() => _gagal = !terbuka);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final offline = ref.watch(offlineProvider).value ?? false;
    final pesan = offline
        ? 'Perlu internet untuk membuka tautan'
        : _gagal
            ? 'Tautan tidak bisa dibuka'
            : null;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Pegangan(),
            Semantics(header: true, child: Text('Sumber', style: teks.titleLarge)),
            const SizedBox(height: 16),
            Text(widget.sumber.judul, style: teks.titleMedium),
            const SizedBox(height: 4),
            Text(_identitas(widget.sumber),
                style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('buka-tautan'),
              onPressed: offline ? null : _buka,
              icon: const Icon(Ikon.openInNew, size: 20),
              label: const Text('Buka tautan'),
            ),
            if (pesan != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(offline ? Ikon.cloudOff : Ikon.info, size: 18, color: Warna.tintaLembut),
                    Expanded(
                      child: Text(pesan,
                          style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
