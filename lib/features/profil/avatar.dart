import 'package:flutter/material.dart';

/// Pilihan avatar petani, digambar sendiri (`docs/mockup/aset/avatar/`).
/// Namanya tersimpan di basis data dan menjadi nama berkas; jangan diubah.
enum Avatar {
  caping('Bercaping dan berkumis'),
  capingKerudung('Bercaping dan berkerudung'),
  topi('Bertopi hijau'),
  ikatKepala('Berikat kepala merah'),
  peci('Berpeci dan berjanggut putih'),
  kerudung('Berkerudung biru dan berkacamata');

  const Avatar(this.label);

  /// Dibacakan TalkBack.
  final String label;

  String get aset => 'assets/gambar/avatar/$name.webp';
}

class AvatarPetani extends StatelessWidget {
  const AvatarPetani(this.avatar, {super.key, required this.ukuran});

  final Avatar avatar;
  final double ukuran;

  @override
  Widget build(BuildContext context) => Image.asset(
        avatar.aset,
        width: ukuran,
        height: ukuran,
        cacheWidth: (ukuran * MediaQuery.devicePixelRatioOf(context)).round(),
        gaplessPlayback: true,
        excludeFromSemantics: true,
      );
}
