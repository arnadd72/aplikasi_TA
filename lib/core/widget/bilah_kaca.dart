import 'dart:ui';

import 'package:flutter/material.dart';

import '../tema/tema.dart';

/// Bilah kaca cair bersudut penuh (desain 3.3). Isi di belakangnya diburamkan
/// tipis dan warnanya dikuatkan. Saat kontras tinggi aktif: putih 94% tanpa buram.
class BilahKaca extends StatelessWidget {
  const BilahKaca({super.key, required this.tinggi, required this.child});

  final double tinggi;
  final Widget child;

  static final _buram = ImageFilter.compose(
    outer: _jenuhkan(1.8),
    inner: ImageFilter.blur(sigmaX: 7, sigmaY: 7, tileMode: TileMode.clamp),
  );

  @override
  Widget build(BuildContext context) {
    final polos = MediaQuery.highContrastOf(context);
    final isi = CustomPaint(
      painter: polos ? null : const _Kilap(),
      child: Material(
        type: MaterialType.transparency,
        child: SizedBox(height: tinggi, child: child),
      ),
    );
    return CustomPaint(
      painter: const _BayanganLuar(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tinggi / 2),
        child: polos
            ? ColoredBox(color: Warna.putihLayang, child: isi)
            : BackdropFilter(filter: _buram, child: isi),
      ),
    );
  }
}

/// Matriks `saturate()` CSS.
ColorFilter _jenuhkan(double s) {
  const r = .213, g = .715, b = .072;
  return ColorFilter.matrix([
    r + (1 - r) * s, g - g * s, b - b * s, 0, 0, //
    r - r * s, g + (1 - g) * s, b - b * s, 0, 0, //
    r - r * s, g - g * s, b + (1 - b) * s, 0, 0, //
    0, 0, 0, 1, 0,
  ]);
}

RRect _kapsul(Size s) => RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.height / 2));

/// Bayangan dan garis tepi hanya di luar bilah, supaya kacanya tetap bening.
class _BayanganLuar extends CustomPainter {
  const _BayanganLuar();

  @override
  void paint(Canvas canvas, Size size) {
    final k = _kapsul(size);
    canvas.save();
    canvas.clipPath(Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(k.outerRect.inflate(48))
      ..addRRect(k));
    canvas.drawRRect(
        k.shift(const Offset(0, 8)),
        Paint()
          ..color = Warna.bayanganKaca
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11));
    canvas.drawRRect(k.inflate(1), Paint()..color = Warna.tepiKaca);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BayanganLuar lama) => false;
}

/// Lapisan putih bergradasi dengan garis kilap di tepi dalam.
class _Kilap extends CustomPainter {
  const _Kilap();

  @override
  void paint(Canvas canvas, Size size) {
    final k = _kapsul(size);
    canvas.drawRRect(
        k,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: Warna.kaca,
            stops: [0, .55, 1],
          ).createShader(k.outerRect));

    void dalam(Offset geser, double sigma, double alfa) => canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(k.outerRect.inflate(30))
          ..addRRect(k.shift(geser)),
        Paint()
          ..color = Warna.permukaan.withValues(alpha: alfa)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma));
    dalam(Offset.zero, 5, .55);
    dalam(const Offset(0, 1), .5, 1);
    dalam(const Offset(0, -1), .5, .8);
  }

  @override
  bool shouldRepaint(_Kilap lama) => false;
}
