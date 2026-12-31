import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../../core/widget/kerangka_foto.dart';
import 'profil.dart';

/// Lembar "Pilih avatar" (S20). Mengetuk satu avatar langsung menyimpannya.
Future<void> tampilkanPilihAvatar(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _PilihAvatar(),
    );

class _PilihAvatar extends ConsumerStatefulWidget {
  const _PilihAvatar();

  @override
  ConsumerState<_PilihAvatar> createState() => _PilihAvatarState();
}

class _PilihAvatarState extends ConsumerState<_PilihAvatar> {
  bool _menyimpan = false;
  bool _gagal = false;

  Future<void> _pilih(Avatar a) async {
    if (_menyimpan) return;
    _menyimpan = true;
    try {
      await ref.read(profilProvider.notifier).ubahAvatar(a);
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
    final terpilih = ref.watch(profilProvider).value?.avatar;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Pegangan(),
            Semantics(header: true, child: Text('Pilih avatar', style: teks.titleLarge)),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final a in Avatar.values)
                  _Pilihan(a, aktif: a == terpilih, ketuk: () => _pilih(a)),
              ],
            ),
            if (_gagal) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text('Gagal menyimpan. Coba lagi.',
                    style: teks.bodyMedium!.copyWith(color: Warna.galat)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pilihan extends StatelessWidget {
  _Pilihan(this.avatar, {required this.aktif, required this.ketuk})
      : super(key: Key('avatar-${avatar.name}'));

  final Avatar avatar;
  final bool aktif;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          button: true,
          selected: aktif,
          inMutuallyExclusiveGroup: true,
          label: avatar.label,
          child: InkWell(
            onTap: ketuk,
            customBorder: const CircleBorder(),
            child: LayoutBuilder(
              builder: (_, b) => Stack(
                alignment: Alignment.center,
                children: [
                  DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: aktif ? Border.all(color: Warna.primer, width: 3) : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: AvatarPetani(avatar, ukuran: b.maxWidth - 12),
                    ),
                  ),
                  if (aktif)
                    const Positioned(
                        right: 0, bottom: 0, child: LencanaAvatar(ikon: Ikon.check)),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Lingkaran hijau kecil di tepi avatar.
class LencanaAvatar extends StatelessWidget {
  const LencanaAvatar({super.key, required this.ikon});

  final IconData ikon;

  @override
  Widget build(BuildContext context) => Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Warna.primer,
          shape: BoxShape.circle,
          border: Border.all(color: Warna.permukaan, width: 2.5),
        ),
        child: Icon(ikon, size: 16, color: Warna.diAtasPrimer),
      );
}
