import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/segmen.dart';
import '../beranda/header_beranda.dart';
import '../cadangan/cadangkan.dart';
import '../panduan/sinkron.dart';
import '../suara/suara.dart';
import '../suara/tombol_dengarkan.dart';
import 'lembar_avatar.dart';
import 'lembar_ubah_nama.dart';
import 'profil.dart';

/// S20 Profil dan pengaturan.
class LayarProfil extends ConsumerStatefulWidget {
  const LayarProfil({super.key});

  @override
  ConsumerState<LayarProfil> createState() => _LayarProfilState();
}

class _LayarProfilState extends ConsumerState<LayarProfil> {
  static const double _avatar = 96;
  static const double _tepiPutih = 128;

  /// Jarak gulir saat nama mulai masuk ke bawah bilah atas.
  static const double _batasBilah = _tepiPutih + _avatar / 2 + 10 - 24 - kToolbarHeight;

  late final _gulir = ScrollController()..addListener(_saatDigulir);
  bool _bilahTampil = false;
  bool _namaTampil = false;

  void _saatDigulir() {
    final bilah = _gulir.offset > _batasBilah;
    // Nama menyusul setelah nama di isi hilang di bawah bilah.
    final nama = _gulir.offset > _batasBilah + MediaQuery.textScalerOf(context).scale(32);
    if (bilah != _bilahTampil || nama != _namaTampil) {
      setState(() {
        _bilahTampil = bilah;
        _namaTampil = nama;
      });
    }
  }

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  Future<void> _pilihUkuran(UkuranTeks u) =>
      _simpan(() => ref.read(profilProvider.notifier).ubahUkuranTeks(u));

  Future<void> _pilihKecepatan(KecepatanSuara k) =>
      _simpan(() => ref.read(kecepatanSuaraProvider.notifier).ubah(k));

  Future<void> _simpan(Future<void> Function() kerja) async {
    try {
      await kerja();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final teks = Theme.of(context).textTheme;
    final geser = math.max(0.0, mq.padding.top - 24);
    final profil = ref.watch(profilProvider).value ?? const Profil();
    final pudar = teks.bodyMedium!.copyWith(color: Warna.tintaLembut);

    return Scaffold(
      key: const Key('layar-profil'),
      backgroundColor: Warna.permukaan,
      body: Stack(
        children: [
          SingleChildScrollView(
            key: const Key('gulir-profil'),
            controller: _gulir,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                HeaderBeranda(tinggi: 176 + geser),
                Container(
                  margin: EdgeInsets.only(top: _tepiPutih + geser),
                  padding: EdgeInsets.fromLTRB(Bentuk.margin, _avatar / 2 + 10,
                      Bentuk.margin, mq.padding.bottom + 24),
                  decoration: const BoxDecoration(
                    color: Warna.permukaan,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(Bentuk.lembar)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(profil.nama,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: teks.headlineSmall),
                      ),
                      const SizedBox(height: 4),
                      Text('Tersimpan di HP ini saja, tanpa akun',
                          textAlign: TextAlign.center, style: pudar),
                      const SizedBox(height: 12),
                      Center(
                        child: FilledButton.icon(
                          onPressed: () => tampilkanUbahNama(context),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(48, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            backgroundColor: Warna.wadahPrimer,
                            foregroundColor: Warna.diAtasWadahPrimer,
                          ),
                          icon: const Icon(Ikon.edit, size: 20),
                          label: const Text('Ubah nama'),
                        ),
                      ),
                      const _LabelGrup('Tampilan'),
                      _Grup(
                        anak: [
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text('Ukuran teks',
                                    style:
                                        teks.labelLarge!.copyWith(fontWeight: FontWeight.w600)),
                                const SizedBox(height: 10),
                                Segmen(
                                  pilihan: [for (final u in UkuranTeks.values) (u, u.label)],
                                  terpilih: profil.ukuranTeks,
                                  pilih: _pilihUkuran,
                                  // Tiga label tidak muat sebaris pada teks yang sangat besar.
                                  bertumpuk: mq.textScaler.scale(1) > 1.45,
                                ),
                                const SizedBox(height: 12),
                                Text('Contoh: periksa daun padi pagi ini.',
                                    style: teks.bodyLarge),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const _LabelGrup('Suara'),
                      _Grup(
                        anak: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text('Kecepatan bicara',
                                        style: teks.labelLarge!
                                            .copyWith(fontWeight: FontWeight.w600)),
                                    const TombolDengarkan(
                                        ['Periksa daun padi pagi ini.'],
                                        label: 'Coba suara'),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Segmen(
                                  pilihan: [
                                    for (final k in KecepatanSuara.values) (k, k.label)
                                  ],
                                  terpilih: ref.watch(kecepatanSuaraProvider).value ??
                                      KecepatanSuara.sedang,
                                  pilih: _pilihKecepatan,
                                  bertumpuk: mq.textScaler.scale(1) > 1.45,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const _LabelGrup('Panduan penyakit'),
                      _Grup(
                        anak: [
                          _Baris(
                            ikon: Ikon.sync,
                            wadah: Warna.wadahLangit,
                            warna: Warna.diAtasWadahLangit,
                            judul: 'Perbarui konten',
                            isi: switch (ref.watch(kontenProvider).value) {
                              StatusKonten(berjalan: true) => 'Memeriksa panduan baru…',
                              StatusKonten(tertunda: > 0 && final n) =>
                                '$n panduan menunggu unduhan',
                              StatusKonten(terakhir: final t?) =>
                                'Terakhir diperiksa ${formatTanggal(t)}, ${formatJam(t)}',
                              _ => 'Panduan bawaan aplikasi',
                            },
                            tekan: () => perbaruiKonten(context, ref),
                          ),
                        ],
                      ),
                      const _LabelGrup('Data Anda'),
                      _Grup(
                        anak: [
                          _Baris(
                            ikon: Ikon.backup,
                            wadah: Warna.wadahPrimer,
                            warna: Warna.diAtasWadahPrimer,
                            judul: 'Cadangkan data',
                            isi: switch (ref.watch(cadanganTerakhirProvider).value) {
                              final t? => 'Terakhir ${formatTanggal(t)}, ${formatJam(t)}',
                              null => 'Belum pernah dicadangkan',
                            },
                            tekan: () => cadangkanData(context, ref),
                          ),
                          const Divider(height: 1, indent: 14, endIndent: 14, color: Warna.garis),
                          _Baris(
                            ikon: Ikon.settingsBackupRestore,
                            wadah: Warna.wadahPeringatan,
                            warna: Warna.diAtasWadahPeringatan,
                            judul: 'Pulihkan data',
                            isi: 'Dari berkas ZIP SIPADI',
                            tekan: () => context.push(Rute.pulihkan),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Grup(
                        anak: [
                          _Baris(
                            ikon: Ikon.info,
                            wadah: Warna.kartuTegas,
                            warna: Warna.tintaLembut,
                            judul: 'Tentang aplikasi',
                            isi: 'Versi, sumber data dan lisensi',
                            tekan: () => context.push(Rute.tentang),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: _tepiPutih - _avatar / 2 + geser,
                  child: Semantics(
                    button: true,
                    label: 'Ganti avatar',
                    child: GestureDetector(
                      onTap: () => tampilkanPilihAvatar(context),
                      child: Stack(
                        children: [
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                    color: Warna.bayanganKaca,
                                    blurRadius: 18,
                                    offset: Offset(0, 6)),
                                BoxShadow(color: Warna.permukaan, spreadRadius: 4),
                              ],
                            ),
                            child: AvatarPetani(profil.avatar, ukuran: _avatar),
                          ),
                          const Positioned(
                              right: 0, bottom: 0, child: LencanaAvatar(ikon: Ikon.edit)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Nama yang sama sudah dibacakan TalkBack di atas.
          ExcludeSemantics(
            child: IgnorePointer(
              ignoring: !_bilahTampil,
              child: AnimatedOpacity(
                key: const Key('bilah-profil'),
                opacity: _bilahTampil ? 1 : 0,
                duration: Gerak.crossfade(context),
                child: Container(
                  color: Warna.permukaan,
                  height: mq.padding.top + kToolbarHeight,
                  padding: EdgeInsets.fromLTRB(Bentuk.margin, mq.padding.top, Bentuk.margin, 0),
                  child: Row(
                    children: [
                      AvatarPetani(profil.avatar, ukuran: 36),
                      const SizedBox(width: 10),
                      if (_namaTampil)
                        Expanded(
                          child: Text(profil.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: teks.titleLarge),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabelGrup extends StatelessWidget {
  const _LabelGrup(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 4),
        child: Semantics(
          header: true,
          child: Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge!
                  .copyWith(fontSize: 14, height: 20 / 14, color: Warna.tintaLembut)),
        ),
      );
}

class _Grup extends StatelessWidget {
  const _Grup({required this.anak});

  final List<Widget> anak;

  @override
  Widget build(BuildContext context) => Material(
        color: Warna.kartu,
        borderRadius: BorderRadius.circular(Bentuk.kartu),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: anak),
      );
}

class _Baris extends StatelessWidget {
  const _Baris({
    required this.ikon,
    required this.wadah,
    required this.warna,
    required this.judul,
    required this.isi,
    required this.tekan,
  });

  final IconData ikon;
  final Color wadah;
  final Color warna;
  final String judul;
  final String isi;
  final VoidCallback tekan;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: tekan,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              spacing: 14,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: wadah, borderRadius: BorderRadius.circular(Bentuk.sedang)),
                  child: Icon(ikon, size: 22, color: warna),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(judul, style: teks.labelLarge!.copyWith(fontWeight: FontWeight.w600)),
                      Text(isi,
                          style: teks.bodyMedium!.copyWith(
                              fontSize: 13.5, height: 20 / 13.5, color: Warna.tintaLembut)),
                    ],
                  ),
                ),
                const Icon(Ikon.chevronRight, color: Warna.tintaLembut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
