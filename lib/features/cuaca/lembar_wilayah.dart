import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../deteksi/kamera.dart' show bukaPengaturanAplikasi;
import 'cuaca.dart';
import 'layanan_cuaca.dart';
import 'status_cuaca.dart';

/// Lembar "Pilih wilayah": lokasi HP atau nama kecamatan yang diketik.
Future<void> tampilkanPilihWilayah(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _PilihWilayah(),
    );

class _PilihWilayah extends ConsumerStatefulWidget {
  const _PilihWilayah();

  @override
  ConsumerState<_PilihWilayah> createState() => _PilihWilayahState();
}

class _PilihWilayahState extends ConsumerState<_PilihWilayah> {
  static const _hurufMin = 3;

  final _cari = TextEditingController();
  Timer? _jeda;

  /// Naik setiap pencarian, supaya jawaban lama tidak menimpa yang baru.
  int _nomor = 0;
  List<Wilayah>? _hasil;
  bool _mencari = false;
  bool _sibuk = false;
  bool _perluPengaturan = false;
  String? _pesan;

  @override
  void dispose() {
    _jeda?.cancel();
    _cari.dispose();
    super.dispose();
  }

  void _diketik(String isi) {
    _jeda?.cancel();
    _nomor++;
    final s = isi.trim();
    setState(() {
      _pesan = null;
      _perluPengaturan = false;
      _hasil = null;
      _mencari = s.length >= _hurufMin;
    });
    if (_mencari) _jeda = Timer(const Duration(milliseconds: 400), () => _jalankan(s));
  }

  Future<void> _jalankan(String s) async {
    final nomor = _nomor;
    List<Wilayah>? hasil;
    try {
      hasil = await ref.read(layananCuacaProvider).cari(s);
    } catch (e) {
      debugPrint('Wilayah tidak terambil: ${e.runtimeType}');
    }
    if (!mounted || nomor != _nomor) return;
    setState(() {
      _mencari = false;
      _hasil = hasil;
      _pesan = switch (hasil) {
        null => 'Pencarian belum bisa dipakai. Periksa internet, lalu coba lagi.',
        [] => 'Wilayah tidak ditemukan. Coba nama kecamatan atau kota terdekat.',
        _ => null,
      };
    });
  }

  Future<void> _pakaiLokasi() => _kerjakan(() => ref.read(cuacaProvider.notifier).pakaiLokasi());

  Future<void> _kerjakan(Future<void> Function() kerja) async {
    setState(() {
      _sibuk = true;
      _pesan = null;
      _perluPengaturan = false;
    });
    try {
      await kerja();
      if (mounted) Navigator.pop(context);
      return;
    } on LokasiDitolak catch (e) {
      _pesan = 'Izin lokasi belum diberikan. Anda tetap bisa mengetik nama kecamatan.';
      _perluPengaturan = e.selamanya;
    } on LokasiMati {
      _pesan = 'Lokasi di HP sedang mati. Nyalakan dulu, atau ketik nama kecamatan.';
    } catch (e) {
      debugPrint('Wilayah gagal dipakai: ${e.runtimeType}');
      _pesan = 'Cuaca belum bisa diambil. Periksa internet, lalu coba lagi.';
    }
    if (mounted) setState(() => _sibuk = false);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Pegangan(),
              Semantics(header: true, child: Text('Pilih wilayah', style: teks.titleLarge)),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _sibuk ? null : _pakaiLokasi,
                icon: const Icon(Ikon.myLocation),
                label: Text(_sibuk ? 'Mengambil cuaca…' : 'Pakai lokasi sekarang'),
              ),
              const SizedBox(height: 16),
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Atau ketik nama kecamatan',
                        style: teks.labelLarge!.copyWith(fontSize: 14, height: 1.25)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _cari,
                      enabled: !_sibuk,
                      maxLength: 60,
                      onChanged: _diketik,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.search,
                      style: teks.bodyLarge,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Sokaraja',
                        counterText: '',
                        prefixIcon: Icon(Ikon.search, color: Warna.tintaLembut),
                      ),
                    ),
                  ],
                ),
              ),
              if (_mencari)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text('Mencari…',
                      style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
                ),
              if (_pesan case final p?) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Pita(ikon: Ikon.info, teks: p, warna: WarnaKondisi.peringatanMutu),
                ),
                if (_perluPengaturan)
                  const TextButton(
                      onPressed: bukaPengaturanAplikasi, child: Text('Buka pengaturan HP')),
              ],
              for (final w in (_hasil ?? const <Wilayah>[]).take(8))
                ListTile(
                  enabled: !_sibuk,
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: 56,
                  leading: const Icon(Ikon.locationOn, color: Warna.tintaLembut),
                  title: Text(w.nama, style: teks.bodyLarge),
                  subtitle: w.daerah == null
                      ? null
                      : Text(w.daerah!,
                          style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
                  onTap: () =>
                      _kerjakan(() => ref.read(cuacaProvider.notifier).pilih(w)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
