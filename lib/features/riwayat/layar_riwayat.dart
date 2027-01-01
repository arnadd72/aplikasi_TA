import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kilau.dart';
import '../../core/widget/lembar_pilihan.dart';
import '../../core/widget/pesan_kosong.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import '../deteksi/kelas_daun.dart';
import '../deteksi/layar_hasil.dart' show warnaKelas;
import '../deteksi/pemeriksaan.dart';
import '../lahan/lahan.dart';
import '../lahan/pilih_lahan.dart';
import 'baris_riwayat.dart';
import 'ekspor_pdf.dart';

enum _Rentang {
  hariIni('Hari ini', 1),
  tujuhHari('7 hari terakhir', 7),
  tigaPuluhHari('30 hari terakhir', 30);

  const _Rentang(this.label, this.hari);

  final String label;
  final int hari;
}

/// S12 Riwayat.
class LayarRiwayat extends ConsumerStatefulWidget {
  const LayarRiwayat({super.key});

  @override
  ConsumerState<LayarRiwayat> createState() => _LayarRiwayatState();
}

class _LayarRiwayatState extends ConsumerState<LayarRiwayat> {
  KelasDaun? _kondisi;
  _Rentang? _rentang;

  /// Id lahan, atau [tanpaLahan].
  String? _lahan;

  /// Null bila pencarian tertutup.
  String? _cari;

  /// Sudah terhapus dari penyimpanan, tetapi barisnya masih menutup perlahan.
  final Map<String, Pemeriksaan> _dihapus = {};

  Future<void> _buka(Pemeriksaan p) async {
    if (await bukaHasil(context, ref, p, asal: 'riwayat') && mounted) {
      setState(() => _dihapus[p.id] = p);
    }
  }

  Future<void> _pilihRentang() async {
    final r = await tampilkanPilihan(context, 'Saring menurut tanggal',
        [for (final r in _Rentang.values) (r, r.label, null)]);
    if (r != null && mounted) setState(() => _rentang = r);
  }

  Future<void> _pilihKondisi() async {
    final k = await tampilkanPilihan(context, 'Saring menurut kondisi',
        [for (final k in KelasDaun.values) (k, k.nama, warnaKelas(k).teks)]);
    if (k != null && mounted) setState(() => _kondisi = k);
  }

  Future<void> _pilihLahan(List<Lahan> lahan) async {
    final id = await tampilkanPilihLahan(context, lahan, judul: 'Saring menurut lahan');
    if (id != null && mounted) setState(() => _lahan = id);
  }

  void _hapusSaringan() => setState(() {
        _kondisi = null;
        _rentang = null;
        _lahan = null;
      });

  @override
  Widget build(BuildContext context) {
    final riwayat = ref.watch(riwayatProvider);
    // Hasil yang muncul lagi berarti datanya dipulihkan dari cadangan.
    ref.listen(riwayatProvider, (_, baru) {
      if (baru case AsyncData(:final value, isLoading: false)) {
        _dihapus.removeWhere((id, _) => value.any((p) => p.id == id));
      }
    });
    final lahan = ref.watch(lahanProvider).value ?? const [];
    final tersimpan = riwayat.value ?? const <Pemeriksaan>[];
    final tampil = tersimpan.where(_penyaring(lahan)).toList();
    return PopScope(
      canPop: _cari == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _cari = null);
      },
      child: Scaffold(
        key: const Key('layar-riwayat'),
        appBar: _cari == null
            ? _bilahJudul(_sisa(tersimpan).isNotEmpty, tampil, lahan)
            : _bilahCari(),
        body: switch (riwayat) {
          AsyncValue(:final value?) => _isi(value, lahan),
          AsyncValue(isLoading: true) => _denganSaringan(const _Kerangka(), lahan),
          _ => PesanKosong(
              judul: 'Riwayat tidak bisa dibuka',
              isi: 'Hasil yang tersimpan tidak dihapus.',
              tombol: OutlinedButton(
                onPressed: () => ref.invalidate(riwayatProvider),
                child: const Text('Coba lagi'),
              ),
            ),
        },
      ),
    );
  }

  Future<void> _ekspor(List<Pemeriksaan> hasil, List<Lahan> lahan) => eksporPdf(
        context,
        ref,
        hasil: hasil,
        namaLahan: {for (final l in lahan) l.id: l.nama},
        saringan: [?_rentang?.label, ?_kondisi?.nama, ?_namaSaringanLahan(lahan)],
      );

  AppBar _bilahJudul(bool adaIsi, List<Pemeriksaan> tampil, List<Lahan> lahan) => AppBar(
        title: const Text('Riwayat'),
        actions: [
          if (adaIsi)
            IconButton(
              onPressed: () => setState(() => _cari = ''),
              tooltip: 'Cari',
              icon: const Icon(Ikon.search),
            ),
          // Yang diekspor sama dengan yang terlihat.
          if (tampil.isNotEmpty)
            IconButton(
              onPressed: () => _ekspor(tampil, lahan),
              tooltip: 'Ekspor PDF',
              icon: const Icon(Ikon.pictureAsPdf),
            ),
          const SizedBox(width: 4),
        ],
      );

  AppBar _bilahCari() => AppBar(
        leading: IconButton(
          onPressed: () => setState(() => _cari = null),
          tooltip: 'Tutup pencarian',
          icon: const Icon(Ikon.arrowBack),
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: Bentuk.margin),
          child: TextField(
            autofocus: true,
            textInputAction: TextInputAction.search,
            style: Theme.of(context).textTheme.bodyLarge,
            decoration: const InputDecoration(
              hintText: 'Lahan, kondisi atau tanggal',
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 13),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
            onChanged: (s) => setState(() => _cari = s),
          ),
        ),
      );

  Iterable<Pemeriksaan> _sisa(List<Pemeriksaan> semua) =>
      semua.where((p) => !_dihapus.containsKey(p.id));

  /// True untuk hasil yang cocok dengan pencarian dan semua saringan.
  bool Function(Pemeriksaan) _penyaring(List<Lahan> lahan) {
    final kini = ref.watch(jamProvider)();
    final namaLahan = {for (final l in lahan) l.id: l.nama};
    final kata = (_cari ?? '').toLowerCase().split(' ').where((k) => k.isNotEmpty);
    return (p) {
      if (_dihapus.containsKey(p.id)) return false;
      if (_kondisi != null && p.kelas != _kondisi) return false;
      if (_rentang != null && hariKe(p.waktu, kini) > _rentang!.hari) return false;
      final nama = namaLahan[p.lahanId];
      if (_lahanAktif(lahan) case final id?) {
        if (id == tanpaLahan ? nama != null : p.lahanId != id) return false;
      }
      final isi = '${nama ?? 'Tanpa lahan'} ${p.kelas.nama} ${formatTanggal(p.waktu)}'
          .toLowerCase();
      return kata.every(isi.contains);
    };
  }

  Widget _isi(List<Pemeriksaan> tersimpan, List<Lahan> lahan) {
    if (_sisa(tersimpan).isEmpty) {
      return PesanKosong(
        gambar: 'assets/gambar/fluent/arsip.png',
        judul: 'Belum ada pemeriksaan tersimpan',
        isi: 'Hasil yang Anda simpan akan muncul di sini, bisa dibuka tanpa internet.',
        tombol: FilledButton(
          onPressed: () => context.push(Rute.periksa),
          child: const Text('Periksa daun'),
        ),
      );
    }
    final kini = ref.watch(jamProvider)();
    final namaLahan = {for (final l in lahan) l.id: l.nama};
    final tampil = _penyaring(lahan);

    // Baris yang baru dihapus ikut digambar supaya menutupnya terlihat.
    final semua = [
      ...tersimpan,
      ..._dihapus.values.where((d) => tersimpan.every((p) => p.id != d.id)),
    ]..sort((a, b) => b.waktu.compareTo(a.waktu));
    if (!semua.any(tampil)) {
      return _denganSaringan(
        (_cari ?? '').trim().isEmpty
            ? PesanKosong(
                judul: 'Tidak ada hasil untuk saringan ini',
                tombol:
                    TextButton(onPressed: _hapusSaringan, child: const Text('Hapus saringan')),
              )
            : PesanKosong(
                judul: 'Tidak ada hasil untuk "${_cari!.trim()}"',
                isi: 'Coba kata lain, atau hapus saringan yang aktif.',
              ),
        lahan,
      );
    }

    final perHari = <String, List<Pemeriksaan>>{};
    for (final p in semua) {
      perHari.putIfAbsent(formatHari(p.waktu, kini), () => []).add(p);
    }
    String keterangan(Pemeriksaan p) => lahan.isEmpty
        ? 'Pukul ${formatJam(p.waktu)}'
        : '${namaLahan[p.lahanId] ?? 'Tanpa lahan'} · ${formatJam(p.waktu)}';
    final butir = [
      for (final MapEntry(key: hari, value: hasil) in perHari.entries) ...[
        _Lipat(key: ValueKey(hari), tampil: hasil.any(tampil), anak: _JudulHari(hari)),
        for (final p in hasil)
          _Lipat(
            key: ValueKey(p.id),
            tampil: tampil(p),
            anak: BarisRiwayat(p,
                keterangan: keterangan(p), asal: 'riwayat', ketuk: () => _buka(p)),
          ),
      ],
    ];
    return _denganSaringan(
      ListView.builder(
        padding: EdgeInsets.fromLTRB(
            Bentuk.margin, 0, Bentuk.margin, MediaQuery.paddingOf(context).bottom + 24),
        itemCount: butir.length,
        itemBuilder: (_, i) => butir[i],
      ),
      lahan,
    );
  }

  /// Saringan lahan gugur bila lahannya sudah dihapus.
  String? _lahanAktif(List<Lahan> lahan) =>
      _lahan == tanpaLahan || lahan.any((l) => l.id == _lahan) ? _lahan : null;

  String? _namaSaringanLahan(List<Lahan> lahan) => switch (_lahanAktif(lahan)) {
        null => null,
        final id => lahan.where((l) => l.id == id).firstOrNull?.nama ?? 'Tanpa lahan',
      };

  Widget _denganSaringan(Widget isi, List<Lahan> lahan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Bentuk.margin),
          child: Wrap(
            spacing: 8,
            children: [
              _Saringan(
                label: 'Tanggal',
                terpilih: _rentang?.label,
                pilih: _pilihRentang,
                hapus: () => setState(() => _rentang = null),
              ),
              _Saringan(
                label: 'Kondisi',
                terpilih: _kondisi?.nama,
                pilih: _pilihKondisi,
                hapus: () => setState(() => _kondisi = null),
              ),
              if (lahan.isNotEmpty)
                _Saringan(
                  label: 'Lahan',
                  terpilih: _namaSaringanLahan(lahan),
                  pilih: () => _pilihLahan(lahan),
                  hapus: () => setState(() => _lahan = null),
                ),
            ],
          ),
        ),
        Expanded(child: isi),
      ],
    );
  }
}

/// Membuka pilihan saringan; setelah terpilih, ketukan berikutnya menghapusnya.
class _Saringan extends StatelessWidget {
  const _Saringan({
    required this.label,
    required this.terpilih,
    required this.pilih,
    required this.hapus,
  });

  final String label;
  final String? terpilih;
  final VoidCallback pilih;
  final VoidCallback hapus;

  @override
  Widget build(BuildContext context) {
    final aktif = terpilih != null;
    return OutlinedButton.icon(
      onPressed: aktif ? hapus : pilih,
      style: gayaChip(context, aktif: aktif),
      iconAlignment: IconAlignment.end,
      icon: Icon(aktif ? Ikon.close : Ikon.expandMore,
          size: 18,
          color: aktif ? Warna.diAtasWadahPrimer : Warna.tinta,
          semanticLabel: aktif ? 'Hapus saringan' : 'Saring'),
      label: Text(terpilih ?? label),
    );
  }
}

/// Menutup dan membuka [anak] supaya baris lain bergeser, tidak melompat (desain 7.8).
class _Lipat extends StatelessWidget {
  const _Lipat({super.key, required this.tampil, required this.anak});

  final bool tampil;
  final Widget anak;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : Gerak.sedang,
        switchInCurve: Easing.standard,
        switchOutCurve: Easing.standard,
        transitionBuilder: (c, a) => SizeTransition(
            sizeFactor: a, axisAlignment: -1, child: FadeTransition(opacity: a, child: c)),
        child: tampil ? anak : const SizedBox.shrink(),
      );
}

class _JudulHari extends StatelessWidget {
  const _JudulHari(this.hari);

  final String hari;

  @override
  Widget build(BuildContext context) => Container(
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.only(top: 20, bottom: 4),
        child: Semantics(
          header: true,
          child: Text(hari,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge!
                  .copyWith(fontSize: 14, height: 20 / 14, color: Warna.tintaLembut)),
        ),
      );
}

/// Kerangka daftar selama riwayat dibaca.
class _Kerangka extends StatelessWidget {
  const _Kerangka();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
        child: SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(Bentuk.margin, 22, Bentuk.margin, 0),
          child: Kilau(
            radius: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 20,
              children: [
                Balok(72, 16),
                _KerangkaBaris(),
                _KerangkaBaris(),
                _KerangkaBaris(),
                _KerangkaBaris(),
              ],
            ),
          ),
        ),
      );
}

class _KerangkaBaris extends StatelessWidget {
  const _KerangkaBaris();

  @override
  Widget build(BuildContext context) => const Row(
        spacing: 12,
        children: [
          Balok(sisiFotoBaris, sisiFotoBaris, radius: sudutFotoBaris),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [Balok(110, 28, radius: Bentuk.kecil), Balok(84, 16)],
            ),
          ),
          Balok(40, 20),
        ],
      );
}
