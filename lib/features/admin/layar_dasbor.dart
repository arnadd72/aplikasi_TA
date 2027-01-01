import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../panduan/panduan.dart';
import 'data_admin.dart';
import 'kerangka_admin.dart';
import 'layanan_admin.dart';
import 'layar_arsip.dart';
import 'layar_editor.dart';

/// A02 Dasbor admin.
class LayarDasbor extends ConsumerWidget {
  const LayarDasbor({super.key, required this.keluar});

  final VoidCallback keluar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teks = Theme.of(context).textTheme;
    void buka(Widget layar) =>
        Navigator.push<void>(context, MaterialPageRoute(builder: (_) => layar));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _tinggalkan(context);
      },
      child: KerangkaAdmin(
        key: const Key('layar-dasbor'),
        judul: 'Panduan',
        awalan: IconButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).maybePop(),
          tooltip: 'Kembali ke mode petani',
          icon: const Icon(Ikon.arrowBack),
        ),
        aksi: IconButton(
          onPressed: () => _akun(context),
          tooltip: 'Akun admin',
          icon: const Icon(Ikon.accountCircle),
        ),
        isi: MuatAdmin(
          dasborProvider,
          (d) => RefreshIndicator(
            onRefresh: () => ref.refresh(dasborProvider.future),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                  Bentuk.margin, 8, Bentuk.margin, MediaQuery.paddingOf(context).bottom + 24),
              children: [
                KartuAdmin(
                  sisipan: EdgeInsets.zero,
                  anak: Column(
                    children: [
                      for (final (i, k) in d.kondisi.indexed) ...[
                        if (i > 0) garisAdmin,
                        _BarisKondisi(k, () => buka(LayarEditor(k))),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                        header: true, child: Text('Aktivitas terakhir', style: teks.titleMedium)),
                    TextButton(
                        onPressed: () => buka(const LayarArsip()),
                        child: const Text('Riwayat versi')),
                  ],
                ),
                KartuAdmin(
                  anak: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      if (d.aktivitas.isEmpty) const Text('Belum ada panduan yang diterbitkan.'),
                      for (final a in d.aktivitas) TeksAktivitas(a),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Pita(
                    ikon: Ikon.info,
                    teks: 'Pilih Keluar di menu akun sebelum meminjamkan HP.',
                    warna: WarnaKondisi.info),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Sesi admin bertahan setelah kembali ke mode petani, jadi admin diingatkan dulu.
  Future<void> _tinggalkan(BuildContext context) async {
    final pilihKeluar = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Anda masih masuk sebagai admin'),
        content: const Text('Agar aman, pilih Keluar. Jika tetap masuk, siapa pun yang memegang '
            'HP ini bisa membuka mode admin tanpa kata sandi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Tetap masuk')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Keluar')),
        ],
      ),
    );
    if (pilihKeluar == null || !context.mounted) return;
    pilihKeluar ? keluar() : Navigator.of(context, rootNavigator: true).pop();
  }

  Future<void> _akun(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _LembarAkun(keluar),
      );
}

String waktuAdmin(DateTime t) => '${formatTanggal(t)}, ${formatJam(t)}';

class TeksAktivitas extends StatelessWidget {
  const TeksAktivitas(this.aktivitas, {super.key});

  final Aktivitas aktivitas;

  @override
  Widget build(BuildContext context) {
    final a = aktivitas;
    return Text.rich(
      TextSpan(children: [
        TextSpan(
            text: waktuAdmin(a.waktu), style: const TextStyle(fontWeight: FontWeight.w700)),
        TextSpan(text: ' · ${a.oleh} ${a.tindakan}'),
      ]),
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 14),
    );
  }
}

class _BarisKondisi extends ConsumerWidget {
  const _BarisKondisi(this.kondisi, this.tekan);

  final KondisiAdmin kondisi;
  final VoidCallback tekan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teks = Theme.of(context).textTheme;
    final t = kondisi.terbit;
    final gambar = (t.isi['gambar'] as List).map(GambarPanduan.dariJson).firstOrNull;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: tekan,
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              spacing: 12,
              children: [
                FotoAdmin(gambar, sisi: 52),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(kondisi.kelas.nama, style: teks.titleMedium),
                      if (kondisi.draf != null)
                        const ChipAdmin('Draf belum terbit', WarnaKondisi.hawarDaun)
                      else
                        Text(
                            t.versi == 0
                                ? 'Panduan bawaan'
                                : 'Terbit v${t.versi} · ${formatTanggal(t.terbit)}',
                            style: teks.bodyMedium!
                                .copyWith(fontSize: 14, color: Warna.tintaLembut)),
                    ],
                  ),
                ),
                const Icon(Ikon.chevronRight, color: Warna.tintaLembut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChipAdmin extends StatelessWidget {
  const ChipAdmin(this.label, this.warna, {super.key});

  final String label;
  final WarnaPasangan warna;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: warna.wadah),
        child: Text(label,
            style: Theme.of(context).textTheme.labelMedium!.copyWith(color: warna.teks)),
      );
}

/// Foto panduan persegi; kotak abu bila berkasnya tidak ada di HP ini.
class FotoAdmin extends ConsumerWidget {
  const FotoAdmin(this.gambar, {super.key, this.sisi, this.label, this.penuh = false});

  final GambarPanduan? gambar;
  final double? sisi;
  final String? label;

  /// Mengisi lebar tempatnya, tanpa sudut bulat.
  final bool penuh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const kosong = ColoredBox(
        color: Warna.kartuTegas, child: Center(child: Icon(Ikon.image, color: Warna.tintaLembut)));
    return SizedBox(
      width: penuh ? double.infinity : sisi,
      height: sisi,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(penuh ? 0 : 10),
        child: switch (gambar) {
          null => kosong,
          final g => Image(
              image: ref.watch(gambarPanduanProvider)(g),
              fit: BoxFit.cover,
              semanticLabel: label,
              excludeFromSemantics: label == null,
              errorBuilder: (_, _, _) => kosong,
            ),
        },
      ),
    );
  }
}

class _LembarAkun extends ConsumerStatefulWidget {
  const _LembarAkun(this.keluar);

  final VoidCallback keluar;

  @override
  ConsumerState<_LembarAkun> createState() => _LembarAkunState();
}

class _LembarAkunState extends ConsumerState<_LembarAkun> {
  final _nama = TextEditingController();
  String? _email;
  String? _galat;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    ref.read(layananAdminProvider)!.sesi().then((s) {
      if (!mounted || s == null) return;
      setState(() => _email = s.email);
      _nama.text = s.nama ?? '';
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_nama.text.trim().isEmpty) {
      return setState(() => _galat = 'Nama belum diisi');
    }
    setState(() {
      _menyimpan = true;
      _galat = null;
    });
    try {
      await ref.read(layananAdminProvider)!.ubahNama(_nama.text.trim());
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _galat = sebabGagal(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Pegangan(),
              Semantics(header: true, child: Text('Akun admin', style: teks.titleLarge)),
              Text(_email ?? '', style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
              const SizedBox(height: 16),
              IsianAdmin(
                key: const Key('nama-admin'),
                label: 'Nama',
                pengendali: _nama,
                maks: 40,
                kapital: TextCapitalization.words,
                keterangan: 'Tertulis di riwayat setiap kali Anda menerbitkan panduan.',
                galat: _galat,
                hanyaBaca: _menyimpan,
              ),
              const SizedBox(height: 16),
              FilledButton(
                  onPressed: _menyimpan ? null : _simpan,
                  child: Text(_menyimpan ? 'Menyimpan…' : 'Simpan nama')),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  widget.keluar();
                },
                icon: const Icon(Ikon.logout, size: 20),
                label: const Text('Keluar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
