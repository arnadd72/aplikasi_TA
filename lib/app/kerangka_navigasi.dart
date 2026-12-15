import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../core/tema/tema.dart';
import 'rute.dart';

const double _tinggiBilah = 72;
const double _tonjolKamera = 20;
const double _ukuranKamera = 64;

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
    // Label tetap muat di bilah 72 dp walau teks sistem diperbesar.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SizedBox(
        height: _tinggiBilah + _tonjolKamera + bawah,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.only(bottom: bawah),
                decoration: const BoxDecoration(
                  color: Warna.permukaan,
                  border: Border(top: BorderSide(color: Warna.garis)),
                ),
                child: SizedBox(
                  key: const Key('navigasi-bawah'),
                  height: _tinggiBilah,
                  child: Row(
                    children: [
                      _butir(0, Symbols.home_rounded, 'Beranda'),
                      _butir(1, Symbols.map_rounded, 'Lahan'),
                      const Expanded(child: SizedBox()),
                      _butir(2, Symbols.history_rounded, 'Riwayat'),
                      _butir(3, Symbols.person_rounded, 'Profil'),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(top: 0, left: 0, right: 0, child: Center(child: _TombolKamera())),
          ],
        ),
      ),
    );
  }

  Widget _butir(int i, IconData ikon, String label) {
    final aktif = i == indeks;
    return Expanded(
      child: Semantics(
        selected: aktif,
        button: true,
        child: InkWell(
          onTap: () => pilih(i),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 30,
                decoration: BoxDecoration(
                  color: aktif ? Warna.wadahPrimer : null,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  ikon,
                  fill: aktif ? 1 : 0,
                  size: 24,
                  color: aktif ? Warna.diAtasWadahPrimer : Warna.tintaLembut,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: aktif ? Warna.tinta : Warna.tintaLembut,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TombolKamera extends StatelessWidget {
  const _TombolKamera();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Periksa daun',
      button: true,
      excludeSemantics: true,
      child: Material(
        color: Warna.tintaPekat,
        shape: const CircleBorder(),
        elevation: 0,
        shadowColor: Colors.transparent,
        child: Ink(
          width: _ukuranKamera,
          height: _ukuranKamera,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Color(0x401B211D), blurRadius: 16, offset: Offset(0, 6)),
            ],
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => context.push(Rute.periksa),
            child: const Icon(Symbols.photo_camera_rounded, color: Warna.diAtasPrimer, size: 28),
          ),
        ),
      ),
    );
  }
}
