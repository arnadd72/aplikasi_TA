import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/tanya.dart';
import '../../core/widget/tunggu.dart';
import '../cuaca/status_cuaca.dart';
import '../deteksi/pemeriksaan.dart';
import '../lahan/lahan.dart';
import '../profil/profil.dart';
import '../suara/suara.dart';
import 'berkas_hp.dart';
import 'cadangan.dart';
import 'cadangkan.dart';

/// S22: pilih ZIP, lihat ringkasannya, lalu ganti seluruh data.
class LayarPulihkan extends ConsumerStatefulWidget {
  const LayarPulihkan({super.key});

  @override
  ConsumerState<LayarPulihkan> createState() => _LayarPulihkanState();
}

class _LayarPulihkanState extends ConsumerState<LayarPulihkan> {
  late final Cadangan _cadangan = ref.read(cadanganProvider);
  (IsiCadangan, Jumlah)? _siap;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _cadangan; // `ref` tidak boleh dipakai di dispose.
  }

  @override
  void dispose() {
    _cadangan.batal().ignore();
    super.dispose();
  }

  void _atur((IsiCadangan, Jumlah)? siap, String? galat) => setState(() {
        _siap = siap;
        _galat = galat;
      });

  Future<void> _pilih() async {
    File? zip;
    try {
      zip = await ref.read(berkasHpProvider).bukaZip();
      if (zip == null || !mounted) return;
      final berkas = zip;
      final siap = await denganTunggu(context, 'Memeriksa cadangan…',
          () async => (await _cadangan.periksa(berkas), await _cadangan.isiHp()));
      if (mounted) _atur(siap, null);
    } catch (e) {
      debugPrint('Cadangan tidak bisa dibaca: $e');
      if (!mounted) return;
      _atur(
          null,
          e is CadanganDitolak
              ? e.pesan
              : pesanGagalBerkas(e, 'Berkas ini tidak bisa dibuka. Coba lagi.'));
    } finally {
      zip?.delete().ignore();
    }
  }

  Future<void> _ganti(IsiCadangan isi) async {
    final setuju = await tanya(
      context,
      judul: 'Ganti semua data?',
      isi: 'Semua data petani di HP ini akan diganti dengan isi cadangan. '
          'Data yang tidak ada di cadangan akan hilang dari aplikasi.',
      aksi: 'Ganti dan Pulihkan',
      bahaya: true,
    );
    if (!setuju || !mounted) return;
    final pesan = ScaffoldMessenger.of(context);
    try {
      await denganTunggu(context, 'Memulihkan data…', () => _cadangan.pulihkan(isi));
    } catch (e) {
      debugPrint('Pemulihan gagal: $e');
      // Isi yang sudah diperiksa ikut dibuang, jadi berkasnya dipilih lagi.
      if (mounted) {
        _atur(null,
            pesanGagalBerkas(e, 'Pemulihan gagal. Data di HP ini tidak berubah. Coba lagi.'));
      }
      return;
    }
    if (!mounted) return;
    ref
      ..invalidate(profilProvider)
      ..invalidate(lahanProvider)
      ..invalidate(pilihanLahanProvider)
      ..invalidate(riwayatProvider)
      ..invalidate(kecepatanSuaraProvider)
      ..invalidate(cuacaProvider)
      ..invalidate(cadanganTerakhirProvider);
    pesan.showSnackBar(const SnackBar(content: Text('Data sudah dipulihkan.')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final lembut = teks.bodyMedium!.copyWith(color: Warna.tintaLembut);
    Widget kartu(String label, String isi) => MergeSemantics(
          child: Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Warna.kartu, borderRadius: BorderRadius.circular(Bentuk.kartu)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [Text(label, style: lembut), Text(isi, style: teks.titleMedium)],
            ),
          ),
        );
    Widget status(IconData ikon, Color warna, String isi) => Semantics(
          liveRegion: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Icon(ikon, color: warna),
              Expanded(
                  child: Text(isi, style: teks.labelLarge!.copyWith(color: warna))),
            ],
          ),
        );

    return Scaffold(
      key: const Key('layar-pulihkan'),
      appBar: AppBar(title: const Text('Pulihkan data')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            Bentuk.margin, 12, Bentuk.margin, MediaQuery.paddingOf(context).bottom + 24),
        children: switch (_siap) {
          (final isi, final hp) => [
              status(Ikon.checkCircle, Warna.primer, 'Cadangan valid'),
              kartu(
                  'Isi cadangan · ${formatTanggal(isi.dibuat)}',
                  '${isi.jumlah.lahan} lahan · ${isi.jumlah.pemeriksaan} pemeriksaan · '
                      '${isi.foto} foto'),
              kartu('HP ini sekarang', '${hp.lahan} lahan · ${hp.pemeriksaan} pemeriksaan'),
              const SizedBox(height: 24),
              FilledButton(
                  onPressed: () => _ganti(isi), child: const Text('Pulihkan data ini')),
              if (hp.lahan + hp.pemeriksaan > 0) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                    onPressed: () => cadangkanData(context, ref),
                    child: const Text('Cadangkan HP ini dulu')),
              ],
              TextButton(onPressed: _pilih, child: const Text('Pilih berkas lain')),
            ],
          null => [
              if (_galat case final g?) ...[
                status(Ikon.error, Warna.galat, g),
                const SizedBox(height: 16),
              ],
              Text('Pilih berkas ZIP cadangan milik Anda sendiri. Namanya biasanya diawali '
                  '“SIPADI_Backup”.', style: teks.bodyLarge),
              const SizedBox(height: 8),
              Text('Data di HP ini belum berubah sampai Anda menyetujuinya.', style: lembut),
              const SizedBox(height: 24),
              FilledButton(onPressed: _pilih, child: const Text('Pilih berkas cadangan')),
            ],
        },
      ),
    );
  }
}
