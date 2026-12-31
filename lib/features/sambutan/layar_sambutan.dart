import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/gambar/jalur_svg.dart';
import '../../core/tema/tema.dart';
import '../beranda/header_beranda.dart';
import '../profil/profil.dart';
import 'logo_sipadi.dart';

/// S00 Sambutan: hanya saat instalasi pertama, bisa dilewati (PRD P01).
class LayarSambutan extends ConsumerStatefulWidget {
  const LayarSambutan({super.key});

  @override
  ConsumerState<LayarSambutan> createState() => _LayarSambutanState();
}

class _LayarSambutanState extends ConsumerState<LayarSambutan> {
  final _nama = TextEditingController();
  bool _menyimpan = false;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _selesai({required bool pakaiNama}) async {
    setState(() => _menyimpan = true);
    try {
      await ref
          .read(profilProvider.notifier)
          .selesaikanSambutan(nama: pakaiNama ? _nama.text : null);
      if (mounted) context.go(Rute.beranda);
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final atasStatus = MediaQuery.paddingOf(context).top;
    final geser = math.max(0.0, atasStatus - 24);
    // Keyboard terbuka: lembar naik ke bawah status bar agar bidang nama muat
    // di HP pendek (360 × 640), termasuk pada teks 200%.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, batas) {
          final h = batas.maxHeight;
          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: HeaderBeranda(tinggi: h * 0.54),
              ),
              Positioned(
                top: 56 + geser,
                left: 0,
                right: 0,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LogoSipadi(ukuran: 58),
                    SizedBox(width: 8),
                    WordmarkSipadi(tinggi: 50),
                  ],
                ),
              ),
              Positioned(
                top: keyboard ? atasStatus : h * 0.46 - 67,
                left: 0,
                right: 0,
                height: 40,
                child: const CustomPaint(painter: _Gelombang()),
              ),
              Positioned(
                // Naik 1 dp ke gelombang agar tidak ada garis di antaranya.
                top: keyboard ? atasStatus + 39 : h * 0.46 - 28,
                left: 0,
                right: 0,
                bottom: 0,
                child: ColoredBox(
                  color: Warna.permukaan,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daun sehat, panen selamat.',
                                style: teks.headlineSmall!.copyWith(
                                  height: 1.25,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Foto daun padi Anda, lihat dugaan penyakit dan cara menanganinya. Bisa tanpa sinyal.',
                                style: teks.bodyLarge!.copyWith(
                                  height: 1.55,
                                  color: Warna.tintaLembut,
                                ),
                              ),
                              const SizedBox(height: 22),
                              // Label terlihat digabung dengan bidang agar dibacakan TalkBack.
                              MergeSemantics(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text.rich(
                                      TextSpan(
                                        text: 'Nama panggilan ',
                                        children: [
                                          TextSpan(
                                            text: '(opsional)',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: Warna.tintaLembut,
                                            ),
                                          ),
                                        ],
                                      ),
                                      style: teks.labelLarge!.copyWith(
                                        fontSize: 14,
                                        height: 1.25,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _nama,
                                      enabled: !_menyimpan,
                                      maxLength: panjangNamaMaks,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      textInputAction: TextInputAction.done,
                                      style: teks.bodyLarge,
                                      decoration: const InputDecoration(
                                        hintText: 'Contoh: Darto',
                                        counterText: '',
                                      ),
                                      onSubmitted: (_) =>
                                          _selesai(pakaiNama: true),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SafeArea(
                        top: false,
                        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FilledButton(
                              onPressed: _menyimpan
                                  ? null
                                  : () => _selesai(pakaiNama: true),
                              child: const Text('Mulai'),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: _menyimpan
                                  ? null
                                  : () => _selesai(pakaiNama: false),
                              child: const Text('Lewati'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Batas foto dan bidang putih: gelombang dua lapis seperti pematang sawah.
class _Gelombang extends CustomPainter {
  const _Gelombang();

  static final _belakang =
      jalurSvg('M0 15C58 1 124 4 188 17C252 30 302 29 360 7V40H0Z');
  static final _depan =
      jalurSvg('M0 27C68 9 138 15 202 26C266 37 312 33 360 18V40H0Z');

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 360, size.height / 40);
    canvas.drawPath(_belakang, Paint()..color = Warna.pematang);
    canvas.drawPath(_depan, Paint()..color = Warna.permukaan);
  }

  @override
  bool shouldRepaint(_Gelombang lama) => false;
}
