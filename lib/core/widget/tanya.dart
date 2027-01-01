import 'package:flutter/material.dart';

import '../tema/tema.dart';

/// Dialog dengan "Batal" dan satu tindakan. True bila petani memilih [aksi].
Future<bool> tanya(BuildContext context,
        {required String judul,
        required String isi,
        required String aksi,
        IconData? ikon,
        bool bahaya = false}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: ikon == null ? null : Icon(ikon, color: Warna.diAtasWadahPeringatan),
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: bahaya ? TextButton.styleFrom(foregroundColor: Warna.galat) : null,
            child: Text(aksi),
          ),
        ],
      ),
    ) ??
    false;
