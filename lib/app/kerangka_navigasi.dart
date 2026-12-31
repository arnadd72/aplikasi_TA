import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:go_router/go_router.dart';

import '../core/tema/ikon.dart';
import '../core/tema/tema.dart';
import '../core/widget/bilah_kaca.dart';
import 'rute.dart';

const double _tinggiBilah = 56;
const double _jarakBilah = 12;
const double _ukuranKamera = 48;

/// Layar akar dengan navigasi bawah lima slot (desain bagian 4 dan 5).
class KerangkaNavigasi extends StatelessWidget {
  const KerangkaNavigasi({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Kembali dari tab lain membuka Beranda; dari Beranda menutup aplikasi.
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        extendBody: true,
        // Navigator cabang yang baru dibuat melapor "tidak bisa mundur" setelah
        // PopScope, sehingga Android 16+ (predictive back) menutup aplikasi.
        // Di tab selain Beranda, kerangka inilah yang menangani Kembali.
        body: NotificationListener<NavigationNotification>(
          onNotification: (n) {
            if (n.canHandlePop || shell.currentIndex == 0) return false;
            const NavigationNotification(canHandlePop: true).dispatch(context);
            return true;
          },
          child: shell,
        ),
        bottomNavigationBar: _NavigasiBawah(
          indeks: shell.currentIndex,
          pilih: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      ),
    );
  }
}

/// Menumpuk cabang dan memudarkan cabang aktif (fade-through, tanpa geser).
class WadahCabang extends StatefulWidget {
  const WadahCabang({super.key, required this.indeks, required this.anak});

  final int indeks;
  final List<Widget> anak;

  @override
  State<WadahCabang> createState() => _WadahCabangState();
}

class _WadahCabangState extends State<WadahCabang> {
  /// Cabang yang masih memudar keluar dan belum boleh disembunyikan.
  final Set<int> _keluar = {};

  @override
  void didUpdateWidget(WadahCabang lama) {
    super.didUpdateWidget(lama);
    if (lama.indeks != widget.indeks) _keluar.add(lama.indeks);
  }

  @override
  Widget build(BuildContext context) {
    final durasi = Gerak.crossfade(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.anak.length; i++)
          Offstage(
            offstage: i != widget.indeks && !_keluar.contains(i),
            child: IgnorePointer(
              ignoring: i != widget.indeks,
              // TickerMode di dalam agar animasi pudar keluar tetap berjalan.
              child: AnimatedOpacity(
                opacity: i == widget.indeks ? 1 : 0,
                duration: durasi,
                curve: Easing.standard,
                onEnd: () => setState(() => _keluar.remove(i)),
                child: TickerMode(enabled: i == widget.indeks, child: widget.anak[i]),
              ),
            ),
          ),
      ],
    );
  }
}

class _NavigasiBawah extends StatelessWidget {
  const _NavigasiBawah({required this.indeks, required this.pilih});

  final int indeks;
  final ValueChanged<int> pilih;

  @override
  Widget build(BuildContext context) {
    final bawah = MediaQuery.paddingOf(context).bottom;
    // Label tetap muat di bilah 56 dp walau teks sistem diperbesar.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Padding(
        padding: EdgeInsets.fromLTRB(_jarakBilah, 0, _jarakBilah, _jarakBilah + bawah),
        child: BilahKaca(
          key: const Key('navigasi-bawah'),
          tinggi: _tinggiBilah,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                _butir(0, Ikon.home, 'Beranda'),
                _butir(1, Ikon.map, 'Lahan'),
                const Expanded(child: Center(child: _TombolKamera())),
                _butir(2, Ikon.history, 'Riwayat'),
                _butir(3, Ikon.person, 'Profil'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _butir(int i, IconData ikon, String label) => Expanded(
        child: _Butir(ikon: ikon, label: label, aktif: i == indeks, ketuk: () => pilih(i)),
      );
}

class _Butir extends StatelessWidget {
  const _Butir({required this.ikon, required this.label, required this.aktif, required this.ketuk});

  final IconData ikon;
  final String label;
  final bool aktif;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: aktif,
      button: true,
      child: InkResponse(
        onTap: ketuk,
        radius: 32,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ikon berubah dari garis ke terisi, kapsulnya melebar dari tengah.
            TweenAnimationBuilder<double>(
              tween: Tween(end: aktif ? 1 : 0),
              duration: const Duration(milliseconds: 250),
              curve: Easing.emphasizedDecelerate,
              builder: (_, p, _) => SizedBox(
                width: 48,
                height: 26,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.scale(
                      scaleX: .3 + .7 * p,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Warna.wadahPrimer.withValues(alpha: p),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                    Icon(
                      ikon,
                      fill: p,
                      size: 22,
                      color: Color.lerp(Warna.tintaKaca, Warna.diAtasWadahPrimer, p),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontWeight: FontWeight.w600,
                color: aktif ? Warna.tinta : Warna.tintaKaca,
                shadows: const [Shadow(color: Warna.permukaan, blurRadius: 5)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol kamera yang mengecil ke 0,88 saat ditekan dan kembali dengan pegas
/// tanpa memantul (desain 7.8).
class _TombolKamera extends StatefulWidget {
  const _TombolKamera();

  @override
  State<_TombolKamera> createState() => _TombolKameraState();
}

class _TombolKameraState extends State<_TombolKamera> with SingleTickerProviderStateMixin {
  late final _skala = AnimationController.unbounded(vsync: this, value: 1);
  static final _pegas =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 600, ratio: 1);

  void _ke(double tujuan) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _skala.animateWith(SpringSimulation(_pegas, _skala.value, tujuan, _skala.velocity));
  }

  @override
  void dispose() {
    _skala.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Periksa daun',
      button: true,
      excludeSemantics: true,
      child: ScaleTransition(
        scale: _skala,
        child: Ink(
          key: const Key('tombol-kamera'),
          width: _ukuranKamera,
          height: _ukuranKamera,
          decoration: const BoxDecoration(
            color: Warna.primer,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Warna.bayanganKamera, blurRadius: 8, offset: Offset(0, 3)),
            ],
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onHighlightChanged: (tekan) => _ke(tekan ? .88 : 1),
            onTap: () => context.push(Rute.periksa),
            child: const Icon(Ikon.photoCamera,
                fill: 1, color: Warna.diAtasPrimer, size: 24),
          ),
        ),
      ),
    );
  }
}
