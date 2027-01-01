import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../../core/widget/kilau.dart';
import '../../core/widget/tanya.dart';
import '../lahan/lahan.dart';
import '../panduan/isi_panduan.dart';
import '../panduan/panduan.dart';
import 'alur_periksa.dart';
import 'kelas_daun.dart';
import 'layar_pratinjau.dart';
import 'lembar_panduan_foto.dart';

const WarnaPasangan _galat = WarnaKondisi.galat;

WarnaPasangan warnaKelas(KelasDaun k) => switch (k) {
      KelasDaun.bercakCokelat => WarnaKondisi.bercakCokelat,
      KelasDaun.blasDaun => WarnaKondisi.blasDaun,
      KelasDaun.hawarDaun => WarnaKondisi.hawarDaun,
      KelasDaun.daunSehat => WarnaKondisi.daunSehat,
    };

/// Satu layar untuk memeriksa (S04), hasil (S05, S06), belum dikenali (S07)
/// dan gagal (S08), sehingga foto tidak pernah hilang saat keadaannya berganti.
class LayarHasil extends ConsumerStatefulWidget {
  const LayarHasil({super.key});

  @override
  ConsumerState<LayarHasil> createState() => _LayarHasilState();
}

class _LayarHasilState extends ConsumerState<LayarHasil> {
  /// Keadaan terakhir yang digambar selama layar ini menutup.
  StatusPeriksa _tampil = const Kosong();

  AlurPeriksa get _alur => ref.read(alurPeriksaProvider.notifier);

  /// Kembali ke kamera, atau ke Beranda bila [keBeranda].
  void _keluar({bool keBeranda = false}) {
    Navigator.of(context).popUntil(
        (r) => r.isFirst || (!keBeranda && r.settings.name == Rute.periksa));
    _alur.batal();
  }

  Future<void> _kembali() async {
    final s = ref.read(alurPeriksaProvider);
    if (s is Dikenali && s.simpan != StatusSimpan.tersimpan) {
      final buang = await tanya(context,
          judul: 'Buang hasil ini?',
          isi: 'Hasil pemeriksaan ini belum disimpan.',
          aksi: 'Buang');
      if (!buang || !mounted) return;
    }
    _keluar();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(alurPeriksaProvider, (lama, baru) {
      if (lama is Dikenali &&
          baru is Dikenali &&
          lama.simpan != baru.simpan &&
          baru.simpan == StatusSimpan.tersimpan) {
        // Pesan masih tampil sebentar setelah layar ini ditutup.
        final router = GoRouter.of(context);
        final alur = _alur;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Hasil tersimpan'),
          persist: false,
          action: SnackBarAction(
            label: 'Lihat',
            textColor: Warna.wadahPrimer,
            onPressed: () {
              router.go(Rute.riwayat);
              alur.batal();
            },
          ),
        ));
      }
    });
    final status = ref.watch(alurPeriksaProvider);
    if (status is! Kosong) _tampil = status;
    final s = _tampil;
    if (s is! AdaFoto) return const Scaffold(key: Key('layar-hasil'));

    final (judul, isi, bilah) = switch (s) {
      Dikenali() => (
          s.kelas.nama,
          IsiHasil(kelas: s.kelas, skor: s.skor, waktu: s.waktu, panduan: s.panduan,
              lahan: ref.watch(lahanTerpilihProvider)),
          _bilahHasil(s)
        ),
      BelumDikenali() => (
          'Belum dapat dikenali',
          const _BelumDikenali(),
          BilahAksi(anak: [
            FilledButton(onPressed: _keluar, child: const Text('Foto ulang')),
          ]),
        ),
      Gagal() => (
          'Pemeriksaan gagal',
          const _Gagal(),
          BilahAksi(anak: [
            OutlinedButton(onPressed: _keluar, child: const Text('Ganti foto')),
            FilledButton(onPressed: _alur.periksa, child: const Text('Coba lagi')),
          ]),
        ),
      Memeriksa() || Membaca() || Siap() => (
          'Memeriksa daun',
          const _Memeriksa() as Widget,
          const BilahAksi(anak: [
            FilledButton(onPressed: null, child: Text('Memeriksa daun…')),
          ]),
        ),
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _kembali();
      },
      child: KerangkaFoto(
        key: const Key('layar-hasil'),
        foto: FileImage(s.foto),
        labelFoto: 'Foto daun yang diperiksa',
        tagHero: tagFotoPeriksa,
        bisaDiperbesar: s is Dikenali,
        judul: judul,
        bilah: bilah,
        anak: [
          AnimatedSwitcher(
            duration: Gerak.crossfade(context),
            layoutBuilder: (kini, lama) =>
                Stack(alignment: Alignment.topCenter, children: [...lama, ?kini]),
            child: KeyedSubtree(key: ValueKey(s.runtimeType), child: isi),
          ),
        ],
      ),
    );
  }

  Widget _bilahHasil(Dikenali s) {
    final sibuk = s.simpan == StatusSimpan.menyimpan;
    if (s.simpan == StatusSimpan.tersimpan) {
      return BilahAksi(anak: [
        OutlinedButton(onPressed: _keluar, child: const Text('Periksa lagi')),
        FilledButton(
            onPressed: () => _keluar(keBeranda: true), child: const Text('Selesai')),
      ]);
    }
    return BilahAksi(
      keterangan: s.simpan == StatusSimpan.gagal
          ? Semantics(
              liveRegion: true,
              child: const Pita(
                ikon: Ikon.error,
                teks: 'Belum tersimpan. Periksa sisa penyimpanan HP, lalu coba lagi.',
                warna: _galat,
              ),
            )
          : null,
      anak: [
        OutlinedButton(onPressed: sibuk ? null : _keluar, child: const Text('Foto ulang')),
        FilledButton(
          onPressed: sibuk ? null : _alur.simpan,
          child: Text(switch (s.simpan) {
            StatusSimpan.menyimpan => 'Menyimpan…',
            StatusSimpan.gagal => 'Coba lagi',
            _ => 'Simpan hasil',
          }),
        ),
      ],
    );
  }
}

/// Label berwarna dengan titik, misalnya "Blas daun".
class LabelKondisi extends StatelessWidget {
  const LabelKondisi(this.kelas, this.label, {super.key});

  final KelasDaun kelas;
  final String label;

  @override
  Widget build(BuildContext context) {
    final warna = warnaKelas(kelas);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: warna.wadah, borderRadius: BorderRadius.circular(Bentuk.kecil)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          CircleAvatar(radius: 4, backgroundColor: warna.teks),
          Flexible(
            child: Text(label,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(color: warna.teks)),
          ),
        ],
      ),
    );
  }
}

/// Isi hasil yang dikenali, dipakai sesudah memeriksa dan saat dibuka dari Riwayat.
class IsiHasil extends StatelessWidget {
  const IsiHasil({
    super.key,
    required this.kelas,
    required this.skor,
    required this.waktu,
    required this.panduan,
    this.lahan,
    this.aksiLahan,
  });

  final KelasDaun kelas;
  final double skor;
  final DateTime waktu;
  final Panduan panduan;
  final Lahan? lahan;

  /// Tombol untuk mengganti [lahan], di bawah waktunya.
  final Widget? aksiLahan;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final lembut = teks.labelMedium!.copyWith(color: Warna.tintaLembut);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              LabelKondisi(kelas,
                  kelas == KelasDaun.daunSehat ? 'Tidak tampak gejala' : 'Dugaan penyakit'),
              Text(kelas.nama, style: teks.headlineSmall!.copyWith(fontSize: 26)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text([?lahan?.nama, '${formatTanggal(waktu)}, ${formatJam(waktu)}'].join(' · '),
            style: lembut),
        if (aksiLahan case final a?)
          Align(alignment: AlignmentDirectional.centerStart, child: a)
        else
          const SizedBox(height: 16),
        _KotakHasil(skor: skor, varietas: lahan?.varietas, umur: lahan?.umur(waktu)),
        const SizedBox(height: 8),
        Text('Skor menunjukkan keyakinan model terhadap foto ini, bukan tingkat keparahan.',
            style: lembut),
        const SizedBox(height: 12),
        const Pita(
          ikon: Ikon.info,
          teks: 'Ini dugaan dari foto, bukan diagnosis pasti. '
              'Pemeriksaan hanya untuk daun padi.',
          warna: WarnaKondisi.info,
        ),
        if (panduan.catatan case final s?) ...[
          const SizedBox(height: 8),
          Pita(ikon: Ikon.info, teks: s, warna: WarnaKondisi.hawarDaun),
        ],
        IsiPanduan(panduan, pembuka: [
          kelas == KelasDaun.daunSehat ? 'Tidak tampak gejala.' : 'Dugaan penyakit dari foto.',
          'Skor ${formatSkor(skor).replaceFirst('%', ' persen')}.',
        ]),
      ],
    );
  }
}

/// Skor, serta varietas dan umur tanaman saat diperiksa bila lahannya diketahui.
/// Berjajar bila semua isinya muat satu baris, selain itu kotaknya bersusun.
class _KotakHasil extends StatelessWidget {
  const _KotakHasil({required this.skor, this.varietas, this.umur});

  final double skor;
  final String? varietas;
  final String? umur;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final isi = [
      ('kaca_pembesar', 'Skor', formatSkor(skor)),
      if (varietas case final v?) ('padi', 'Varietas', v),
      if (umur case final u?) ('kalender', 'Umur', u.replaceFirst('ke-', '')),
    ];
    final gayaLabel = teks.labelMedium!.copyWith(color: Warna.tintaLembut);
    final gayaNilai = teks.titleLarge!.copyWith(fontSize: 19);
    double lebar(String s, TextStyle gaya) => TextPainter.computeWidth(
        text: TextSpan(text: s, style: gaya),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context));

    Widget kotak((String, String, String) k, bool berjajar) {
      final (gambar, label, nilai) = k;
      final ikon = Image.asset('assets/gambar/fluent/$gambar.png',
          width: berjajar ? 20 : 24, height: berjajar ? 20 : 24, excludeFromSemantics: true);
      return MergeSemantics(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: berjajar ? 10 : 12, vertical: 10),
          decoration: BoxDecoration(
              color: Warna.kartuTegas, borderRadius: BorderRadius.circular(Bentuk.sedang)),
          child: berjajar
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Row(spacing: 5, children: [
                      ikon,
                      Expanded(
                          child: Text(label,
                              style: gayaLabel)),
                    ]),
                    Text(nilai, style: gayaNilai),
                  ],
                )
              : Row(
                  spacing: 8,
                  children: [
                    ikon,
                    Expanded(child: Text(label, style: teks.labelLarge)),
                    Expanded(
                        child: Text(nilai, textAlign: TextAlign.end, style: teks.titleLarge)),
                  ],
                ),
        ),
      );
    }

    return LayoutBuilder(
      key: const Key('kotak-hasil'),
      builder: (context, batas) {
        final muat = (batas.maxWidth - 8 * (isi.length - 1)) / isi.length - 20;
        final berjajar = isi.length > 1 &&
            isi.every((k) => lebar(k.$2, gayaLabel) + 25 <= muat && lebar(k.$3, gayaNilai) <= muat);
        return berjajar
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [for (final k in isi) Expanded(child: kotak(k, true))],
                ),
              )
            : Column(spacing: 8, children: [for (final k in isi) kotak(k, false)]);
      },
    );
  }
}

class _BelumDikenali extends StatelessWidget {
  const _BelumDikenali();

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    Widget butir(IconData ikon, String isi) => Row(
          spacing: 10,
          children: [
            Icon(ikon, color: Warna.primer),
            Expanded(child: Text(isi, style: teks.bodyMedium)),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Kepala(
          gambar: Image.asset('assets/gambar/fluent/kaca_pembesar.png',
              width: 56, height: 56, excludeFromSemantics: true),
          judul: 'Gambar belum dapat dikenali',
          isi: 'Coba foto ulang satu daun padi dengan lebih jelas.',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Warna.kartu, borderRadius: BorderRadius.circular(Bentuk.kartu)),
          child: Column(
            spacing: 12,
            children: [
              butir(Ikon.eco, 'Satu daun memenuhi bingkai'),
              butir(Ikon.centerFocusStrong, 'Bercak terlihat dan tidak buram'),
              butir(Ikon.wbSunny, 'Cahaya terang, tanpa bayangan'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => tampilkanPanduanFoto(context),
          child: const Text('Lihat cara mengambil foto'),
        ),
      ],
    );
  }
}

class _Gagal extends StatelessWidget {
  const _Gagal();

  @override
  Widget build(BuildContext context) => _Kepala(
        gambar: CircleAvatar(
          radius: 28,
          backgroundColor: _galat.wadah,
          child: Icon(Ikon.error, size: 30, color: _galat.teks),
        ),
        judul: 'Pemeriksaan gagal dijalankan',
        isi: 'Foto Anda masih ada. Coba lagi, atau ganti dengan foto lain.',
      );
}

class _Kepala extends StatelessWidget {
  const _Kepala({required this.gambar, required this.judul, required this.isi});

  final Widget gambar;
  final String judul;
  final String isi;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 12,
            children: [
              gambar,
              Expanded(child: Text(judul, style: teks.headlineSmall!.copyWith(fontSize: 22))),
            ],
          ),
          const SizedBox(height: 12),
          Text(isi, style: teks.bodyLarge!.copyWith(color: Warna.tintaLembut)),
        ],
      ),
    );
  }
}

/// Kerangka S05 selama model berjalan.
class _Memeriksa extends StatelessWidget {
  const _Memeriksa();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
        child: Kilau(
          radius: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Balok(132, 28, radius: Bentuk.kecil),
              SizedBox(height: 10),
              Balok(190, 28),
              SizedBox(height: 10),
              Balok(130, 14),
              SizedBox(height: 18),
              Balok(double.infinity, 48, radius: Bentuk.sedang),
              SizedBox(height: 12),
              Balok(double.infinity, 14),
              SizedBox(height: 16),
              Balok(double.infinity, 62, radius: Bentuk.sedang),
              SizedBox(height: 28),
              Balok(120, 22),
              SizedBox(height: 16),
              Balok(double.infinity, 64),
            ],
          ),
        ),
      );
}
