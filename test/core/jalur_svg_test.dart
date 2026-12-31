import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/gambar/jalur_svg.dart';

void main() {
  test('M L H V C Z absolut, angka rapat dengan tanda minus', () {
    final p = jalurSvg('M10 10L20 10H30V40C30 50 10 50 10 40Z');
    expect(p.getBounds(), rectMoreOrLessEquals(const Rect.fromLTRB(10, 10, 30, 50), epsilon: 0.01));
    expect(p.contains(const Offset(20, 30)), isTrue);
    expect(jalurSvg('M-5-6L-1-6L-1-2').getBounds(), const Rect.fromLTRB(-5, -6, -1, -2));
  });

  test('perintah berulang tanpa huruf', () {
    expect(jalurSvg('M0 0L10 0 10 20').getBounds(), const Rect.fromLTRB(0, 0, 10, 20));
  });
}
