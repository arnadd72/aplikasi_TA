import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/tema/tema.dart';

const String fotoHeaderBawaan = 'assets/gambar/foto/header-sawah.webp';

/// Foto sawah dengan lapisan putih 78% → 45% → 0% agar teks gelap terbaca
/// (desain 3.4). Bila foto gagal dimuat, memakai gradasi langit.
class HeaderBeranda extends StatelessWidget {
  const HeaderBeranda({super.key, required this.tinggi, this.foto = fotoHeaderBawaan});

  final double tinggi;
  final String foto;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Hanya status bar; bilah navigasi dibiarkan ke sistem (lihat AppBar).
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0x00000000),
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: RepaintBoundary(
        child: SizedBox(
          height: tinggi,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                foto,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.4),
                cacheWidth: (mq.size.width * mq.devicePixelRatio).round(),
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const DecoratedBox(
                  key: Key('langit-cadangan'),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Warna.langitAtas, Warna.langitBawah],
                    ),
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xC7FFFFFF), Color(0x73FFFFFF), Color(0x00FFFFFF)],
                    stops: [0, 0.4, 0.7],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
