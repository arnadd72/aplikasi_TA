import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../../core/widget/lembar_pilihan.dart';
import '../../core/widget/tanya.dart';
import '../deteksi/kamera.dart';
import '../deteksi/kelas_daun.dart';
import '../panduan/draf_panduan.dart';
import '../panduan/panduan.dart';
import '../panduan/sinkron.dart';
import 'data_admin.dart';
import 'kerangka_admin.dart';
import 'layanan_admin.dart';
import 'layar_dasbor.dart' show FotoAdmin;
import 'layar_terbitkan.dart';
import 'lembar_isian.dart';

/// A03 Editor panduan. Petani tetap melihat versi terbit sampai draf diterbitkan.
class LayarEditor extends ConsumerStatefulWidget {
  const LayarEditor(this.kondisi, {super.key});

  final KondisiAdmin kondisi;

  @override
  ConsumerState<LayarEditor> createState() => _LayarEditorState();
}

class _LayarEditorState extends ConsumerState<LayarEditor> {
  late final DrafPanduan _draf;
  late String _tersimpan;
  final _gulir = ScrollController();
  bool _sibuk = false;

  /// Naik setelah berkas gambar selesai diunduh, supaya fotonya digambar ulang.
  int _unduhan = 0;

  PanduanTerbit get _terbit => widget.kondisi.terbit;
  KelasDaun get _kelas => widget.kondisi.kelas;
  bool get _sehat => _kelas == KelasDaun.daunSehat;
  bool get _berubah => jsonEncode(_draf.keJson()) != _tersimpan;

  @override
  void initState() {
    super.initState();
    _draf = salinDraf(widget.kondisi.draf?.isi ?? _terbit.isi, _kelas);
    _tersimpan = jsonEncode(_draf.keJson());
    _lengkapiFoto();
  }

  /// Foto yang diunggah admin lain belum tentu ada di HP ini.
  Future<void> _lengkapiFoto() async {
    final sumber = ref.read(sumberKontenProvider);
    final unggahan = [for (final g in _draf.gambar) if (g.fileId != null) g];
    if (sumber == null || unggahan.isEmpty) return;
    try {
      final n = await MesinSinkron(
              sumber, ref.read(panduanRepositoryProvider), ref.read(folderPanduanProvider))
          .lengkapiGambar(unggahan);
      if (n > 0 && mounted) setState(() => _unduhan++);
    } catch (e) {
      debugPrint('Foto draf belum bisa diunduh: ${e.runtimeType}');
    }
  }

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final pesan = ScaffoldMessenger.of(context)..clearSnackBars();
    setState(() => _sibuk = true);
    final isi = _draf.keJson();
    try {
      await ref.read(layananAdminProvider)!.simpanDraf(_kelas, isi, _terbit.versi);
      _tersimpan = jsonEncode(isi);
      ref.invalidate(dasborProvider);
      pesan.showSnackBar(const SnackBar(
          content: Text('Draf tersimpan. Petani masih melihat versi sebelumnya.')));
    } catch (e) {
      if (e is HakDicabut) ref.read(aksesAdminProvider.notifier).periksa();
      pesan.showSnackBar(SnackBar(content: Text(sebabGagal(e))));
    }
    if (mounted) setState(() => _sibuk = false);
  }

  Future<void> _pratinjau() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_draf.kekurangan().isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Lengkapi dulu bagian yang ditandai merah.')));
      await _gulir.animateTo(0, duration: Gerak.sedang, curve: Curves.easeOut);
      return;
    }
    final terbit = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
            builder: (_) => LayarTerbitkan(draf: _draf, terbit: _terbit)));
    if (!mounted) return;
    if (terbit == true) {
      _tersimpan = jsonEncode(_draf.keJson());
      Navigator.pop(context);
    } else {
      setState(() {}); // Gambar yang sudah terunggah kini punya ID.
    }
  }

  Future<void> _tutup() async {
    if (_sibuk) return;
    final buang = await tanya(context,
        judul: 'Buang perubahan?',
        isi: 'Perubahan sejak draf terakhir disimpan akan hilang.',
        aksi: 'Buang',
        bahaya: true);
    if (buang && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final kurang = _draf.kekurangan();
    final tertinggal =
        widget.kondisi.draf != null && widget.kondisi.draf!.versiDasar != _terbit.versi;
    return PopScope(
      canPop: !_berubah && !_sibuk,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _tutup();
      },
      child: KerangkaAdmin(
        key: const Key('layar-editor'),
        judul: _kelas.nama,
        awalan: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Tutup',
          icon: const Icon(Ikon.close),
        ),
        isi: SingleChildScrollView(
          key: const Key('gulir-editor'),
          controller: _gulir,
          padding: const EdgeInsets.fromLTRB(Bentuk.margin, 8, Bentuk.margin, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (kurang.isNotEmpty)
                Semantics(
                  liveRegion: true,
                  child: Pita(
                      ikon: Ikon.error,
                      teks: '${kurang.length} bagian perlu dilengkapi sebelum bisa '
                          'dipublikasikan: ${kurang.keys.map((b) => b.judul).join(', ')}.',
                      warna: WarnaKondisi.galat),
                ),
              if (tertinggal)
                Pita(
                    ikon: Ikon.warning,
                    teks: 'Versi ${_terbit.versi} sudah terbit setelah draf ini dibuat. '
                        'Menerbitkan draf ini akan menggantikannya. Periksa daftar '
                        'perubahannya di Pratinjau.',
                    warna: WarnaKondisi.peringatanMutu),
              ..._bagian(kurang),
            ],
          ),
        ),
        bilah: BilahAksi(anak: [
          OutlinedButton(
              onPressed: _sibuk || !_berubah ? null : _simpan,
              child: Text(_sibuk ? 'Menyimpan…' : 'Simpan draf')),
          FilledButton(onPressed: _sibuk ? null : _pratinjau, child: const Text('Pratinjau')),
        ]),
      ),
    );
  }

  List<Widget> _bagian(Map<BagianDraf, String> kurang) {
    Widget kartu(BagianDraf b, List<Widget> anak, {String? judul, bool buka = false}) =>
        _Bagian(
            key: Key('bagian-${b.name}'),
            judul: judul ?? b.judul,
            kurang: kurang[b],
            buka: buka,
            anak: anak);
    return [
      kartu(BagianDraf.gambar, _gambar(),
          judul: 'Gambar (${_draf.gambar.length} dari $gambarMaks)', buka: true),
      kartu(BagianDraf.ciri, [
        _teks('Deskripsi singkat', _draf.ciri, (s) => _draf.ciri = s, maks: 300),
        _teks('Catatan (opsional)', _draf.catatan, (s) => _draf.catatan = s, maks: 300),
      ]),
      kartu(
          BagianDraf.gejala,
          [
            _teks(_sehat ? 'Ciri daun sehat' : 'Gejala', _draf.gejala,
                (s) => _draf.gejala = s,
                maks: 1000, baris: 8),
          ],
          judul: _sehat ? 'Ciri sehat' : null),
      kartu(BagianDraf.penanganan, _langkah(_draf.penanganan, 'Tambah langkah'),
          judul: _sehat ? 'Pemeliharaan' : null, buka: true),
      kartu(BagianDraf.pencegahan, [
        _teks('Pengantar (opsional)', _draf.pengantarPencegahan,
            (s) => _draf.pengantarPencegahan = s,
            maks: 500),
        ..._langkah(_draf.pencegahan, 'Tambah pencegahan', tanpaIsi: true),
      ]),
      if (!_sehat) ...[
        kartu(BagianDraf.kimia, [
          const Pita(
              ikon: Ikon.info,
              teks: 'Boleh kosong. Jika diisi, setiap anjuran wajib memakai sumber resmi, '
                  'misalnya Dinas Pertanian.',
              warna: WarnaKondisi.info),
          ..._langkah(_draf.kimia, 'Tambah anjuran'),
        ]),
        kartu(BagianDraf.penyebab, [
          _teks('Kemungkinan penyebab', _draf.penyebab, (s) => _draf.penyebab = s,
              maks: 1000, baris: 8),
        ]),
      ],
      kartu(BagianDraf.bantuan, [
        _teks('Kapan minta bantuan (opsional)', _draf.bantuan, (s) => _draf.bantuan = s,
            maks: 500, baris: 6),
      ]),
      kartu(BagianDraf.sumber, _sumber()),
    ];
  }

  Widget _teks(String label, String isi, ValueChanged<String> ubah,
          {required int maks, int baris = 5}) =>
      _IsianTeks(
          key: ValueKey(label),
          label: label,
          isi: isi,
          maks: maks,
          baris: baris,
          ubah: (s) => setState(() => ubah(s)));

  // Gambar ---------------------------------------------------------------------

  List<Widget> _gambar() {
    final teks = Theme.of(context).textTheme;
    final pudar = teks.bodyMedium!.copyWith(fontSize: 14, color: Warna.tintaLembut);
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          for (var i = 0; i < gambarMaks; i++)
            Expanded(
              child: i < _draf.gambar.length
                  ? _slot(i, teks)
                  : i == _draf.gambar.length
                      ? AspectRatio(
                          aspectRatio: 1,
                          child: OutlinedButton(
                            key: const Key('tambah-gambar'),
                            onPressed: _sibuk ? null : () => _pilihFoto(null),
                            style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.all(4),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10))),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 4,
                                children: [Icon(Ikon.addAPhoto), Text('Tambah')],
                              ),
                            ),
                          ),
                        )
                      : const SizedBox(),
            ),
        ],
      ),
      Text(
          _draf.gambar.length == gambarMaks
              ? 'Sudah $gambarMaks foto. Ketuk salah satu untuk menggantinya.'
              : 'Ketuk foto untuk mengganti, memindah atau menghapusnya.',
          style: pudar),
      _teks('Asal foto', _draf.kreditGambar, (s) => _draf.kreditGambar = s, maks: 400),
    ];
  }

  Widget _slot(int i, TextTheme teks) {
    final g = _draf.gambar[i];
    final jenis = g.jenis.label(_kelas);
    return Semantics(
      button: true,
      label: 'Foto ${i + 1}, $jenis. Ubah',
      excludeSemantics: true,
      onTap: _sibuk ? null : () => _ubahFoto(i),
      child: InkWell(
        key: Key('gambar-$i'),
        onTap: _sibuk ? null : () => _ubahFoto(i),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          spacing: 4,
          children: [
            AspectRatio(
                aspectRatio: 1, child: FotoAdmin(g, key: ValueKey((g.berkas, _unduhan)))),
            Text(jenis,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: teks.labelMedium),
          ],
        ),
      ),
    );
  }

  Future<void> _ubahFoto(int i) async {
    final g = _draf.gambar[i];
    final lain = g.jenis == JenisGambar.gejala ? JenisGambar.penanganan : JenisGambar.gejala;
    final pilihan = await tampilkanPilihan(context, 'Foto ${i + 1}', [
      ('ganti', 'Ganti gambar', null),
      ('jenis', 'Jadikan foto ${lain.label(_kelas).toLowerCase()}', null),
      if (i > 0) ('kiri', 'Pindah ke kiri', null),
      if (i < _draf.gambar.length - 1) ('kanan', 'Pindah ke kanan', null),
      ('hapus', 'Hapus gambar', Warna.galat),
    ]);
    if (pilihan == null || !mounted) return;
    if (pilihan == 'ganti') return _pilihFoto(i);
    setState(() {
      switch (pilihan) {
        case 'jenis':
          _draf.gambar[i] = g.salin(jenis: lain);
        case 'kiri':
          _draf.gambar.insert(i - 1, _draf.gambar.removeAt(i));
        case 'kanan':
          _draf.gambar.insert(i + 1, _draf.gambar.removeAt(i));
        case 'hapus':
          _draf.gambar.removeAt(i);
      }
    });
  }

  /// Menambah foto, atau mengganti foto ke-[ganti].
  Future<void> _pilihFoto(int? ganti) async {
    final pesan = ScaffoldMessenger.of(context)..clearSnackBars();
    final String nama;
    setState(() => _sibuk = true);
    try {
      final foto = await ref.read(sumberFotoProvider).dariGaleri();
      if (foto == null) return;
      final jpg = await ref.read(siapkanGambarProvider)(foto);
      nama = simpanGambar(ref.read(folderPanduanProvider), jpg);
    } catch (e) {
      debugPrint('Foto panduan gagal disiapkan: $e');
      pesan.showSnackBar(const SnackBar(
          content: Text('Foto ini tidak bisa dipakai. Pilih foto lain.')));
      return;
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
    if (!mounted) return;
    if (_draf.gambar.any((g) => g.berkas == nama)) {
      pesan.showSnackBar(const SnackBar(content: Text('Foto ini sudah ada di panduan.')));
      return;
    }
    final jenis = ganti != null
        ? _draf.gambar[ganti].jenis
        : await tampilkanPilihan(context, 'Foto ini menunjukkan apa?',
            [for (final j in JenisGambar.values) (j, j.label(_kelas), null)]);
    if (jenis == null || !mounted) return;
    final baru = GambarPanduan(berkas: nama, jenis: jenis);
    setState(() => ganti == null ? _draf.gambar.add(baru) : _draf.gambar[ganti] = baru);
    pesan.showSnackBar(const SnackBar(
        content: Text('Foto dipasang. Periksa juga tulisan Asal foto.')));
  }

  // Langkah dan sumber -----------------------------------------------------------

  List<Widget> _langkah(List<LangkahDraf> daftar, String tambah, {bool tanpaIsi = false}) {
    final teks = Theme.of(context).textTheme;
    final wajib = !_sehat;
    Future<void> buka(LangkahDraf l) async {
      final hasil = await tampilkanLangkah(context,
          lama: l, sumber: _draf.sumber, wajibSumber: wajib, tanpaIsi: tanpaIsi);
      if (hasil == null || !mounted) return;
      final i = daftar.indexOf(l);
      setState(() {
        switch (hasil) {
          case AksiLangkah.hapus:
            daftar.removeAt(i);
          case AksiLangkah.naik when i > 0:
            daftar.insert(i - 1, daftar.removeAt(i));
          case AksiLangkah.turun when i < daftar.length - 1:
            daftar.insert(i + 1, daftar.removeAt(i));
          case _:
            break; // Isinya sudah berubah di tempat.
        }
      });
    }

    return [
      ReorderableListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        onReorder: (dari, ke) =>
            setState(() => daftar.insert(ke > dari ? ke - 1 : ke, daftar.removeAt(dari))),
        children: [
          for (final (i, l) in daftar.indexed)
            Material(
              key: ObjectKey(l),
              color: Warna.permukaan,
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: i,
                    child: const SizedBox.square(
                        dimension: 40,
                        child: Icon(Ikon.dragIndicator, color: Warna.tintaLembut)),
                  ),
                  Expanded(
                    child: MergeSemantics(
                      child: Semantics(
                        button: true,
                        child: InkWell(
                          onTap: () => buka(l),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              spacing: 8,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${i + 1}. ${l.judul}',
                                          style: teks.labelLarge!.copyWith(fontSize: 15)),
                                      Text(
                                        l.sumber == null
                                            ? wajib
                                                ? 'Pilih sumber'
                                                : 'Tanpa sumber'
                                            : 'Sumber: ${l.sumber!.lembaga}',
                                        style: teks.bodyMedium!.copyWith(
                                            fontSize: 14,
                                            color: l.sumber == null && wajib
                                                ? Warna.galat
                                                : Warna.tintaLembut),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Ikon.edit, size: 20, color: Warna.tintaLembut),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () async {
            final baru = LangkahDraf();
            final hasil = await tampilkanLangkah(context,
                lama: baru,
                baru: true,
                sumber: _draf.sumber,
                wajibSumber: wajib,
                tanpaIsi: tanpaIsi);
            if (hasil == AksiLangkah.simpan && mounted) setState(() => daftar.add(baru));
          },
          icon: const Icon(Ikon.add),
          label: Text(tambah),
        ),
      ),
    ];
  }

  List<Widget> _sumber() {
    final teks = Theme.of(context).textTheme;
    return [
      for (final s in _draf.sumber)
        MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: () => _ubahSumber(s),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.judul, style: teks.labelLarge!.copyWith(fontSize: 15)),
                          Text(
                              [
                                s.lembaga,
                                if (s.tahun case final t?) '$t',
                                if (s.resmi) 'Resmi',
                                if (!s.lengkap) 'Belum lengkap',
                              ].join(' · '),
                              style: teks.bodyMedium!.copyWith(
                                  fontSize: 14,
                                  color: s.lengkap ? Warna.tintaLembut : Warna.galat)),
                        ],
                      ),
                    ),
                    const Icon(Ikon.edit, size: 20, color: Warna.tintaLembut),
                  ],
                ),
              ),
            ),
          ),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () async {
            final s = SumberDraf();
            if (await tampilkanSumberDraf(context, s, baru: true) == true && mounted) {
              setState(() => _draf.sumber.add(s));
            }
          },
          icon: const Icon(Ikon.add),
          label: const Text('Tambah sumber'),
        ),
      ),
    ];
  }

  Future<void> _ubahSumber(SumberDraf s) async {
    final simpan = await tampilkanSumberDraf(context, s);
    if (simpan == null || !mounted) return;
    if (simpan) return setState(() {});
    final dipakai = [..._draf.penanganan, ..._draf.pencegahan, ..._draf.kimia]
        .where((l) => identical(l.sumber, s))
        .length;
    if (dipakai > 0 &&
        !await tanya(context,
            judul: 'Hapus sumber ini?',
            isi: 'Sumber ini dipakai $dipakai anjuran. Anjuran itu perlu sumber lain '
                'sebelum bisa diterbitkan.',
            aksi: 'Hapus',
            bahaya: true)) {
      return;
    }
    if (mounted) setState(() => _draf.hapusSumber(s));
  }
}

class _IsianTeks extends StatefulWidget {
  const _IsianTeks(
      {super.key,
      required this.label,
      required this.isi,
      required this.maks,
      required this.baris,
      required this.ubah});

  final String label;
  final String isi;
  final int maks;
  final int baris;
  final ValueChanged<String> ubah;

  @override
  State<_IsianTeks> createState() => _IsianTeksState();
}

class _IsianTeksState extends State<_IsianTeks> {
  late final _c = TextEditingController(text: widget.isi);

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (_c.text != widget.isi) widget.ubah(_c.text);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IsianAdmin(
      label: widget.label, pengendali: _c, maks: widget.maks, baris: widget.baris);
}

/// Bagian buka-tutup. Yang kurang ditandai merah dengan sebabnya dan dibuka sendiri.
class _Bagian extends StatelessWidget {
  const _Bagian(
      {super.key,
      required this.judul,
      required this.anak,
      required this.buka,
      this.kurang});

  final String judul;
  final String? kurang;
  final bool buka;
  final List<Widget> anak;

  @override
  Widget build(BuildContext context) => KartuAdmin(
        sisipan: EdgeInsets.zero,
        anak: ExpansionTile(
          title: Text(kurang == null ? judul : '$judul · $kurang',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(color: kurang == null ? null : Warna.galat)),
          initiallyExpanded: buka || kurang != null,
          trailing: const Icon(Ikon.expandMore, color: Warna.tintaLembut),
          // Isian yang sedang diketik tidak hilang saat bagiannya ditutup.
          maintainState: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          shape: const Border(),
          collapsedShape: const Border(),
          children: [
            Column(
                crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: anak),
          ],
        ),
      );
}
