import 'package:flutter/material.dart';

import '../tema/ikon.dart';
import '../tema/tema.dart';
import 'kerangka_foto.dart' show Pegangan;

/// Lembar berisi [pilihan]: nilai, label, dan warna titiknya bila ada.
/// [terpilih] diberi centang.
Future<T?> tampilkanPilihan<T>(
        BuildContext context, String judul, List<(T, String, Color?)> pilihan,
        {T? terpilih}) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Pegangan(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Semantics(
                    header: true, child: Text(judul, style: Theme.of(c).textTheme.titleLarge)),
              ),
              for (final (nilai, label, titik) in pilihan)
                ListTile(
                  onTap: () => Navigator.pop(c, nilai),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  minTileHeight: 56,
                  minLeadingWidth: 0,
                  leading:
                      titik == null ? null : CircleAvatar(radius: 6, backgroundColor: titik),
                  selected: nilai == terpilih,
                  trailing:
                      nilai == terpilih ? const Icon(Ikon.check, color: Warna.primer) : null,
                  title: Text(label, style: Theme.of(c).textTheme.bodyLarge),
                ),
            ],
          ),
        ),
      ),
    );

/// Chip saringan atau saran setinggi 40, dengan target sentuh 48.
ButtonStyle gayaChip(BuildContext context, {bool aktif = false}) => OutlinedButton.styleFrom(
      minimumSize: const Size(48, 40),
      tapTargetSize: MaterialTapTargetSize.padded,
      backgroundColor: aktif ? Warna.wadahPrimer : Warna.permukaan,
      foregroundColor: aktif ? Warna.diAtasWadahPrimer : Warna.tinta,
      side: BorderSide(color: aktif ? Warna.wadahPrimer : Warna.garis),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Bentuk.kecil)),
      textStyle: Theme.of(context)
          .textTheme
          .labelLarge!
          .copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600),
    );
