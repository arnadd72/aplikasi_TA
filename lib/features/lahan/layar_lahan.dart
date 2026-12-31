import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/pesan_kosong.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import '../deteksi/pemeriksaan.dart';
import 'kartu_lahan.dart';
import 'lahan.dart';
import 'layar_form_lahan.dart';

/// S17 Lahan.
class LayarLahan extends ConsumerWidget {
  const LayarLahan({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lahan = ref.watch(lahanProvider);
    final mq = MediaQuery.of(context);
    return Scaffold(
      key: const Key('layar-lahan'),
      appBar: AppBar(title: const Text('Lahan')),
      floatingActionButton: (lahan.value ?? const []).isEmpty
          ? null
          : Padding(
              // Scaffold tidak menghitung navigasi yang melayang di atas isi.
              padding: EdgeInsets.only(
                  bottom: math.max(0, mq.padding.bottom - mq.viewPadding.bottom)),
              child: FloatingActionButton.extended(
                heroTag: null,
                onPressed: () => bukaFormLahan(context),
                backgroundColor: Warna.wadahPrimer,
                foregroundColor: Warna.diAtasWadahPrimer,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Bentuk.kartu)),
                icon: const Icon(Ikon.add),
                label: Text('Tambah lahan',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge!
                        .copyWith(color: Warna.diAtasWadahPrimer)),
              ),
            ),
      body: switch (lahan) {
        AsyncValue(value: []) => PesanKosong(
            gambar: 'assets/gambar/fluent/padi.png',
            judul: 'Belum ada lahan',
            isi: 'Daftarkan sawah Anda untuk mencatat umur tanaman dan pemeriksaannya.',
            tombol: FilledButton(
                onPressed: () => bukaFormLahan(context), child: const Text('Tambah lahan')),
          ),
        AsyncValue(:final value?) => _daftar(ref, value, mq.padding.bottom),
        AsyncValue(isLoading: true) => Semantics(
            label: 'Memuat lahan',
            child: ListView(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: Bentuk.margin, vertical: 4),
              children: const [
                SkeletonLahan(),
                SizedBox(height: 12),
                SkeletonLahan(),
                SizedBox(height: 12),
                SkeletonLahan(),
              ],
            ),
          ),
        _ => PesanKosong(
            judul: 'Lahan tidak bisa dibuka',
            isi: 'Data lahan yang tersimpan tidak dihapus.',
            tombol: OutlinedButton(
                onPressed: () => ref.invalidate(lahanProvider),
                child: const Text('Coba lagi')),
          ),
      },
    );
  }

  Widget _daftar(WidgetRef ref, List<Lahan> lahan, double bawah) {
    final riwayat = ref.watch(riwayatProvider).value ?? const [];
    final kini = ref.watch(jamProvider)();
    return ListView.separated(
      // Kartu terakhir bisa digulir sampai di atas tombol tambah.
      padding: EdgeInsets.fromLTRB(Bentuk.margin, 4, Bentuk.margin, bawah + 88),
      itemCount: lahan.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => KartuLahan(
        key: Key('lahan-${lahan[i].id}'),
        lahan: lahan[i],
        hariIni: kini,
        jumlahPemeriksaan: riwayat.where((p) => p.lahanId == lahan[i].id).length,
      ),
    );
  }
}
