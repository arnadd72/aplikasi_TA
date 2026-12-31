import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart' show Pegangan;
import '../../core/widget/kilau.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import '../deteksi/kelas_daun.dart';
import '../deteksi/layar_hasil.dart' show LabelKondisi, warnaKelas;
import '../deteksi/pemeriksaan.dart';
import 'layar_detail_riwayat.dart';

enum _Rentang {
  hariIni('Hari ini', 1),
  tujuhHari('7 hari terakhir', 7),
  tigaPuluhHari('30 hari terakhir', 30);

  const _Rentang(this.label, this.hari);

  final String label;
  final int hari;
}

/// S12 Riwayat. Pencarian dan saringan Lahan menyusul bersama fitur Lahan,
/// ekspor PDF menyusul terpisah.
class LayarRiwayat extends ConsumerStatefulWidget {
  const LayarRiwayat({super.key});

  @override
  ConsumerState<LayarRiwayat> createState() => _LayarRiwayatState();
}

class _LayarRiwayatState extends ConsumerState<LayarRiwayat> {
  KelasDaun? _kondisi;
  _Rentang? _rentang;

  /// Sudah terhapus dari penyimpanan, tetapi barisnya masih menutup perlahan.
  final Set<String> _dihapus = {};

  Future<void> _buka(Pemeriksaan p) async {
    final hapus = await Navigator.of(context, rootNavigator: true)
        .push<bool>(MaterialPageRoute(builder: (_) => LayarDetailRiwayat(p)));
    if (hapus != true || !mounted) return;
    var pesan = 'Hasil dihapus';
    try {
      await ref.read(pemeriksaanRepositoryProvider).hapus(p);
      _dihapus.add(p.id);
    } catch (e) {
      debugPrint('Hasil gagal dihapus: $e');
      pesan = 'Gagal menghapus. Coba lagi.';
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _pilihRentang() async {
    final r = await _tampilkanPilihan(context, 'Saring menurut tanggal',
        [for (final r in _Rentang.values) (r, r.label, null)]);
    if (r != null && mounted) setState(() => _rentang = r);
  }

  Future<void> _pilihKondisi() async {
    final k = await _tampilkanPilihan(context, 'Saring menurut kondisi',
        [for (final k in KelasDaun.values) (k, k.nama, warnaKelas(k).teks)]);
    if (k != null && mounted) setState(() => _kondisi = k);
  }

  void _hapusSaringan() => setState(() {
        _kondisi = null;
        _rentang = null;
      });

  @override
  Widget build(BuildContext context) {
    final riwayat = ref.watch(riwayatProvider);
    return Scaffold(
      key: const Key('layar-riwayat'),
      appBar: AppBar(title: const Text('Riwayat')),
      body: switch (riwayat) {
        AsyncValue(:final value?) => _isi(value),
        AsyncValue(isLoading: true) => _denganSaringan(const _Kerangka()),
        _ => _Pesan(
            judul: 'Riwayat tidak bisa dibuka',
            isi: 'Hasil yang tersimpan tidak dihapus.',
            tombol: OutlinedButton(
              onPressed: () => ref.invalidate(riwayatProvider),
              child: const Text('Coba lagi'),
            ),
          ),
      },
    );
  }

  Widget _isi(List<Pemeriksaan> semua) {
    if (semua.every((p) => _dihapus.contains(p.id))) {
      return _Pesan(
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
    bool tampil(Pemeriksaan p) =>
        !_dihapus.contains(p.id) &&
        (_kondisi == null || p.kelas == _kondisi) &&
        (_rentang == null || hariKe(p.waktu, kini) <= _rentang!.hari);
    if (!semua.any(tampil)) {
      return _denganSaringan(_Pesan(
        judul: 'Tidak ada hasil untuk saringan ini',
        tombol: TextButton(onPressed: _hapusSaringan, child: const Text('Hapus saringan')),
      ));
    }

    final perHari = <String, List<Pemeriksaan>>{};
    for (final p in semua) {
      perHari.putIfAbsent(formatHari(p.waktu, kini), () => []).add(p);
    }
    final butir = [
      for (final MapEntry(key: hari, value: hasil) in perHari.entries) ...[
        _Lipat(key: ValueKey(hari), tampil: hasil.any(tampil), anak: _JudulHari(hari)),
        for (final p in hasil)
          _Lipat(
            key: ValueKey(p.id),
            tampil: tampil(p),
            anak: _Baris(p, ketuk: () => _buka(p)),
          ),
      ],
    ];
    return _denganSaringan(ListView.builder(
      padding: EdgeInsets.fromLTRB(
          Bentuk.margin, 0, Bentuk.margin, MediaQuery.paddingOf(context).bottom + 24),
      itemCount: butir.length,
      itemBuilder: (_, i) => butir[i],
    ));
  }

  Widget _denganSaringan(Widget isi) => Column(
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
              ],
            ),
          ),
          Expanded(child: isi),
        ],
      );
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
    final warna = aktif ? Warna.diAtasWadahPrimer : Warna.tinta;
    return OutlinedButton.icon(
      onPressed: aktif ? hapus : pilih,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 40),
        tapTargetSize: MaterialTapTargetSize.padded,
        backgroundColor: aktif ? Warna.wadahPrimer : Warna.permukaan,
        foregroundColor: warna,
        side: BorderSide(color: aktif ? Warna.wadahPrimer : Warna.garis),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Bentuk.kecil)),
        textStyle: Theme.of(context)
            .textTheme
            .labelLarge!
            .copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600),
      ),
      iconAlignment: IconAlignment.end,
      icon: Icon(aktif ? Ikon.close : Ikon.expandMore,
          size: 18, color: warna, semanticLabel: aktif ? 'Hapus saringan' : 'Saring'),
      label: Text(terpilih ?? label),
    );
  }
}

/// Lembar berisi [pilihan]: nilai, label, dan warna titiknya bila ada.
Future<T?> _tampilkanPilihan<T>(
        BuildContext context, String judul, List<(T, String, Color?)> pilihan) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Pegangan(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Semantics(
                    header: true, child: Text(judul, style: Theme.of(c).textTheme.titleLarge)),
              ),
              for (final (nilai, label, titik) in pilihan)
                ListTile(
                  onTap: () => Navigator.pop(c, nilai),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  minTileHeight: 56,
                  minLeadingWidth: 0,
                  leading:
                      titik == null ? null : CircleAvatar(radius: 6, backgroundColor: titik),
                  title: Text(label, style: Theme.of(c).textTheme.bodyLarge),
                ),
            ],
          ),
        ),
      ),
    );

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

const double _sisiFoto = 64;
const double _sudutFoto = 10;

class _Baris extends StatelessWidget {
  _Baris(this.hasil, {required this.ketuk}) : super(key: Key('riwayat-${hasil.id}'));

  final Pemeriksaan hasil;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final foto = Image.file(
      hasil.foto,
      width: _sisiFoto,
      height: _sisiFoto,
      cacheWidth: 256,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: Warna.kartuTegas,
        child: SizedBox.square(
            dimension: _sisiFoto, child: Icon(Ikon.eco, color: Warna.tintaLembut)),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: ketuk,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration:
                const BoxDecoration(border: Border(bottom: BorderSide(color: Warna.garis))),
            child: Row(
              spacing: 12,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(_sudutFoto),
                  child: HeroMode(
                    enabled: !MediaQuery.disableAnimationsOf(context),
                    child: Hero(
                      tag: tagFotoRiwayat(hasil.id),
                      // Foto kecil sudah termuat, jadi tidak kosong selama membesar.
                      flightShuttleBuilder: (_, _, _, _, _) => Image(
                          image: foto.image, fit: BoxFit.cover, errorBuilder: foto.errorBuilder),
                      child: foto,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      LabelKondisi(hasil.kelas, hasil.kelas.nama),
                      Text('Pukul ${formatJam(hasil.waktu)}',
                          style: teks.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Text(formatSkor(hasil.skor),
                    semanticsLabel: 'Skor ${formatSkor(hasil.skor)}',
                    style: teks.titleMedium!.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keadaan kosong atau gagal: satu kalimat dan satu tombol.
class _Pesan extends StatelessWidget {
  const _Pesan({this.gambar, required this.judul, this.isi, required this.tombol});

  final String? gambar;
  final String judul;
  final String? isi;
  final Widget tombol;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return ListView(
      padding: EdgeInsets.fromLTRB(28, 96, 28, MediaQuery.paddingOf(context).bottom + 24),
      children: [
        if (gambar case final g?) ...[
          Image.asset(g, height: 64, excludeFromSemantics: true),
          const SizedBox(height: 12),
        ],
        Text(judul, textAlign: TextAlign.center, style: teks.titleLarge),
        if (isi case final s?) ...[
          const SizedBox(height: 6),
          Text(s,
              textAlign: TextAlign.center,
              style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
        ],
        const SizedBox(height: 18),
        tombol,
      ],
    );
  }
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
          Balok(_sisiFoto, _sisiFoto, radius: _sudutFoto),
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
