import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/tema/tema.dart';
import '../sambutan/logo_sipadi.dart';
import 'malai.dart';

const double _akhirAdegan = 2100;

/// Ayunan malai dan kabut masih berlanjut sebentar bila data belum siap.
const double _panjangAdegan = 2600;

/// Splash 2,1 detik (desain bagian 6). Data dibuka selama adegan berjalan;
/// satu ketukan melewatinya, dan "Hapus animasi" meniadakannya.
class LayarPembuka extends StatefulWidget {
  const LayarPembuka({super.key, required this.aplikasi, this.mulai});

  final Future<Widget> aplikasi;

  /// Adegan menunggu ini bila diisi, supaya awalnya tidak habis
  /// selagi HP masih menyiapkan frame pertama.
  final Future<void>? mulai;

  @override
  State<LayarPembuka> createState() => _LayarPembukaState();
}

class _LayarPembukaState extends State<LayarPembuka> with TickerProviderStateMixin {
  late final _adegan = AnimationController(
      vsync: this, duration: Duration(milliseconds: _panjangAdegan.round()));
  late final _keluar = AnimationController(vsync: this, duration: Gerak.sedang);
  final _kunciAplikasi = GlobalKey();

  Widget? _aplikasi;
  Rect? _logo;
  bool _lewati = false;
  bool _pergi = false;
  bool _selesai =
      WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;

  @override
  void initState() {
    super.initState();
    if (!_selesai) {
      _adegan.addListener(_cobaKeluar);
      if (widget.mulai case final mulai?) {
        mulai.then((_) {
          if (mounted) _adegan.forward();
        });
      } else {
        _adegan.forward();
      }
    }
    widget.aplikasi.then((app) {
      if (!mounted) return;
      setState(() => _aplikasi = app);
      // Setelah aplikasi ditata, supaya letak logonya bisa dibaca.
      WidgetsBinding.instance.addPostFrameCallback((_) => _cobaKeluar());
    });
  }

  @override
  void dispose() {
    _adegan.dispose();
    _keluar.dispose();
    super.dispose();
  }

  Future<void> _cobaKeluar() async {
    final waktunya = _lewati || _adegan.value * _panjangAdegan >= _akhirAdegan;
    if (_pergi || _selesai || !waktunya || _kunciAplikasi.currentContext == null) return;
    setState(() {
      _pergi = true;
      _logo = _cariLogo();
    });
    await _keluar.forward();
    if (mounted) setState(() => _selesai = true);
  }

  /// Letak logo di layar pertama, tujuan malai saat adegan keluar.
  Rect? _cariLogo() {
    Rect? hasil;
    void cari(Element e) {
      if (hasil != null) return;
      if (e.widget is LogoSipadi) {
        final kotak = e.renderObject as RenderBox?;
        if (kotak != null && kotak.hasSize) {
          hasil = kotak.localToGlobal(Offset.zero) & kotak.size;
        }
        return;
      }
      e.visitChildren(cari);
    }

    (_kunciAplikasi.currentContext as Element?)?.visitChildren(cari);
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_aplikasi case final app?)
            ExcludeSemantics(
              key: const Key('aplikasi'),
              excluding: !_selesai,
              child: KeyedSubtree(key: _kunciAplikasi, child: app),
            )
          else
            const ColoredBox(key: Key('tunggu'), color: WarnaPembuka.malam),
          if (!_selesai)
            AnnotatedRegion<SystemUiOverlayStyle>(
              key: const Key('adegan-pembuka'),
              value: _gayaSistem(_pergi ? Brightness.dark : Brightness.light),
              child: Semantics(
                label: 'SIPADI',
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    _lewati = true;
                    _cobaKeluar();
                  },
                  child: RepaintBoundary(
                    child: _Adegan(adegan: _adegan, keluar: _keluar, logo: _logo),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

SystemUiOverlayStyle _gayaSistem(Brightness ikon) => SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: ikon,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: ikon,
      systemNavigationBarContrastEnforced: false,
    );

class _Adegan extends StatelessWidget {
  const _Adegan({required this.adegan, required this.keluar, required this.logo});

  final Animation<double> adegan;
  final Animation<double> keluar;
  final Rect? logo;

  @override
  Widget build(BuildContext context) {
    double t() => adegan.value * _panjangAdegan;

    Widget foto(String nama, {double alfa = 1}) => Image.asset(
          'assets/gambar/splash/$nama.webp',
          fit: BoxFit.fill,
          opacity: AlwaysStoppedAnimation(alfa),
          excludeFromSemantics: true,
          gaplessPlayback: true,
        );
    Widget gerak(Widget anak, Matrix4 Function(double t) ubah, {Alignment pusat = Alignment.center}) =>
        AnimatedBuilder(
          animation: adegan,
          child: anak,
          builder: (_, anak) => Transform(transform: ubah(t()), alignment: pusat, child: anak),
        );

    return LayoutBuilder(builder: (context, batas) {
      final w = batas.maxWidth, h = batas.maxHeight;
      // Mockup selebar 360; sawah menempel di dasar layar, logo di tengah.
      final k = w / 360;
      final kl = math.min(k, h / 640);
      final asal = Offset((w - 360 * kl) / 2, (h - 760 * kl) * .45);
      double dasar(double y) => h - (760 - y) * k;
      Matrix4 kabut(double t, double dari) =>
          Matrix4.translationValues(dari * k * (1 - langkah(t, 0, 5200, const Cubic(.2, .6, .3, 1))), 0, 0);

      return Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          FadeTransition(
            opacity: ReverseAnimation(CurvedAnimation(parent: keluar, curve: Easing.standard)),
            child: Stack(
              children: [
                const Positioned.fill(child: ColoredBox(color: WarnaPembuka.malam)),
                Positioned.fill(
                  child: gerak(
                    foto('langit'),
                    (t) => Matrix4.translationValues(0, -14 * k * (1 - langkah(t, 0, 2100, kurvaKeluar)), 0),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: dasar(390.33),
                  width: w,
                  height: 369.67 * k,
                  child: gerak(foto('sawah'), pusat: Alignment.bottomCenter, (t) {
                    final sisa = 1 - langkah(t, 0, 2100, kurvaKeluar);
                    final s = 1 + .09 * sisa;
                    return Matrix4.translationValues(0, 26 * k * sisa, 0)..scaleByDouble(s, s, 1, 1);
                  }),
                ),
                Positioned(
                  left: -90 * k,
                  top: dasar(432),
                  width: 470 * k,
                  height: 92 * k,
                  child: gerak(foto('kabut', alfa: .8), (t) => kabut(t, -46)),
                ),
                Positioned(
                  left: 40 * k,
                  top: dasar(462),
                  width: 430 * k,
                  height: 74 * k,
                  child: gerak(foto('kabut', alfa: .55), (t) => kabut(t, 38)),
                ),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: adegan,
                    builder: (_, _) => ColoredBox(
                      color: WarnaPembuka.malam.withValues(
                          alpha: 1 - langkah(t(), 0, 1500, const Cubic(.33, 0, .2, 1))),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(painter: _PelukisTulisan(adegan, asal, kl)),
                ),
              ],
            ),
          ),
          FadeTransition(
            // Logo asli di header menggantikan malai di ujung perjalanan.
            opacity: ReverseAnimation(CurvedAnimation(parent: keluar, curve: const Interval(.7, 1))),
            child: CustomPaint(painter: _PelukisMalai(adegan, keluar, asal, kl, logo)),
          ),
        ],
      );
    });
  }
}

class _PelukisTulisan extends CustomPainter {
  _PelukisTulisan(this.adegan, this.asal, this.skala) : super(repaint: adegan);

  final Animation<double> adegan;
  final Offset asal;
  final double skala;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(asal.dx, asal.dy);
    canvas.scale(skala);
    gambarTulisan(canvas, adegan.value * _panjangAdegan);
  }

  @override
  bool shouldRepaint(_PelukisTulisan lama) => lama.asal != asal || lama.skala != skala;
}

class _PelukisMalai extends CustomPainter {
  _PelukisMalai(this.adegan, this.keluar, this.asal, this.skala, this.logo)
      : super(repaint: Listenable.merge([adegan, keluar]));

  final Animation<double> adegan;
  final Animation<double> keluar;
  final Offset asal;
  final double skala;
  final Rect? logo;

  @override
  void paint(Canvas canvas, Size size) {
    var letak = asal + letakMalai * skala;
    var s = skalaMalai * skala;
    if (logo case final l?) {
      final p = Easing.emphasizedDecelerate.transform(keluar.value);
      final sLogo = l.width / kotakTanda.width;
      letak = Offset.lerp(letak, l.topLeft - kotakTanda.topLeft * sLogo, p)!;
      s += (sLogo - s) * p;
    }
    canvas.translate(letak.dx, letak.dy);
    canvas.scale(s);
    gambarMalai(canvas, adegan.value * _panjangAdegan);
  }

  @override
  bool shouldRepaint(_PelukisMalai lama) =>
      lama.asal != asal || lama.skala != skala || lama.logo != logo;
}
