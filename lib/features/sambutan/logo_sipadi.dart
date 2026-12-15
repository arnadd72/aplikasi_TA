import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/tema/tema.dart';

/// Logo SIPADI: bulir padi emas dalam bingkai pindai (desain 3.4).
class LogoSipadi extends StatelessWidget {
  const LogoSipadi({super.key, this.ukuran = 30});

  final double ukuran;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/logo/logo-sipadi.svg',
        width: ukuran,
        height: ukuran,
        excludeFromSemantics: true,
      );
}

/// Wordmark "SI" tinta + "PADI" primer, Plus Jakarta Sans 800.
class WordmarkSipadi extends StatelessWidget {
  const WordmarkSipadi({super.key, this.ukuranTeks = 22});

  final double ukuranTeks;

  @override
  Widget build(BuildContext context) {
    final gaya = TextStyle(
      fontFamily: fontSipadi,
      fontSize: ukuranTeks,
      height: 1.2,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
      color: Warna.tinta,
    );
    return Text.rich(
      TextSpan(style: gaya, children: const [
        TextSpan(text: 'SI'),
        TextSpan(text: 'PADI', style: TextStyle(color: Warna.primer)),
      ]),
      semanticsLabel: 'SIPADI',
      // Wordmark adalah logo: ukurannya tetap seperti gambar.
      textScaler: TextScaler.noScaling,
    );
  }
}
