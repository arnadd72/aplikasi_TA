import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Mengecil ke 0,88 saat ditekan dan kembali dengan pegas tanpa memantul
/// (desain 7.8).
class Pegas extends StatefulWidget {
  const Pegas({super.key, required this.bangun});

  /// Panggil argumennya dari `onHighlightChanged`.
  final Widget Function(ValueChanged<bool> tekan) bangun;

  @override
  State<Pegas> createState() => _PegasState();
}

class _PegasState extends State<Pegas> with SingleTickerProviderStateMixin {
  late final _skala = AnimationController.unbounded(vsync: this, value: 1);
  static final _pegas =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 600, ratio: 1);

  void _tekan(bool ditekan) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _skala.animateWith(
        SpringSimulation(_pegas, _skala.value, ditekan ? .88 : 1, _skala.velocity));
  }

  @override
  void dispose() {
    _skala.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _skala, child: widget.bangun(_tekan));
}
