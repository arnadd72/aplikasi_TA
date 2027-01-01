import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/jaringan/jaringan.dart';
import '../core/tema/tema.dart';
import '../features/cuaca/status_cuaca.dart';
import '../features/deteksi/kamera.dart';
import '../features/panduan/sinkron.dart';
import '../features/profil/profil.dart';
import 'rute.dart';

class SipadiApp extends ConsumerStatefulWidget {
  const SipadiApp({super.key, required this.lokasiAwal});

  final String lokasiAwal;

  @override
  ConsumerState<SipadiApp> createState() => _SipadiAppState();
}

class _SipadiAppState extends ConsumerState<SipadiApp> {
  // Router dibuat sekali agar status tab tidak hilang saat app dibangun ulang.
  late final AppLifecycleListener _siklus;
  late final GoRouter _router = buatRouter(lokasiAwal: widget.lokasiAwal);

  @override
  void initState() {
    super.initState();
    _bukaFotoTertinggal();
    _siklus = AppLifecycleListener(onResume: _segarkan, onPause: _jeda);
    Future(() {
      if (mounted) ref.read(kontenProvider.notifier).segarkan();
    });
  }

  /// Saat aplikasi aktif lagi atau internet pulih (PRD bagian 5).
  void _segarkan() {
    ref.read(cuacaProvider.notifier).segarkan();
    ref.read(kontenProvider.notifier).segarkan();
  }

  void _jeda() => ref.read(kontenProvider.notifier).jeda();

  Future<void> _bukaFotoTertinggal() async {
    final foto = await ref.read(sumberFotoProvider).fotoTertinggal();
    if (foto != null && mounted) _router.push(Rute.periksa, extra: foto);
  }

  @override
  void dispose() {
    _siklus.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(offlineProvider, (lama, baru) {
      if (lama?.value == true && baru.value == false) _segarkan();
    });
    final ukuran = ref.watch(profilProvider).value?.ukuranTeks ?? UkuranTeks.normal;
    return MaterialApp.router(
      title: 'SIPADI',
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      // Untuk kalender dan teks bawaan Flutter.
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
      builder: (context, anak) {
        final sistem = MediaQuery.textScalerOf(context);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: (ukuran == UkuranTeks.normal
                    ? sistem
                    // Skala Android 14 tidak lurus; diambil pada ukuran teks isi.
                    : TextScaler.linear(sistem.scale(17) / 17 * ukuran.skala))
                .clamp(maxScaleFactor: 2.0),
          ),
          child: anak!,
        );
      },
    );
  }
}
