import 'package:flutter/material.dart';

/// Menutup layar dengan [pesan] sampai [kerja] selesai, lalu meneruskan hasil
/// atau galatnya.
Future<T> denganTunggu<T>(
    BuildContext context, String pesan, Future<T> Function() kerja) async {
  final nav = Navigator.of(context, rootNavigator: true);
  final rute = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Semantics(
          liveRegion: true,
          child: Row(
            spacing: 16,
            children: [
              const SizedBox.square(dimension: 24, child: CircularProgressIndicator()),
              Expanded(child: Text(pesan)),
            ],
          ),
        ),
      ),
    ),
  );
  nav.push(rute).ignore();
  try {
    return await kerja();
  } finally {
    if (rute.isActive) nav.removeRoute(rute);
  }
}
