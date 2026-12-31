import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import '../lahan/kartu_lahan.dart';
import '../lahan/lahan.dart';
import '../lahan/pilih_lahan.dart';
import 'alur_periksa.dart';
import 'mutu_foto.dart';

/// Tag `Hero` foto yang diperiksa, dari pratinjau ke kepala hasil (desain 7.2).
const String tagFotoPeriksa = 'foto-periksa';

/// S04: foto dan pengingat sebelum model dijalankan.
class LayarPratinjau extends ConsumerStatefulWidget {
  const LayarPratinjau({super.key});

  @override
  ConsumerState<LayarPratinjau> createState() => _LayarPratinjauState();
}

class _LayarPratinjauState extends ConsumerState<LayarPratinjau> {
  /// Tetap digambar selama layar ini menutup atau tertutup layar hasil.
  StatusPeriksa _tampil = const Kosong();

  void _periksa() {
    ref.read(alurPeriksaProvider.notifier).periksa();
    context.push(Rute.hasil);
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(alurPeriksaProvider);
    if (status is Membaca || status is Siap || status is FotoRusak) _tampil = status;
    final tampil = _tampil;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) ref.read(alurPeriksaProvider.notifier).batal();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.maybePop(context),
            tooltip: 'Kembali',
            icon: const Icon(Ikon.arrowBack),
          ),
          title: const Text('Periksa foto daun'),
          titleSpacing: 0,
        ),
        body: tampil is FotoRusak ? const _Rusak() : _isi(tampil),
        bottomNavigationBar: BilahAksi(anak: [
          OutlinedButton(
              onPressed: () => Navigator.maybePop(context), child: const Text('Foto ulang')),
          if (tampil is! FotoRusak)
            FilledButton(
              onPressed: status is Siap ? _periksa : null,
              child: const Text('Periksa daun ini'),
            ),
        ]),
      ),
    );
  }

  Widget _isi(StatusPeriksa s) {
    final teks = Theme.of(context).textTheme;
    Widget butir(IconData ikon, String isi) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Icon(ikon, size: 20, color: Warna.primer),
            Expanded(
                child: Text(isi, style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut))),
          ],
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(Bentuk.margin, 4, Bentuk.margin, 24),
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            border: Border.all(color: Warna.garis),
            borderRadius: BorderRadius.circular(Bentuk.kartu),
          ),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(Bentuk.kartu)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 320,
                child: s is AdaFoto
                    ? HeroMode(
                        enabled: !MediaQuery.disableAnimationsOf(context),
                        child: Hero(
                          tag: tagFotoPeriksa,
                          child: Image.file(
                            s.foto,
                            fit: BoxFit.cover,
                            semanticLabel: 'Foto daun yang akan diperiksa',
                            errorBuilder: (_, _, _) =>
                                const ColoredBox(color: Warna.kartuTegas),
                          ),
                        ),
                      )
                    : null,
              ),
              _BarisMutu(s is Siap ? s.mutu : null),
            ],
          ),
        ),
        const _SimpanKeLahan(),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
              color: Warna.kartu, borderRadius: BorderRadius.circular(Bentuk.kartu)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text('Sebelum diperiksa', style: teks.labelLarge),
              butir(Ikon.eco, 'Pastikan satu daun padi terlihat jelas dan memenuhi bingkai.'),
              butir(Ikon.centerFocusStrong, 'Bagian yang bergejala tidak buram.'),
            ],
          ),
        ),
      ],
    );
  }
}

/// Lahan untuk hasil pemeriksaan ini. Tidak tampil bila belum ada lahan.
class _SimpanKeLahan extends ConsumerWidget {
  const _SimpanKeLahan();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semua = ref.watch(lahanProvider).value ?? const [];
    if (semua.isEmpty) return const SizedBox();
    final teks = Theme.of(context).textTheme;
    final lembut = teks.labelMedium!.copyWith(color: Warna.tintaLembut);
    final l = ref.watch(lahanTerpilihProvider);
    final keterangan =
        l == null ? '' : [?l.varietas, ?l.umur(ref.watch(jamProvider)())].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        Text('Simpan ke lahan (opsional)', style: lembut),
        const SizedBox(height: 8),
        Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          decoration: BoxDecoration(
            border: Border.all(color: Warna.garis),
            borderRadius: BorderRadius.circular(Bentuk.kartu),
          ),
          child: Row(
            spacing: 12,
            children: [
              if (l != null)
                GambarLahan(l.foto, lebar: 52, tinggi: 44, radius: Bentuk.kecil),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l?.nama ?? 'Tanpa lahan',
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: teks.titleMedium),
                    if (keterangan.isNotEmpty) Text(keterangan, style: lembut),
                  ],
                ),
              ),
              TextButton(
                onPressed: () async {
                  final id = await tampilkanPilihLahan(context, semua,
                      terpilih: l?.id ?? tanpaLahan);
                  if (id == null || !context.mounted) return;
                  ref.read(pilihanLahanProvider.notifier).pilih(id == tanpaLahan ? null : id);
                },
                child: Text(l == null ? 'Pilih' : 'Ganti',
                    semanticsLabel: l == null ? 'Pilih lahan' : 'Ganti lahan'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Menilai cahaya dan ketajaman foto saja, bukan isi daunnya.
class _BarisMutu extends StatelessWidget {
  const _BarisMutu(this.mutu);

  final MutuFoto? mutu;

  @override
  Widget build(BuildContext context) {
    final (ikon, isi) = switch (mutu) {
      null || MutuFoto.kosong => (Ikon.info, 'Membaca foto…'),
      MutuFoto.baik => (Ikon.checkCircle, 'Cahaya cukup · Foto tidak buram'),
      MutuFoto.gelap => (
          Ikon.wbSunny,
          'Foto agak gelap. Coba ulangi di tempat yang lebih terang.'
        ),
      MutuFoto.terang => (
          Ikon.wbSunny,
          'Foto terlalu terang. Coba ulangi tanpa sinar matahari langsung.'
        ),
      MutuFoto.buram => (
          Ikon.centerFocusStrong,
          'Foto agak buram. Coba ulangi dan tahan HP sampai gambarnya tajam.'
        ),
    };
    final warna = switch (mutu) {
      null || MutuFoto.kosong => WarnaKondisi.belumDikenali,
      MutuFoto.baik => WarnaKondisi.daunSehat,
      _ => WarnaKondisi.peringatanMutu,
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        color: warna.wadah,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          spacing: 8,
          children: [
            Icon(ikon, size: 18, color: warna.teks),
            Expanded(
              child: Text(isi,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium!
                      .copyWith(fontSize: 14, color: warna.teks)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Rusak extends StatelessWidget {
  const _Rusak();

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 16,
            children: [
              Image.asset('assets/gambar/fluent/kamera.png',
                  width: 96, height: 96, excludeFromSemantics: true),
              Text('Foto tidak terbaca atau kosong. Ambil foto lain.',
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      );
}
