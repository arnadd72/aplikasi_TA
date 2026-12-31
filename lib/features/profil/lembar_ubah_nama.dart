import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import 'profil.dart';

/// Lembar "Ubah nama panggilan" di atas papan ketik (S20).
Future<void> tampilkanUbahNama(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _UbahNama(),
    );

class _UbahNama extends ConsumerStatefulWidget {
  const _UbahNama();

  @override
  ConsumerState<_UbahNama> createState() => _UbahNamaState();
}

class _UbahNamaState extends ConsumerState<_UbahNama> {
  late final TextEditingController _nama;
  bool _menyimpan = false;
  bool _gagal = false;

  @override
  void initState() {
    super.initState();
    final nama = ref.read(profilProvider).value?.nama ?? namaBawaan;
    _nama = TextEditingController(text: nama == namaBawaan ? '' : nama);
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _menyimpan = true);
    try {
      await ref.read(profilProvider.notifier).ubahNama(_nama.text);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Pegangan(),
              Semantics(
                  header: true, child: Text('Ubah nama panggilan', style: teks.titleLarge)),
              const SizedBox(height: 14),
              // Label terlihat digabung dengan bidang agar dibacakan TalkBack.
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Nama panggilan',
                        style: teks.labelLarge!.copyWith(fontSize: 14, height: 1.25)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nama,
                      autofocus: true,
                      readOnly: _menyimpan,
                      maxLength: panjangNamaMaks,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      style: teks.bodyLarge,
                      decoration: InputDecoration(
                        hintText: 'Contoh: Darto',
                        counterText: '',
                        helperText: 'Dipakai untuk sapaan di Beranda. Boleh dikosongkan.',
                        helperMaxLines: 4,
                        helperStyle: teks.bodyMedium!.copyWith(color: Warna.tintaLembut),
                        errorText: _gagal ? 'Gagal menyimpan. Coba lagi.' : null,
                        errorMaxLines: 4,
                        errorStyle: teks.bodyMedium!.copyWith(color: Warna.galat),
                      ),
                      onSubmitted: (_) => _simpan(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: OutlinedButton(
                        onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                  ),
                  Expanded(
                    child: FilledButton(
                        onPressed: _menyimpan ? null : _simpan, child: const Text('Simpan')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
