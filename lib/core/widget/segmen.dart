import 'package:flutter/material.dart';

import '../tema/tema.dart';

/// Pilihan tunggal berbentuk kapsul. [bertumpuk] bila labelnya tidak muat sebaris.
class Segmen<T> extends StatelessWidget {
  const Segmen(
      {super.key,
      required this.pilihan,
      required this.terpilih,
      required this.pilih,
      this.bertumpuk = false});

  final List<(T, String)> pilihan;
  final T terpilih;
  final ValueChanged<T> pilih;
  final bool bertumpuk;

  @override
  Widget build(BuildContext context) {
    final butir = [
      for (final (nilai, label) in pilihan)
        _Butir(label: label, aktif: nilai == terpilih, ketuk: () => pilih(nilai)),
    ];
    return Material(
      color: Warna.kartuTegas,
      borderRadius: BorderRadius.circular(Bentuk.lembar),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: bertumpuk
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: butir)
            : Row(children: [for (final b in butir) Expanded(child: b)]),
      ),
    );
  }
}

class _Butir extends StatelessWidget {
  const _Butir({required this.label, required this.aktif, required this.ketuk});

  final String label;
  final bool aktif;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    final sudut = BorderRadius.circular(24);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: aktif,
        inMutuallyExclusiveGroup: true,
        child: InkWell(
          onTap: ketuk,
          borderRadius: sudut,
          child: AnimatedContainer(
            duration: Gerak.crossfade(context),
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: aktif ? Warna.permukaan : Warna.permukaan.withValues(alpha: 0),
              borderRadius: sudut,
              boxShadow: [
                if (aktif)
                  const BoxShadow(
                      color: Warna.bayanganKaca, blurRadius: 3, offset: Offset(0, 1)),
              ],
            ),
            child: Text(label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                    fontSize: 14, color: aktif ? Warna.tinta : Warna.tintaLembut)),
          ),
        ),
      ),
    );
  }
}
