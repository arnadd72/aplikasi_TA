import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Tanda SIPADI: malai padi dan daun pita, tanpa kotak (desain 3.4).
class LogoSipadi extends StatelessWidget {
  const LogoSipadi({super.key, required this.ukuran});

  final double ukuran;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/logo/tanda-sipadi.svg',
        width: ukuran,
        height: ukuran,
        excludeFromSemantics: true,
      );
}

/// Tulisan "sipadi" yang digambar khusus; ukurannya tidak ikut skala teks.
class WordmarkSipadi extends StatelessWidget {
  const WordmarkSipadi({super.key, required this.tinggi});

  final double tinggi;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/logo/tulisan-sipadi.svg',
        width: tinggi * 2888 / 1160,
        height: tinggi,
        semanticsLabel: 'SIPADI',
      );
}
