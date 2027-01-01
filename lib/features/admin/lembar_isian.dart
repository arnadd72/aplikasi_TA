import 'package:flutter/material.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../../core/widget/lembar_pilihan.dart';
import '../panduan/draf_panduan.dart';
import 'kerangka_admin.dart';

enum AksiLangkah { simpan, naik, turun, hapus }

Future<T?> _lembar<T>(BuildContext context, Widget isi) => showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => isi,
    );

/// Menyunting satu langkah. [lama] baru berubah bila admin memilih "Selesai".
Future<AksiLangkah?> tampilkanLangkah(BuildContext context,
        {required LangkahDraf lama,
        required List<SumberDraf> sumber,
        required bool wajibSumber,
        bool baru = false,
        bool tanpaIsi = false}) =>
    _lembar(context, _LembarLangkah(lama, sumber, wajibSumber, baru, tanpaIsi));

class _Rangka extends StatelessWidget {
  const _Rangka({required this.judul, required this.anak});

  final String judul;
  final List<Widget> anak;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                const Pegangan(),
                Semantics(
                    header: true,
                    child: Text(judul, style: Theme.of(context).textTheme.titleLarge)),
                ...anak,
              ],
            ),
          ),
        ),
      );
}

final _hapusGaya = OutlinedButton.styleFrom(foregroundColor: Warna.galat);

class _LembarLangkah extends StatefulWidget {
  const _LembarLangkah(this.lama, this.sumber, this.wajibSumber, this.baru, this.tanpaIsi);

  final LangkahDraf lama;
  final List<SumberDraf> sumber;
  final bool wajibSumber;
  final bool baru;
  final bool tanpaIsi;

  @override
  State<_LembarLangkah> createState() => _LembarLangkahState();
}

class _LembarLangkahState extends State<_LembarLangkah> {
  late final _judul = TextEditingController(text: widget.lama.judul);
  late final _isi = TextEditingController(text: widget.lama.isi);
  late SumberDraf? _sumber = widget.lama.sumber;
  bool _kosong = false;

  @override
  void dispose() {
    _judul.dispose();
    _isi.dispose();
    super.dispose();
  }

  void _tutup(AksiLangkah a) {
    if (_judul.text.trim().isEmpty && a != AksiLangkah.hapus) {
      return setState(() => _kosong = true);
    }
    if (a != AksiLangkah.hapus) {
      widget.lama
        ..judul = _judul.text.trim()
        ..isi = _isi.text.trim()
        ..sumber = _sumber;
    }
    Navigator.pop(context, a);
  }

  Future<void> _pilihSumber() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final s = await tampilkanPilihan(context, 'Sumber anjuran',
        [for (final s in widget.sumber) (s, '${s.judul} (${s.lembaga})', null)],
        terpilih: _sumber);
    if (s != null && mounted) setState(() => _sumber = s);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return _Rangka(
      judul: widget.baru ? 'Tambah anjuran' : 'Ubah anjuran',
      anak: [
        IsianAdmin(
          key: const Key('judul-langkah'),
          label: 'Anjuran',
          pengendali: _judul,
          maks: 160,
          baris: 3,
          galat: _kosong ? 'Anjuran belum diisi' : null,
        ),
        if (!widget.tanpaIsi)
          IsianAdmin(
              key: const Key('isi-langkah'),
              label: 'Penjelasan (opsional)',
              pengendali: _isi,
              maks: 600,
              baris: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text(widget.wajibSumber ? 'Sumber' : 'Sumber (opsional)',
                style: teks.labelLarge!.copyWith(fontSize: 14, height: 20 / 14)),
            OutlinedButton(
              key: const Key('pilih-sumber'),
              onPressed: widget.sumber.isEmpty ? null : _pilihSumber,
              style: OutlinedButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Bentuk.sedang))),
              child: Text(
                  widget.sumber.isEmpty
                      ? 'Tambah dulu di bagian Sumber'
                      : _sumber == null
                          ? 'Pilih sumber'
                          : '${_sumber!.judul} (${_sumber!.lembaga})',
                  style: teks.bodyMedium),
            ),
          ],
        ),
        if (!widget.baru)
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                  onPressed: () => _tutup(AksiLangkah.naik),
                  icon: const Icon(Ikon.arrowUpward, size: 20),
                  label: const Text('Naikkan')),
              TextButton.icon(
                  onPressed: () => _tutup(AksiLangkah.turun),
                  icon: const Icon(Ikon.arrowDownward, size: 20),
                  label: const Text('Turunkan')),
            ],
          ),
        FilledButton(onPressed: () => _tutup(AksiLangkah.simpan), child: const Text('Selesai')),
        if (!widget.baru)
          OutlinedButton(
              onPressed: () => _tutup(AksiLangkah.hapus),
              style: _hapusGaya,
              child: const Text('Hapus anjuran')),
      ],
    );
  }
}

/// True bila [sumber] diubah, false bila admin memilih menghapusnya.
Future<bool?> tampilkanSumberDraf(BuildContext context, SumberDraf sumber,
        {bool baru = false}) =>
    _lembar(context, _LembarSumberDraf(sumber, baru));

class _LembarSumberDraf extends StatefulWidget {
  const _LembarSumberDraf(this.sumber, this.baru);

  final SumberDraf sumber;
  final bool baru;

  @override
  State<_LembarSumberDraf> createState() => _LembarSumberDrafState();
}

class _LembarSumberDrafState extends State<_LembarSumberDraf> {
  late final _judul = TextEditingController(text: widget.sumber.judul);
  late final _lembaga = TextEditingController(text: widget.sumber.lembaga);
  late final _tahun = TextEditingController(text: '${widget.sumber.tahun ?? ''}');
  late final _tautan = TextEditingController(text: widget.sumber.tautan);
  late bool _resmi = widget.sumber.resmi;
  bool _diperiksa = false;

  @override
  void dispose() {
    for (final c in [_judul, _lembaga, _tahun, _tautan]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _tahunSah =>
      _tahun.text.trim().isEmpty || RegExp(r'^(19|20)\d\d$').hasMatch(_tahun.text.trim());

  SumberDraf get _hasil => SumberDraf(
      judul: _judul.text.trim(),
      lembaga: _lembaga.text.trim(),
      tahun: int.tryParse(_tahun.text.trim()),
      tautan: _tautan.text.trim(),
      resmi: _resmi);

  bool get _tautanSah =>
      (SumberDraf(judul: '-', lembaga: '-', tautan: _tautan.text.trim())).lengkap;

  void _selesai() {
    setState(() => _diperiksa = true);
    if (!_hasil.lengkap || !_tahunSah) return;
    final h = _hasil;
    widget.sumber
      ..judul = h.judul
      ..lembaga = h.lembaga
      ..tahun = h.tahun
      ..tautan = h.tautan
      ..resmi = h.resmi;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    String? wajib(TextEditingController c) =>
        _diperiksa && c.text.trim().isEmpty ? 'Belum diisi' : null;
    return _Rangka(
      judul: widget.baru ? 'Tambah sumber' : 'Ubah sumber',
      anak: [
        IsianAdmin(
            key: const Key('judul-sumber'),
            label: 'Judul',
            pengendali: _judul,
            maks: 200,
            baris: 3,
            galat: wajib(_judul)),
        IsianAdmin(
            key: const Key('lembaga-sumber'),
            label: 'Penulis atau lembaga',
            pengendali: _lembaga,
            maks: 120,
            galat: wajib(_lembaga)),
        IsianAdmin(
            key: const Key('tahun-sumber'),
            label: 'Tahun (opsional)',
            pengendali: _tahun,
            maks: 4,
            papan: TextInputType.number,
            galat: _diperiksa && !_tahunSah ? 'Isi dengan tahun, misalnya 2024' : null),
        IsianAdmin(
            key: const Key('tautan-sumber'),
            label: 'Tautan',
            pengendali: _tautan,
            maks: 500,
            papan: TextInputType.url,
            kapital: TextCapitalization.none,
            galat: _diperiksa && !_tautanSah ? 'Isi dengan alamat https://…' : null),
        SwitchListTile(
          value: _resmi,
          onChanged: (v) => setState(() => _resmi = v),
          contentPadding: EdgeInsets.zero,
          title: const Text('Sumber resmi'),
          subtitle: const Text('Terbitan pemerintah, misalnya Dinas Pertanian. '
              'Wajib untuk pengendalian kimia.'),
        ),
        FilledButton(onPressed: _selesai, child: const Text('Selesai')),
        if (!widget.baru)
          OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: _hapusGaya,
              child: const Text('Hapus sumber')),
      ],
    );
  }
}
