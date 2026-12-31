import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../../core/widget/pegas.dart';
import 'alur_periksa.dart';
import 'kamera.dart';
import 'lembar_panduan_foto.dart';

enum _Halangan { ditolak, takBisa }

/// S02: kamera layar penuh, dengan galeri sebagai jalan lain yang selalu ada.
class LayarKamera extends ConsumerStatefulWidget {
  const LayarKamera({super.key, this.fotoAwal});

  /// Foto galeri yang tertinggal; langsung dibuka di pratinjau.
  final File? fotoAwal;

  @override
  ConsumerState<LayarKamera> createState() => _LayarKameraState();
}

class _LayarKameraState extends ConsumerState<LayarKamera> with WidgetsBindingObserver {
  Kamera? _kamera;
  _Halangan? _halangan;

  /// Foto yang baru diambil, tampil selama pratinjau bergeser masuk.
  File? _beku;

  /// Sedang mengambil foto atau memilih dari galeri.
  bool _sibuk = false;
  bool _lampu = false;
  bool _putih = false;
  bool _diPratinjau = false;
  bool _terjeda = false;

  /// Naik setiap kali kamera dibuka atau ditutup.
  int _nomor = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.fotoAwal case final f?) {
        _lihat(f);
      } else {
        _buka();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nomor++;
    _kamera?.tutup();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Dialog izin hanya sampai `inactive`, jadi tidak membuka kamera berulang.
    if (state == AppLifecycleState.paused) {
      _terjeda = true;
      _tutup();
    } else if (state == AppLifecycleState.resumed && _terjeda) {
      _terjeda = false;
      if (!_sibuk && !_diPratinjau) _buka();
    }
  }

  Future<void> _buka() async {
    final nomor = ++_nomor;
    bool perlu() => mounted && nomor == _nomor;
    try {
      final k = await ref.read(bukaKameraProvider)(perlu);
      if (k == null) return;
      if (!perlu()) return k.tutup();
      setState(() {
        _kamera = k;
        _halangan = null;
      });
    } catch (e) {
      debugPrint('Kamera tidak bisa dibuka: $e');
      if (!perlu()) return;
      setState(
          () => _halangan = e is KameraDitolak ? _Halangan.ditolak : _Halangan.takBisa);
    }
  }

  void _tutup() {
    _nomor++;
    final k = _kamera;
    if (k == null) return;
    setState(() {
      _kamera = null;
      _lampu = false;
    });
    k.tutup();
  }

  void _pesan(String isi) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(isi)));

  Future<void> _ambil() async {
    final k = _kamera;
    if (k == null || _sibuk) return;
    HapticFeedback.lightImpact();
    setState(() {
      _sibuk = true;
      _putih = !MediaQuery.disableAnimationsOf(context);
    });
    File? foto;
    try {
      foto = await k.ambil();
    } catch (e) {
      debugPrint('Foto gagal diambil: $e');
    }
    if (!mounted) return;
    setState(() => _sibuk = false);
    if (foto != null) return _lihat(foto);
    _pesan('Foto gagal diambil. Coba lagi.');
    _bukaBilaPerlu();
  }

  Future<void> _galeri() async {
    if (_sibuk) return;
    setState(() => _sibuk = true);
    File? foto;
    var gagal = false;
    try {
      foto = await ref.read(sumberFotoProvider).dariGaleri();
    } catch (e) {
      debugPrint('Galeri gagal dibuka: $e');
      gagal = true;
    }
    if (!mounted) return;
    setState(() => _sibuk = false);
    if (foto != null) return _lihat(foto);
    if (gagal) _pesan('Galeri tidak bisa dibuka.');
    _bukaBilaPerlu();
  }

  /// Kamera ditutup bila aplikasi sempat ke latar belakang selama [_sibuk].
  void _bukaBilaPerlu() {
    if (_kamera == null && _halangan == null && !_terjeda) _buka();
  }

  Future<void> _lihat(File foto) async {
    ref.read(alurPeriksaProvider.notifier).pilihFoto(foto);
    setState(() {
      _beku = foto;
      _diPratinjau = true;
    });
    _tutup();
    await context.push(Rute.pratinjau);
    // Tidak dibuka bila layar ini ikut ditutup, misalnya lewat "Selesai".
    if (!mounted || !(ModalRoute.of(context)?.isActive ?? false)) return;
    setState(() {
      _beku = null;
      _diPratinjau = false;
    });
    if (!_terjeda) _buka();
  }

  Future<void> _ubahLampu() async {
    final nyala = !_lampu;
    try {
      await _kamera?.lampu(nyala);
      if (mounted && _kamera != null) setState(() => _lampu = nyala);
    } catch (e) {
      debugPrint('Lampu gagal diubah: $e');
      if (mounted) _pesan('Lampu kilat tidak tersedia di HP ini.');
    }
  }

  @override
  Widget build(BuildContext context) =>
      _halangan == null ? _bidik(context) : _tanpaKamera(context, _halangan!);

  Widget _bidik(BuildContext context) {
    final siap = _kamera != null && !_sibuk;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0x00000000),
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0x00000000),
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: Warna.tintaPekat,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (_beku case final f?)
              Image.file(f, fit: BoxFit.cover, excludeFromSemantics: true)
            else if (_kamera case final k?)
              KeyedSubtree(key: const Key('pratinjau-kamera'), child: k.pratinjau),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, .21, .66, .82, 1],
                  colors: Warna.gelapKamera,
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TombolBulat(
                          ikon: Ikon.arrowBack,
                          label: 'Kembali',
                          ketuk: () => Navigator.maybePop(context),
                        ),
                        TombolBulat(
                          ikon: _lampu ? Ikon.flashOn : Ikon.flashOff,
                          label: _lampu ? 'Matikan lampu' : 'Nyalakan lampu',
                          ketuk: siap ? _ubahLampu : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: Bentuk.margin),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: Warna.tintaPekat.withValues(alpha: .75),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      'Arahkan satu daun ke dalam bingkai',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium!
                          .copyWith(fontSize: 14, color: Warna.permukaan),
                    ),
                  ),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 44, vertical: 20),
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 3 / 4,
                          child: CustomPaint(painter: _Sudut()),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Bentuk.margin, 0, Bentuk.margin, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ButirDok(
                            ikon: Ikon.photoLibrary,
                            label: 'Galeri',
                            ketuk: _sibuk ? null : _galeri,
                          ),
                        ),
                        _Rana(ketuk: siap ? _ambil : null),
                        Expanded(
                          child: _ButirDok(
                            ikon: Ikon.help,
                            label: 'Panduan',
                            ketuk: () => tampilkanPanduanFoto(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _putih ? 1 : 0,
                duration: const Duration(milliseconds: 60),
                onEnd: () {
                  if (_putih) setState(() => _putih = false);
                },
                child: const ColoredBox(color: Warna.permukaan),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tanpaKamera(BuildContext context, _Halangan h) {
    final teks = Theme.of(context).textTheme;
    final ditolak = h == _Halangan.ditolak;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Kembali',
          icon: const Icon(Ikon.arrowBack),
        ),
        title: const Text('Periksa daun'),
        titleSpacing: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Image.asset('assets/gambar/fluent/kamera.png',
                  width: 96, height: 96, excludeFromSemantics: true),
              const SizedBox(height: 18),
              Text(
                ditolak ? 'Kamera belum diizinkan' : 'Kamera tidak bisa dibuka',
                textAlign: TextAlign.center,
                style: teks.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Anda tetap bisa memeriksa daun dengan foto dari galeri.',
                textAlign: TextAlign.center,
                style: teks.bodyLarge!.copyWith(color: Warna.tintaLembut),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BilahAksi(
        tumpuk: true,
        anak: [
          if (ditolak)
            const TextButton(
                onPressed: bukaPengaturanAplikasi, child: Text('Buka pengaturan')),
          FilledButton(
              onPressed: _sibuk ? null : _galeri, child: const Text('Pilih dari galeri')),
        ],
      ),
    );
  }
}

class _ButirDok extends StatelessWidget {
  const _ButirDok({required this.ikon, required this.label, required this.ketuk});

  final IconData ikon;
  final String label;
  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: ketuk,
          borderRadius: BorderRadius.circular(Bentuk.sedang),
          child: Semantics(
            button: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Warna.permukaan.withValues(alpha: .2),
                    border: Border.all(color: Warna.permukaan.withValues(alpha: .35)),
                  ),
                  child: Icon(ikon, color: Warna.permukaan),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium!
                      .copyWith(color: Warna.permukaan),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Rana extends StatelessWidget {
  const _Rana({required this.ketuk});

  final VoidCallback? ketuk;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Ambil foto daun',
        button: true,
        enabled: ketuk != null,
        excludeSemantics: true,
        onTap: ketuk,
        child: Opacity(
          opacity: ketuk == null ? .5 : 1,
          child: Pegas(
            bangun: (tekan) => Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: ketuk,
                onHighlightChanged: tekan,
                child: Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Warna.permukaan, width: 4),
                  ),
                  child: const DecoratedBox(
                    decoration:
                        BoxDecoration(color: Warna.permukaan, shape: BoxShape.circle),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Empat sudut bingkai, panjang lengan 36 dan jari-jari 12.
class _Sudut extends CustomPainter {
  const _Sudut();

  @override
  void paint(Canvas canvas, Size size) {
    final kuas = Paint()
      ..color = Warna.bingkai
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final sudut = Path()
      ..moveTo(2, 36)
      ..lineTo(2, 12)
      ..arcToPoint(const Offset(12, 2), radius: const Radius.circular(10))
      ..lineTo(36, 2);
    for (final (x, y) in [(1.0, 1.0), (-1.0, 1.0), (1.0, -1.0), (-1.0, -1.0)]) {
      canvas
        ..save()
        ..translate(x < 0 ? size.width : 0, y < 0 ? size.height : 0)
        ..scale(x, y)
        ..drawPath(sudut, kuas)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Sudut lama) => false;
}
