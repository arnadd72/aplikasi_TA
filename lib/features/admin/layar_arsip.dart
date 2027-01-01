import 'package:flutter/material.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../../core/widget/segmen.dart';
import '../deteksi/kelas_daun.dart';
import '../panduan/panduan.dart';
import 'data_admin.dart';
import 'kerangka_admin.dart';
import 'layanan_admin.dart';
import 'layar_dasbor.dart';
import 'layar_terbitkan.dart';

/// A05 Riwayat versi dan aktivitas.
class LayarArsip extends StatefulWidget {
  const LayarArsip({super.key});

  @override
  State<LayarArsip> createState() => _LayarArsipState();
}

class _LayarArsipState extends State<LayarArsip> {
  bool _aktivitas = false;

  @override
  Widget build(BuildContext context) {
    return KerangkaAdmin(
      key: const Key('layar-arsip'),
      judul: 'Riwayat',
      awalan: IconButton(
        onPressed: () => Navigator.maybePop(context),
        tooltip: 'Kembali',
        icon: const Icon(Ikon.arrowBack),
      ),
      isi: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Bentuk.margin, 8, Bentuk.margin, 8),
            child: Segmen(
              pilihan: const [(false, 'Versi'), (true, 'Aktivitas')],
              terpilih: _aktivitas,
              pilih: (v) => setState(() => _aktivitas = v),
            ),
          ),
          Expanded(
            child: _aktivitas
                ? MuatAdmin(aktivitasProvider, _daftarAktivitas)
                : MuatAdmin(arsipProvider, _daftarVersi),
          ),
        ],
      ),
    );
  }

  Widget _gulung(List<Widget> anak) => ListView(
        padding: EdgeInsets.fromLTRB(
            Bentuk.margin, 4, Bentuk.margin, MediaQuery.paddingOf(context).bottom + 24),
        children: anak,
      );

  Widget _daftarAktivitas(List<Aktivitas> semua) => _gulung([
        KartuAdmin(
          anak: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (semua.isEmpty) const Text('Belum ada panduan yang diterbitkan.'),
              for (final a in semua) TeksAktivitas(a),
            ],
          ),
        ),
      ]);

  Widget _daftarVersi(List<VersiArsip> semua) {
    final teks = Theme.of(context).textTheme;
    return _gulung([
      if (semua.isEmpty)
        const KartuAdmin(
            anak: Text('Belum ada panduan yang diterbitkan. Petani memakai panduan bawaan.')),
      for (final k in KelasDaun.values)
        if ([for (final v in semua) if (v.panduan.kelas == k) v] case final versi
            when versi.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
            child: Semantics(header: true, child: Text(k.nama, style: teks.titleMedium)),
          ),
          KartuAdmin(
            sisipan: EdgeInsets.zero,
            anak: Column(
              children: [
                for (final (i, v) in versi.indexed) ...[
                  if (i > 0) garisAdmin,
                  _BarisVersi(v, aktif: versi.first),
                ],
              ],
            ),
          ),
        ],
      const SizedBox(height: 12),
      const Pita(
          ikon: Ikon.info,
          teks: 'Memulihkan versi lama menerbitkannya sebagai versi baru. Riwayat tidak dihapus.',
          warna: WarnaKondisi.info),
    ]);
  }
}

class _BarisVersi extends StatelessWidget {
  const _BarisVersi(this.versi, {required this.aktif});

  final VersiArsip versi;
  final VersiArsip aktif;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final p = versi.panduan;
    final kini = identical(versi, aktif);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Versi ${p.versi}', style: teks.titleMedium),
                    if (kini) const ChipAdmin('Aktif', WarnaKondisi.daunSehat),
                  ],
                ),
                Text(
                    [
                      waktuAdmin(p.terbit),
                      versi.oleh,
                      if (versi.dipulihkanDari case final d?) 'dari versi $d',
                    ].join(' · '),
                    style:
                        teks.bodyMedium!.copyWith(fontSize: 14, color: Warna.tintaLembut)),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => kini
                        ? _LayarVersi(p)
                        : LayarTerbitkan(
                            draf: salinDraf(p.isi, p.kelas),
                            terbit: aktif.panduan,
                            dipulihkanDari: p.versi))),
            child: Text(kini ? 'Pratinjau' : 'Pulihkan',
                semanticsLabel: '${kini ? 'Pratinjau' : 'Pulihkan'} ${p.kelas.nama} '
                    'versi ${p.versi}'),
          ),
        ],
      ),
    );
  }
}

class _LayarVersi extends StatelessWidget {
  const _LayarVersi(this.panduan);

  final PanduanTerbit panduan;

  @override
  Widget build(BuildContext context) => KerangkaAdmin(
        judul: 'Versi ${panduan.versi}',
        awalan: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Kembali',
          icon: const Icon(Ikon.arrowBack),
        ),
        isi: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Bentuk.margin, 8, Bentuk.margin, 24),
          child: BingkaiPratinjau(Panduan.dariJson(
              {...panduan.isi, 'kelas': panduan.kelas.id},
              versi: panduan.versi, terbit: panduan.terbit)),
        ),
      );
}
