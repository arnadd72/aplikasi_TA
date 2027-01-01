import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/ikon.dart';
import '../tema/tema.dart';

/// Layar berkepala foto dengan bidang putih bersudut 28 yang naik menutupinya
/// (desain S05 dan S16). Setelah digulir, [judul] pindah ke bilah atas.
class KerangkaFoto extends StatelessWidget {
  const KerangkaFoto({
    super.key,
    required this.foto,
    required this.judul,
    required this.anak,
    this.labelFoto,
    this.tagHero,
    this.bisaDiperbesar = true,
    this.aksi,
    this.bilah,
  });

  final ImageProvider foto;
  final String judul;
  final List<Widget> anak;
  final String? labelFoto;
  final Object? tagHero;
  final bool bisaDiperbesar;

  /// Tombol di ujung kanan bilah atas, tetap ada setelah digulir.
  final Widget? aksi;

  /// Tombol yang menempel di bawah layar, biasanya [BilahAksi].
  final Widget? bilah;

  static const double _tinggi = 280;
  static const double _tutup = 28;

  @override
  Widget build(BuildContext context) {
    final atas = MediaQuery.paddingOf(context).top;
    return Scaffold(
      bottomNavigationBar: bilah,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            automaticallyImplyLeading: false,
            expandedHeight: _tinggi - atas,
            backgroundColor: Warna.permukaan,
            surfaceTintColor: Warna.permukaan,
            flexibleSpace: LayoutBuilder(builder: (context, b) {
              final tergulir =
                  ((_tinggi - b.maxHeight) / (_tinggi - atas - kToolbarHeight)).clamp(0.0, 1.0);
              final judulTampil = ((tergulir - .8) / .2).clamp(0.0, 1.0);
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: const Color(0x00000000),
                  statusBarIconBrightness: tergulir > .8 ? Brightness.dark : Brightness.light,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Opacity(opacity: 1 - judulTampil, child: _gambar(context)),
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: -1,
                      height: _tutup + 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Warna.permukaan,
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(Bentuk.lembar)),
                        ),
                      ),
                    ),
                    Positioned(
                      top: atas,
                      left: 14,
                      right: 14,
                      height: kToolbarHeight,
                      child: Row(
                        children: [
                          TombolBulat(
                            ikon: Ikon.arrowBack,
                            label: 'Kembali',
                            ketuk: () => Navigator.maybePop(context),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: judulTampil == 0
                                ? const SizedBox()
                                : ExcludeSemantics(
                                    child: Opacity(
                                      opacity: judulTampil,
                                      child: Text(judul,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.titleLarge),
                                    ),
                                  ),
                          ),
                          if (bisaDiperbesar && judulTampil == 0)
                            TombolBulat(
                              ikon: Ikon.zoomOutMap,
                              label: 'Perbesar foto',
                              ketuk: () => perbesarFoto(context, foto, labelFoto),
                            ),
                          if (aksi case final a?) ...[const SizedBox(width: 8), a],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Bentuk.margin, 0, Bentuk.margin, 32),
            sliver: SliverList.list(children: anak),
          ),
        ],
      ),
    );
  }

  Widget _gambar(BuildContext context) {
    Widget g = Image(
      image: foto,
      fit: BoxFit.cover,
      semanticLabel: labelFoto,
      errorBuilder: (_, _, _) => const ColoredBox(color: Warna.kartuTegas),
    );
    if (tagHero != null) {
      g = HeroMode(
        enabled: !MediaQuery.disableAnimationsOf(context),
        child: Hero(tag: tagHero!, child: g),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        g,
        // Status bar tetap terbaca di atas foto yang terang.
        const Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: 96,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: Warna.gelapFoto,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Foto satu layar penuh yang bisa dicubit untuk memperbesar.
void perbesarFoto(BuildContext context, ImageProvider foto, String? label) {
  Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (c) => Scaffold(
      backgroundColor: Warna.tintaPekat,
      body: Stack(
        fit: StackFit.expand,
        children: [
          InteractiveViewer(
            maxScale: 5,
            child: Image(image: foto, fit: BoxFit.contain, semanticLabel: label),
          ),
          Positioned(
            top: MediaQuery.paddingOf(c).top + 4,
            left: 14,
            child:
                TombolBulat(ikon: Ikon.close, label: 'Tutup', ketuk: () => Navigator.pop(c)),
          ),
        ],
      ),
    ),
  ));
}

/// Tombol ikon putih 48 dp di atas foto.
class TombolBulat extends StatelessWidget {
  const TombolBulat({super.key, required this.ikon, required this.label, required this.ketuk});

  final IconData ikon;
  final String label;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: ketuk,
        tooltip: label,
        icon: Icon(ikon),
        style: IconButton.styleFrom(
          fixedSize: const Size.square(48),
          backgroundColor: Warna.permukaan,
          foregroundColor: Warna.tinta,
        ),
      );
}

/// Bilah tombol di bawah layar. Bertumpuk pada teks besar supaya tidak terpotong.
class BilahAksi extends StatelessWidget {
  const BilahAksi({super.key, required this.anak, this.keterangan, this.tumpuk = false});

  /// Dari sekunder ke utama.
  final List<Widget> anak;

  /// Di atas tombol, misalnya pesan gagal menyimpan.
  final Widget? keterangan;

  /// Selalu bertumpuk, bukan hanya pada teks besar.
  final bool tumpuk;

  @override
  Widget build(BuildContext context) {
    final tumpuk = this.tumpuk || MediaQuery.textScalerOf(context).scale(1) > 1.15;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Warna.permukaan,
        border: Border(top: BorderSide(color: Warna.garis)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              ?keterangan,
              if (tumpuk)
                ...anak.reversed
              else
                Row(spacing: 10, children: [
                  // Tombol utama lebih lebar, supaya labelnya tetap satu baris.
                  for (final a in anak) Expanded(flex: a == anak.last ? 3 : 2, child: a),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keterangan berwarna dengan ikon di kiri.
class Pita extends StatelessWidget {
  const Pita({super.key, required this.ikon, required this.teks, required this.warna});

  final IconData ikon;
  final String teks;
  final WarnaPasangan warna;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
            color: warna.wadah, borderRadius: BorderRadius.circular(Bentuk.sedang)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Icon(ikon, size: 20, color: warna.teks),
            Expanded(
              child: Text(teks,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(fontSize: 14, color: warna.teks)),
            ),
          ],
        ),
      );
}

/// Pegangan di puncak lembar bawah.
class Pegangan extends StatelessWidget {
  const Pegangan({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 36,
          height: 4,
          margin: const EdgeInsets.only(top: 10, bottom: 16),
          decoration:
              BoxDecoration(color: Warna.pegangan, borderRadius: BorderRadius.circular(2)),
        ),
      );
}
