import 'dart:async';

import 'package:flutter/material.dart';

import '../tema/tema.dart';

/// Balok skeleton (desain 7.4).
class Balok extends StatelessWidget {
  const Balok(this.lebar, this.tinggi, {super.key, this.radius = 6});

  final double lebar;
  final double tinggi;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: lebar,
        height: tinggi,
        decoration: BoxDecoration(
            color: Warna.skeleton, borderRadius: BorderRadius.circular(radius)),
      );
}

/// Menampilkan [anak] hanya bila pemuatan lebih dari 300 ms (desain bagian 4).
/// Sebelum itu tempatnya kosong setinggi [tinggi].
class Tertunda extends StatefulWidget {
  const Tertunda({super.key, required this.tinggi, required this.anak});

  final double tinggi;
  final Widget anak;

  @override
  State<Tertunda> createState() => _TertundaState();
}

class _TertundaState extends State<Tertunda> {
  bool _tampil = false;
  late final Timer _jeda;

  @override
  void initState() {
    super.initState();
    _jeda = Timer(const Duration(milliseconds: 300), () => setState(() => _tampil = true));
  }

  @override
  void dispose() {
    _jeda.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _tampil ? widget.anak : SizedBox(height: widget.tinggi);
}

/// Kilau tipis yang menyapu [child] tiap 1,4 detik. Diam bila "Hapus animasi" aktif.
class Kilau extends StatefulWidget {
  const Kilau({super.key, required this.child, this.radius = Bentuk.kartu});

  final Widget child;
  final double radius;

  @override
  State<Kilau> createState() => _KilauState();
}

class _KilauState extends State<Kilau> with SingleTickerProviderStateMixin {
  late final _gerak =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _gerak.reset() : _gerak.repeat();
  }

  @override
  void dispose() {
    _gerak.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: CustomPaint(foregroundPainter: _Sapuan(_gerak), child: widget.child),
        ),
      );
}

class _Sapuan extends CustomPainter {
  _Sapuan(this.gerak) : super(repaint: gerak);

  final Animation<double> gerak;

  @override
  void paint(Canvas canvas, Size size) {
    if (gerak.value == 0) return;
    final geser = (const Cubic(.4, 0, .3, 1).transform(gerak.value) * 2 - 1) * size.width;
    final kotak = (Offset.zero & size).translate(geser, 0);
    canvas.drawRect(
      kotak,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment(-1, -.17),
          end: Alignment(1, .17),
          colors: Warna.kilau,
          stops: [.3, .5, .7],
        ).createShader(kotak),
    );
  }

  @override
  bool shouldRepaint(_Sapuan lama) => lama.gerak != gerak;
}
