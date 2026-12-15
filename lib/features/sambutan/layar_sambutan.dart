import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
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
                    LogoSipadi(ukuran: 44),
                    SizedBox(width: 8),
                    WordmarkSipadi(ukuranTeks: 32),
                  ],
                ),
              ),
              Positioned(
                top: keyboard ? atasStatus + 8 : h * 0.46,
                left: 0,
                right: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: Warna.permukaan,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Bentuk.lembar),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Periksa daun padi langsung dari HP',
                                style: teks.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tetap bisa dipakai tanpa internet. Foto Anda tidak dikirim ke mana pun.',
                                style: teks.bodyLarge!.copyWith(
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
                                            style: teks.labelLarge!.copyWith(
                                              fontWeight: FontWeight.w400,
                                              color: Warna.tintaLembut,
                                            ),
                                          ),
                                        ],
                                      ),
                                      style: teks.labelLarge,
                                    ),
                                    const SizedBox(height: 8),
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
                        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FilledButton(
                              onPressed: _menyimpan
                                  ? null
                                  : () => _selesai(pakaiNama: true),
                              child: const Text('Mulai'),
                            ),
                            const SizedBox(height: 4),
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
