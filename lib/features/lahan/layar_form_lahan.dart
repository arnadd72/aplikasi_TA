import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../../core/widget/lembar_pilihan.dart';
import '../../core/widget/segmen.dart';
import '../../core/widget/tanya.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import '../deteksi/kamera.dart';
import 'kartu_lahan.dart';
import 'lahan.dart';

const List<String> _saranVarietas = ['IR64', 'Ciherang', 'Inpari 32'];

/// Menambah lahan, atau mengubah [lama].
Future<void> bukaFormLahan(BuildContext context, [Lahan? lama]) =>
    Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute(
        fullscreenDialog: true, builder: (_) => LayarFormLahan(lama: lama)));

/// S19 Form lahan. Hanya nama yang wajib (PRD P02).
class LayarFormLahan extends ConsumerStatefulWidget {
  const LayarFormLahan({super.key, this.lama});

  final Lahan? lama;

  @override
  ConsumerState<LayarFormLahan> createState() => _LayarFormLahanState();
}

class _LayarFormLahanState extends ConsumerState<LayarFormLahan> {
  late final TextEditingController _nama;
  late final TextEditingController _luas;
  late final TextEditingController _varietas;
  late final TextEditingController _catatan;
  final _fokusNama = FocusNode();
  final _fokusLuas = FocusNode();
  File? _foto;
  DateTime? _tanam;
  bool _ha = false;

  bool _namaKosong = false;
  bool _luasSalah = false;
  bool _menyimpan = false;
  bool _gagal = false;

  /// Untuk mengetahui apakah ada isian yang akan hilang bila form ditutup.
  Object get _isian => (
        _nama.text.trim(),
        _luas.text.trim(),
        _ha,
        _varietas.text.trim(),
        _catatan.text.trim(),
        _tanam,
        _foto?.path,
      );
  late final Object _awal;

  @override
  void initState() {
    super.initState();
    final l = widget.lama;
    final m2 = l?.luasM2;
    // Hanya luas yang tepat dalam ha, supaya angkanya tidak berubah saat disimpan.
    _ha = m2 != null && m2 >= 10000 && m2 % 100 == 0;
    _nama = TextEditingController(text: l?.nama);
    _luas = TextEditingController(text: m2 == null ? '' : _angka(_ha ? m2 / 10000 : m2));
    _varietas = TextEditingController(text: l?.varietas);
    _catatan = TextEditingController(text: l?.catatan);
    _tanam = l?.tanggalTanam;
    _foto = l?.foto;
    _awal = _isian;
    for (final c in [_nama, _luas, _varietas, _catatan]) {
      c.addListener(_saatDiisi);
    }
  }

  static String _angka(double x) =>
      x == x.roundToDouble() ? '${x.toInt()}' : '$x'.replaceFirst('.', ',');

  void _saatDiisi() => setState(() {
        if (_nama.text.trim().isNotEmpty) _namaKosong = false;
        if (_luas.text.trim().isEmpty || _bacaLuas() != null) _luasSalah = false;
      });

  double? _bacaLuas() => uraiLuas(_luas.text, ha: _ha);

  @override
  void dispose() {
    for (final c in [_nama, _luas, _varietas, _catatan]) {
      c.dispose();
    }
    _fokusNama.dispose();
    _fokusLuas.dispose();
    super.dispose();
  }

  Future<void> _tutup() async {
    if (_menyimpan) return;
    final buang = await tanya(context,
        judul: 'Buang isian ini?',
        isi: widget.lama == null
            ? 'Lahan ini belum disimpan.'
            : 'Perubahan lahan ini belum disimpan.',
        aksi: 'Buang');
    if (buang && mounted) Navigator.pop(context);
  }

  Future<void> _pilihFoto() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final kamera = await tampilkanPilihan(context, 'Foto lahan',
        const [(true, 'Ambil dengan kamera', null), (false, 'Pilih dari galeri', null)]);
    if (kamera == null || !mounted) return;
    final sumber = ref.read(sumberFotoProvider);
    try {
      final foto = await (kamera ? sumber.dariKamera() : sumber.dariGaleri());
      if (foto != null && mounted) setState(() => _foto = foto);
    } catch (e) {
      debugPrint('Foto lahan gagal dipilih: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(kamera
              ? 'Kamera tidak bisa dibuka. Periksa izin kamera, atau pilih dari galeri.'
              : 'Galeri tidak bisa dibuka.')));
    }
  }

  Future<void> _pilihTanggal() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final kini = ref.read(jamProvider)();
    final t = await showDatePicker(
      context: context,
      initialDate: _tanam == null || _tanam!.isAfter(kini) ? kini : _tanam,
      firstDate: DateTime(2000),
      lastDate: kini,
      helpText: 'Tanggal tanam',
      confirmText: 'Pilih',
    );
    if (t != null && mounted) setState(() => _tanam = t);
  }

  Future<void> _simpan() async {
    final luas = _bacaLuas();
    setState(() {
      _namaKosong = _nama.text.trim().isEmpty;
      _luasSalah = _luas.text.trim().isNotEmpty && luas == null;
    });
    if (_namaKosong) return _fokusNama.requestFocus();
    if (_luasSalah) return _fokusLuas.requestFocus();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _menyimpan = true);
    String? isi(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    try {
      await ref.read(lahanRepositoryProvider).simpan(Lahan(
            id: widget.lama?.id ?? '${DateTime.now().microsecondsSinceEpoch}',
            nama: _nama.text.trim(),
            varietas: isi(_varietas),
            luasM2: luas,
            tanggalTanam: _tanam,
            catatan: isi(_catatan),
            foto: _foto,
          ));
    } catch (e) {
      debugPrint('Lahan gagal disimpan: $e');
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = true;
      });
      return;
    }
    if (!mounted) return;
    ref.invalidate(lahanProvider);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _isian == _awal && !_menyimpan,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _tutup();
      },
      child: Scaffold(
        key: const Key('layar-form-lahan'),
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.maybePop(context),
            tooltip: 'Tutup',
            icon: const Icon(Ikon.close),
          ),
          titleSpacing: 0,
          title: Text(widget.lama == null ? 'Tambah lahan' : 'Ubah lahan'),
        ),
        // Bilah tombol di dalam body supaya tetap di atas papan ketik.
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Bentuk.margin, 4, Bentuk.margin, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: _bidang(),
                ),
              ),
            ),
            BilahAksi(
              keterangan: _gagal && !_menyimpan
                  ? Semantics(
                      liveRegion: true,
                      child: const Pita(
                        ikon: Ikon.error,
                        teks: 'Belum tersimpan. Periksa sisa penyimpanan HP, lalu coba lagi.',
                        warna: WarnaKondisi.galat,
                      ),
                    )
                  : null,
              anak: [
                FilledButton(
                  onPressed: _menyimpan ? null : _simpan,
                  child: Text(_menyimpan ? 'Menyimpan…' : 'Simpan lahan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _bidang() {
    final teks = Theme.of(context).textTheme;
    final varietas = _varietas.text.trim().toLowerCase();
    return [
      _Bidang(
        label: 'Nama lahan',
        wajib: true,
        anak: _isianTeks('nama', _nama,
            fokus: _fokusNama,
            maks: panjangNamaLahanMaks,
            contoh: 'Contoh: Sawah Lor',
            galat: _namaKosong ? 'Nama lahan wajib diisi' : null),
      ),
      _Bidang(label: 'Foto', gabung: false, anak: _isianFoto()),
      _Bidang(
        label: 'Luas',
        gabung: false,
        anak: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: Semantics(
                label: 'Luas',
                child: _isianTeks('luas', _luas,
                    fokus: _fokusLuas,
                    maks: 10,
                    papan: const TextInputType.numberWithOptions(decimal: true),
                    galat: _luasSalah ? 'Isi dengan angka, misalnya 3000' : null),
              ),
            ),
            SizedBox(
              width: 130,
              child: Segmen(
                pilihan: const [(false, 'm²'), (true, 'ha')],
                terpilih: _ha,
                pilih: (v) {
                  _ha = v;
                  _saatDiisi();
                },
              ),
            ),
          ],
        ),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          _Bidang(
            label: 'Varietas',
            anak: _isianTeks('varietas', _varietas, maks: 30),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final v in _saranVarietas)
                if (v.toLowerCase() != varietas)
                  OutlinedButton(
                    onPressed: () => _varietas.text = v,
                    style: gayaChip(context),
                    child: Text(v),
                  ),
            ],
          ),
        ],
      ),
      _Bidang(label: 'Tanggal tanam', gabung: false, anak: _isianTanggal(teks)),
      _Bidang(
        label: 'Catatan',
        anak: _isianTeks('catatan', _catatan, maks: 200, baris: 3),
      ),
    ];
  }

  Widget _isianTeks(String kunci, TextEditingController c,
      {FocusNode? fokus,
      required int maks,
      String? contoh,
      String? galat,
      TextInputType? papan,
      int baris = 1}) {
    final teks = Theme.of(context).textTheme;
    return TextField(
      key: Key('isian-$kunci'),
      controller: c,
      focusNode: fokus,
      readOnly: _menyimpan,
      maxLength: maks,
      minLines: 1,
      maxLines: baris,
      keyboardType: papan,
      textCapitalization: TextCapitalization.sentences,
      style: teks.bodyLarge,
      decoration: InputDecoration(
        hintText: contoh,
        counterText: '',
        error: galat == null
            ? null
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  const Icon(Ikon.error, size: 18, color: Warna.galat),
                  Expanded(
                    child: Text(galat,
                        style: teks.labelMedium!.copyWith(fontSize: 14, color: Warna.galat)),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _isianFoto() {
    if (_foto case final f?) {
      return Row(
        spacing: 12,
        children: [
          GambarLahan(f, lebar: 104, tinggi: 80),
          Expanded(
            child: Wrap(
              spacing: 4,
              children: [
                TextButton(onPressed: _pilihFoto, child: const Text('Ganti foto')),
                TextButton(
                  onPressed: () => setState(() => _foto = null),
                  style: TextButton.styleFrom(foregroundColor: Warna.galat),
                  child: const Text('Hapus foto'),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return OutlinedButton.icon(
      onPressed: _pilihFoto,
      style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Bentuk.sedang))),
      icon: const Icon(Ikon.addAPhoto),
      label: const Text('Tambah foto'),
    );
  }

  Widget _isianTanggal(TextTheme teks) {
    final t = _tanam;
    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: Semantics(
            label: 'Tanggal tanam',
            child: OutlinedButton(
              key: const Key('isian-tanggal'),
              onPressed: _pilihTanggal,
              style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Bentuk.sedang)),
                  padding: const EdgeInsets.symmetric(horizontal: 15)),
              child: Row(
                children: [
                  Expanded(
                    child: Text(t == null ? 'Pilih tanggal' : formatTanggal(t),
                        style: teks.bodyLarge!
                            .copyWith(color: t == null ? Warna.tintaLembut : null)),
                  ),
                  const Icon(Ikon.calendarMonth),
                ],
              ),
            ),
          ),
        ),
        if (t != null)
          IconButton(
            onPressed: () => setState(() => _tanam = null),
            tooltip: 'Hapus tanggal',
            icon: const Icon(Ikon.close),
          ),
      ],
    );
  }
}

/// Label yang menetap di atas bidang. [gabung] membuat TalkBack membacakannya
/// bersama bidangnya; bidang dengan beberapa tombol memberi labelnya sendiri.
class _Bidang extends StatelessWidget {
  const _Bidang(
      {required this.label, required this.anak, this.wajib = false, this.gabung = true});

  final String label;
  final Widget anak;
  final bool wajib;
  final bool gabung;

  @override
  Widget build(BuildContext context) {
    final gaya =
        Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 14, height: 20 / 14);
    final isi = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text.rich(
          TextSpan(text: label, children: [
            if (!wajib)
              TextSpan(
                  text: ' (opsional)',
                  style: gaya.copyWith(fontWeight: FontWeight.w500, color: Warna.tintaLembut)),
          ]),
          style: gaya,
        ),
        anak,
      ],
    );
    return gabung ? MergeSemantics(child: isi) : isi;
  }
}
