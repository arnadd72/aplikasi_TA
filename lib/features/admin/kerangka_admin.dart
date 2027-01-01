import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kilau.dart';
import '../../core/widget/pesan_kosong.dart';
import 'data_admin.dart';
import 'layanan_admin.dart';

/// Kerangka semua layar admin: latar abu kehijauan dan penanda "Mode admin".
class KerangkaAdmin extends StatelessWidget {
  const KerangkaAdmin(
      {super.key, this.judul = '', required this.isi, this.awalan, this.aksi, this.bilah});

  final String judul;
  final Widget isi;
  final Widget? awalan;
  final Widget? aksi;
  final Widget? bilah;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Warna.latar,
        appBar: AppBar(
          backgroundColor: Warna.latar,
          surfaceTintColor: Warna.latar,
          leading: awalan,
          titleSpacing: awalan == null && !Navigator.canPop(context) ? 16 : 0,
          title: Text(judul),
          actions: [const _ChipAdmin(), ?aksi, if (aksi == null) const SizedBox(width: 12)],
        ),
        body: isi,
        // Naik bersama papan ketik; pesan singkat muncul di atasnya, bukan menutupinya.
        bottomNavigationBar: bilah == null
            ? null
            : Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
                child: bilah),
      );
}

class _ChipAdmin extends StatelessWidget {
  const _ChipAdmin();

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 5, 11, 5),
          decoration: const ShapeDecoration(shape: StadiumBorder(), color: Warna.tintaPekat),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              const Icon(Ikon.adminPanelSettings, size: 18, color: Warna.diAtasPrimer),
              Text('Mode admin',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium!
                      .copyWith(color: Warna.diAtasPrimer)),
            ],
          ),
        ),
      );
}

/// Kartu putih di atas latar admin.
class KartuAdmin extends StatelessWidget {
  const KartuAdmin({super.key, required this.anak, this.sisipan = const EdgeInsets.all(14)});

  final Widget anak;
  final EdgeInsets sisipan;

  @override
  Widget build(BuildContext context) => Material(
        color: Warna.permukaan,
        borderRadius: BorderRadius.circular(Bentuk.kartu),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: sisipan, child: anak),
      );
}

const garisAdmin = Divider(height: 1, indent: 14, endIndent: 14, color: Warna.garis);

/// Menampilkan data server, skeleton, atau pesan gagal dengan "Coba lagi".
class MuatAdmin<T> extends ConsumerWidget {
  const MuatAdmin(this.provider, this.isi, {super.key});

  final FutureProvider<T> provider;
  final Widget Function(T) isi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(provider, (_, n) {
      // Server menolak di tengah jalan: periksa hak, bukan menawarkan coba lagi.
      if (n.error is HakDicabut) ref.read(aksesAdminProvider.notifier).periksa();
    });
    return switch (ref.watch(provider)) {
      AsyncValue(:final value?) => isi(value),
      AsyncValue(isLoading: true) => const _Skeleton(),
      AsyncValue(:final error) => PesanKosong(
          judul: 'Data belum bisa dibuka',
          isi: sebabGagal(error!),
          tombol: OutlinedButton(
              onPressed: () => ref.invalidate(provider), child: const Text('Coba lagi')),
        ),
    };
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Memuat data admin',
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Bentuk.margin, vertical: 8),
            child: Tertunda(
              tinggi: 304,
              anak: Kilau(
                child: KartuAdmin(
                  sisipan: const EdgeInsets.symmetric(horizontal: 14),
                  anak: Column(
                    children: [
                      for (var i = 0; i < 4; i++)
                        const SizedBox(
                          height: 76,
                          child: Row(
                            spacing: 12,
                            children: [
                              Balok(52, 52, radius: 10),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 8,
                                children: [Balok(120, 16), Balok(88, 12)],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Bidang isian berlabel untuk layar admin.
class IsianAdmin extends StatelessWidget {
  const IsianAdmin({
    super.key,
    required this.label,
    required this.pengendali,
    this.keterangan,
    this.galat,
    this.maks,
    this.baris = 1,
    this.papan,
    this.kapital = TextCapitalization.sentences,
    this.akhir,
    this.rahasia = false,
    this.hanyaBaca = false,
    this.fokus,
    this.isiOtomatis,
    this.selesai,
  });

  final String label;
  final TextEditingController pengendali;
  final String? keterangan;
  final String? galat;
  final int? maks;
  final int baris;
  final TextInputType? papan;
  final TextCapitalization kapital;
  final Widget? akhir;
  final bool rahasia;
  final bool hanyaBaca;
  final FocusNode? fokus;
  final Iterable<String>? isiOtomatis;
  final VoidCallback? selesai;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final pudar = teks.bodyMedium!.copyWith(fontSize: 14, color: Warna.tintaLembut);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(label, style: teks.labelLarge!.copyWith(fontSize: 14, height: 20 / 14)),
          TextField(
            controller: pengendali,
            focusNode: fokus,
            readOnly: hanyaBaca,
            obscureText: rahasia,
            autocorrect: !rahasia && papan == null,
            enableSuggestions: !rahasia && papan == null,
            autofillHints: isiOtomatis,
            maxLength: maks,
            minLines: 1,
            maxLines: baris,
            keyboardType: papan ?? (baris > 1 ? TextInputType.multiline : null),
            textCapitalization: kapital,
            onSubmitted: selesai == null ? null : (_) => selesai!(),
            style: teks.bodyLarge,
            decoration: InputDecoration(
              counterText: '',
              helperText: keterangan,
              helperMaxLines: 4,
              helperStyle: pudar,
              suffixIcon: akhir,
              error: galat == null
                  ? null
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        const Icon(Ikon.error, size: 18, color: Warna.galat),
                        Expanded(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(galat!,
                                style: teks.labelMedium!
                                    .copyWith(fontSize: 14, color: Warna.galat)),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
