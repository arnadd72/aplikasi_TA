import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import 'suara.dart';

/// "Dengarkan" yang berubah menjadi "Hentikan" selama [bacaan] dibacakan.
/// Suara berhenti sendiri saat tombol ini hilang dari layar.
class TombolDengarkan extends ConsumerStatefulWidget {
  const TombolDengarkan(this.bacaan, {super.key, this.label = 'Dengarkan'});

  final List<String> bacaan;
  final String label;

  @override
  ConsumerState<TombolDengarkan> createState() => _TombolDengarkanState();
}

class _TombolDengarkanState extends ConsumerState<TombolDengarkan> {
  // `ref` tidak boleh dipakai di dispose.
  late final SuaraNotifier _suara = ref.read(suaraProvider.notifier);

  @override
  void initState() {
    super.initState();
    _suara;
  }

  @override
  void dispose() {
    // Provider tidak boleh diubah selagi pohon widget dibongkar.
    scheduleMicrotask(() => _suara.henti(this));
    super.dispose();
  }

  Future<void> _bacakan() async {
    final pesan = ScaffoldMessenger.of(context);
    if (!await _suara.bacakan(this, widget.bacaan) && mounted) {
      pesan.showSnackBar(const SnackBar(content: Text(pesanTanpaSuara)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bunyi = ref.watch(suaraProvider) == this;
    return TextButton.icon(
      onPressed: bunyi ? () => _suara.henti(this) : _bacakan,
      icon: AnimatedSwitcher(
        duration: Gerak.crossfade(context),
        child: Icon(bunyi ? Ikon.stopCircle : Ikon.volumeUp, key: ValueKey(bunyi)),
      ),
      label: Text(bunyi ? 'Hentikan' : widget.label),
    );
  }
}
