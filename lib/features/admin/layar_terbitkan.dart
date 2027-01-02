import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import '../panduan/draf_panduan.dart';
import '../panduan/layar_detail_penyakit.dart' show isiDetailPenyakit;
import '../panduan/panduan.dart';
import '../panduan/sinkron.dart';
import 'data_admin.dart';
import 'drive.dart';
import 'kerangka_admin.dart';
import 'layanan_admin.dart';
import 'layar_dasbor.dart' show FotoAdmin, waktuAdmin;
import 'penerbitan.dart';

/// A04 Pratinjau dan publikasi. Mengembalikan true bila terbit.
///
/// Dengan [dipulihkanDari], isinya versi lama yang akan terbit sebagai versi baru.
class LayarTerbitkan extends ConsumerStatefulWidget {
  const LayarTerbitkan(
      {super.key, required this.draf, required this.terbit, this.dipulihkanDari});

  final DrafPanduan draf;

  /// Yang sekarang dilihat petani.
  final PanduanTerbit terbit;
  final int? dipulihkanDari;

  @override
  ConsumerState<LayarTerbitkan> createState() => _LayarTerbitkanState();
}

class _LayarTerbitkanState extends ConsumerState<LayarTerbitkan> {
  late final _upaya = Penerbitan(
    layanan: ref.read(layananAdminProvider)!,
    penyimpan: ref.read(penyimpanGambarProvider),
    sumber: ref.read(sumberKontenProvider)!,
    folder: ref.read(folderPanduanProvider),
    draf: widget.draf,
    versiDasar: widget.terbit.versi,
    dipulihkanDari: widget.dipulihkanDari,
  );
  late final List<String> _perubahan =
      widget.draf.perubahan(salinDraf(widget.terbit.isi, widget.terbit.kelas));
  final _gulir = ScrollController();

  (TahapTerbit, int, int)? _tahap;
  final _jumlah = <TahapTerbit, int>{};
  bool _berjalan = false;
  Object? _galat;
  PanduanTerbit? _hasil;

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  Future<void> _terbitkan() async {
    setState(() {
      _berjalan = true;
      _galat = null;
      _tahap = null;
      _jumlah.clear();
    });
    try {
      final hasil = await _upaya.jalankan((t, n, m) {
        if (!mounted) return;
        setState(() {
          _tahap = (t, n, m);
          _jumlah[t] = m;
        });
        _keBawah();
      });
      if (!mounted) return;
      setState(() => _hasil = hasil);
      ref
        ..invalidate(dasborProvider)
        ..invalidate(arsipProvider)
        ..invalidate(aktivitasProvider);
      // HP admin juga dipakai sebagai petani; pasang versi barunya sekarang.
      ref.read(kontenProvider.notifier).segarkan();
    } catch (e) {
      debugPrint('Panduan gagal diterbitkan: $e');
      if (!mounted) return;
      setState(() => _galat = e);
      if (e is HakDicabut) ref.read(aksesAdminProvider.notifier).periksa();
      // Draf dan versi terbit di dasbor bisa sudah berubah.
      ref.invalidate(dasborProvider);
    } finally {
      if (mounted) setState(() => _berjalan = false);
      _keBawah();
    }
  }

  void _keBawah() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_gulir.hasClients) _gulir.jumpTo(_gulir.position.maxScrollExtent);
      });

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final p = Panduan.dariJson(widget.draf.keJson(),
        versi: widget.terbit.versi, terbit: _hasil?.terbit ?? ref.read(jamProvider)());
    final pulihkan = widget.dipulihkanDari;
    final versiBaru = widget.terbit.versi + 1;
    return PopScope(
      canPop: !_berjalan && _hasil == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _hasil != null) Navigator.pop(context, true);
      },
      child: KerangkaAdmin(
        key: const Key('layar-terbitkan'),
        judul: pulihkan == null ? 'Pratinjau' : 'Pulihkan versi $pulihkan',
        awalan: IconButton(
          onPressed: _berjalan ? null : () => Navigator.maybePop(context),
          tooltip: 'Kembali',
          icon: const Icon(Ikon.arrowBack),
        ),
        isi: SingleChildScrollView(
          key: const Key('gulir-terbitkan'),
          controller: _gulir,
          padding: const EdgeInsets.fromLTRB(Bentuk.margin, 8, Bentuk.margin, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Pratinjau untuk petani',
                  style: teks.labelMedium!.copyWith(fontSize: 14, color: Warna.tintaLembut)),
              const SizedBox(height: 6),
              BingkaiPratinjau(p),
              const SizedBox(height: 12),
              KartuAdmin(
                anak: Text.rich(
                  TextSpan(children: [
                    const TextSpan(
                        text: 'Diubah: ', style: TextStyle(fontWeight: FontWeight.w700)),
                    TextSpan(
                        text: _perubahan.isEmpty
                            ? 'belum ada yang berbeda dari versi terbit.'
                            : '${_perubahan.join(', ')}.'),
                  ]),
                  style: teks.bodyMedium,
                ),
              ),
              if (_tahap != null) ...[
                const SizedBox(height: 12),
                KartuAdmin(anak: _langkah(teks, versiBaru)),
              ],
              if (_galat case final e?) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child:
                      Pita(ikon: Ikon.error, teks: sebabGagal(e), warna: WarnaKondisi.galat),
                ),
              ],
              if (_hasil case final h?) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Pita(
                      ikon: Ikon.checkCircle,
                      teks: 'Versi ${h.versi} terbit · ${waktuAdmin(h.terbit)}',
                      warna: WarnaKondisi.daunSehat),
                ),
              ],
            ],
          ),
        ),
        bilah: BilahAksi(
          anak: _hasil != null
              ? [
                  FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Selesai')),
                ]
              : [
                  OutlinedButton(
                      onPressed: _berjalan ? null : () => Navigator.maybePop(context),
                      child: Text(pulihkan == null ? 'Kembali mengedit' : 'Batal',
                          textAlign: TextAlign.center)),
                  FilledButton(
                    // Setelah admin lain menerbitkan, draf harus dibuka ulang dulu.
                    onPressed: _berjalan || _perubahan.isEmpty || _galat is VersiBerubah
                        ? null
                        : _terbitkan,
                    child: Text(_berjalan
                        ? 'Menerbitkan…'
                        : _galat != null
                            ? 'Coba lagi'
                            : pulihkan == null
                                ? 'Publikasikan'
                                : 'Terbitkan versi $versiBaru'),
                  ),
                ],
        ),
      ),
    );
  }

  Widget _langkah(TextTheme teks, int versiBaru) {
    final (tahap, n, m) = _tahap!;
    Widget baris(TahapTerbit t, String label) {
      final lewat = t.index < tahap.index || _hasil != null;
      final kini = t == tahap && _hasil == null;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          SizedBox.square(
            dimension: 22,
            child: lewat
                ? const Icon(Ikon.checkCircle, size: 20, color: Warna.primer)
                : kini && _berjalan
                    ? const Padding(
                        padding: EdgeInsets.all(2),
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Icon(kini ? Ikon.error : Ikon.moreHoriz,
                        size: 20, color: kini ? Warna.galat : Warna.tintaLembut),
          ),
          Expanded(
            child: Text(label,
                style: teks.bodyMedium!
                    .copyWith(color: lewat || kini ? Warna.tinta : Warna.tintaLembut)),
          ),
        ],
      );
    }

    final unggahan = _jumlah[TahapTerbit.unggah] ?? 0;
    final diperiksa = _jumlah[TahapTerbit.periksa] ?? 0;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (unggahan > 0)
            baris(TahapTerbit.unggah,
                'Mengunggah gambar ${tahap == TahapTerbit.unggah ? n : unggahan}/$unggahan'),
          if (unggahan > 0 || diperiksa > 0)
            baris(TahapTerbit.periksa,
                'Memeriksa akses gambar${tahap == TahapTerbit.periksa ? ' $n/$m' : ''}'),
          baris(TahapTerbit.terbit, 'Menerbitkan versi $versiBaru'),
        ],
      ),
    );
  }
}

/// Isi yang dilihat petani di Info penyakit, di dalam bingkai.
class BingkaiPratinjau extends StatelessWidget {
  const BingkaiPratinjau(this.panduan, {super.key});

  final Panduan panduan;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final pudar = teks.labelSmall!.copyWith(color: Warna.tintaLembut);
    return Container(
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: Warna.pegangan, width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        decoration: BoxDecoration(
            color: Warna.permukaan, borderRadius: BorderRadius.circular(20)),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                  height: 160,
                  child: FotoAdmin(panduan.sampul,
                      label: 'Contoh foto ${panduan.kelas.nama}', penuh: true)),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Di daftar Info penyakit', style: pudar),
                    Text(panduan.ciri, style: teks.bodyMedium),
                    const Divider(height: 25, color: Warna.garis),
                    ...isiDetailPenyakit(teks, panduan),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }
}
