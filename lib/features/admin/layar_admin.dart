import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import '../../core/widget/pesan_kosong.dart';
import 'data_admin.dart';
import 'kerangka_admin.dart';
import 'layanan_admin.dart';
import 'layar_dasbor.dart';

/// Pintu mode admin. Hak diperiksa ke server saat dibuka dan saat kembali dari
/// latar belakang; pengelolaan hanya tampil bila server mengizinkan (PRD bagian 2).
class LayarAdmin extends ConsumerStatefulWidget {
  const LayarAdmin({super.key});

  @override
  ConsumerState<LayarAdmin> createState() => _LayarAdminState();
}

class _LayarAdminState extends ConsumerState<LayarAdmin> {
  final _navigasi = GlobalKey<NavigatorState>();
  AppLifecycleListener? _siklus;

  @override
  void initState() {
    super.initState();
    if (ref.read(layananAdminProvider) == null) return;
    void periksa() => ref.read(aksesAdminProvider.notifier).periksa();
    _siklus = AppLifecycleListener(onResume: periksa);
    Future(() {
      if (mounted) periksa();
    });
  }

  @override
  void dispose() {
    _siklus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(layananAdminProvider) == null) {
      return const KerangkaAdmin(
        isi: PesanKosong(
          judul: 'Mode admin belum tersedia',
          isi: 'Aplikasi ini dipasang tanpa alamat layanan admin. Fitur petani tetap berjalan.',
        ),
      );
    }
    final (:akses, :terbuka) = ref.watch(aksesAdminProvider);
    final boleh = akses == Akses.boleh;
    return Stack(
      children: [
        if (terbuka)
          Offstage(
            offstage: !boleh,
            child: NavigatorPopHandler(
              enabled: boleh,
              onPopWithResult: (_) => _navigasi.currentState?.maybePop(),
              child: Navigator(
                key: _navigasi,
                onGenerateRoute: (_) =>
                    MaterialPageRoute<void>(builder: (_) => LayarDasbor(keluar: _keluar)),
              ),
            ),
          ),
        switch (akses) {
          Akses.boleh => const SizedBox.shrink(),
          Akses.masuk => const _LayarMasuk(),
          Akses.memeriksa => KerangkaAdmin(
              isi: Center(
                child: Semantics(
                  liveRegion: true,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 16,
                    children: [CircularProgressIndicator(), Text('Memeriksa akses…')],
                  ),
                ),
              ),
            ),
          Akses.putus => KerangkaAdmin(
              isi: PesanKosong(
                judul: 'Belum bisa memeriksa akses',
                isi: terbuka
                    ? 'Suntingan Anda masih ada. Periksa internet, lalu coba lagi.'
                    : 'Periksa internet, lalu coba lagi. Fitur petani tetap berjalan.',
                tombol: FilledButton(
                    onPressed: ref.read(aksesAdminProvider.notifier).cobaLagi,
                    child: const Text('Coba lagi')),
              ),
            ),
          Akses.ditolak => KerangkaAdmin(
              isi: ListView(
                padding: const EdgeInsets.all(Bentuk.margin),
                children: [
                  const Pita(
                      ikon: Ikon.error,
                      teks: 'Akun ini tidak memiliki akses admin.',
                      warna: WarnaKondisi.galat),
                  const SizedBox(height: 12),
                  const Text('Minta pengelola SIPADI mengaktifkan akses akun Anda.'),
                  const SizedBox(height: 20),
                  OutlinedButton(
                      onPressed: ref.read(aksesAdminProvider.notifier).gantiAkun,
                      child: const Text('Masuk dengan akun lain')),
                ],
              ),
            ),
        },
      ],
    );
  }

  Future<void> _keluar() async {
    final pesan = ScaffoldMessenger.of(context);
    try {
      await ref.read(layananAdminProvider)!.keluar();
    } catch (e) {
      debugPrint('Keluar dari admin gagal: ${e.runtimeType}');
      pesan.showSnackBar(const SnackBar(content: Text('Belum bisa keluar. Coba lagi.')));
      return;
    }
    // Seluruh layar admin dibuang, jadi tombol kembali tidak membukanya lagi.
    if (mounted) context.go(Rute.beranda);
  }
}

/// A01 Masuk admin.
class _LayarMasuk extends ConsumerStatefulWidget {
  const _LayarMasuk();

  @override
  ConsumerState<_LayarMasuk> createState() => _LayarMasukState();
}

class _LayarMasukState extends ConsumerState<_LayarMasuk> {
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  final _fokusSandi = FocusNode();
  bool _terlihat = false;
  bool _berjalan = false;
  String? _galatEmail;
  String? _galatSandi;

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    _fokusSandi.dispose();
    super.dispose();
  }

  bool _emailTerisi() {
    final sah = RegExp(r'^\S+@\S+\.\S+$').hasMatch(_email.text.trim());
    setState(() => _galatEmail = sah ? null : 'Isi dengan alamat email');
    return sah;
  }

  Future<void> _masuk() async {
    setState(() => _galatSandi = _sandi.text.isEmpty ? 'Kata sandi belum diisi' : null);
    if (!_emailTerisi() || _galatSandi != null || _berjalan) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _berjalan = true);
    try {
      await ref.read(aksesAdminProvider.notifier).masuk(_email.text.trim(), _sandi.text);
      if (mounted) TextInput.finishAutofillContext();
    } catch (e) {
      if (mounted) setState(() => _galatSandi = sebabGagal(e));
    }
    if (mounted) setState(() => _berjalan = false);
  }

  Future<void> _lupa() async {
    if (!_emailTerisi()) return;
    final pesan = ScaffoldMessenger.of(context)..clearSnackBars();
    try {
      await ref.read(layananAdminProvider)!.lupaSandi(_email.text.trim());
    } on SandiSalah {
      // Jawabannya disamakan, supaya orang lain tidak tahu email mana yang terdaftar.
    } catch (e) {
      pesan.showSnackBar(SnackBar(content: Text(sebabGagal(e))));
      return;
    }
    pesan.showSnackBar(const SnackBar(
        content: Text('Jika email ini terdaftar, tautan ganti kata sandi sudah dikirim.')));
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return KerangkaAdmin(
      key: const Key('layar-masuk-admin'),
      isi: ListView(
        padding: const EdgeInsets.fromLTRB(Bentuk.margin, 8, Bentuk.margin, 24),
        children: [
          Semantics(header: true, child: Text('Masuk sebagai admin', style: teks.titleLarge)),
          const SizedBox(height: 6),
          Text('Khusus pengelola panduan kelompok tani.',
              style: teks.bodyMedium!.copyWith(color: Warna.tintaLembut)),
          const SizedBox(height: 20),
          KartuAdmin(
            anak: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  IsianAdmin(
                    key: const Key('email-admin'),
                    label: 'Email',
                    pengendali: _email,
                    papan: TextInputType.emailAddress,
                    kapital: TextCapitalization.none,
                    isiOtomatis: const [AutofillHints.username],
                    hanyaBaca: _berjalan,
                    galat: _galatEmail,
                    selesai: _fokusSandi.requestFocus,
                  ),
                  IsianAdmin(
                    key: const Key('sandi-admin'),
                    label: 'Kata sandi',
                    pengendali: _sandi,
                    fokus: _fokusSandi,
                    rahasia: !_terlihat,
                    kapital: TextCapitalization.none,
                    isiOtomatis: const [AutofillHints.password],
                    hanyaBaca: _berjalan,
                    galat: _galatSandi,
                    selesai: _masuk,
                    akhir: IconButton(
                      onPressed: () => setState(() => _terlihat = !_terlihat),
                      tooltip: _terlihat ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
                      icon: Icon(_terlihat ? Ikon.visibilityOff : Ikon.visibility),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                        onPressed: _berjalan ? null : _lupa,
                        child: const Text('Lupa kata sandi?')),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bilah: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: _berjalan ? null : _masuk,
                child: Text(_berjalan ? 'Masuk…' : 'Masuk')),
          ),
        ),
      ),
    );
  }
}
