import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/tema/tema.dart';

void main() {
  test('peran warna sesuai desain 3.1', () {
    final s = buatTema().colorScheme;
    expect(s.primary, const Color(0xFF2E7D32));
    expect(s.onSurface, const Color(0xFF1B211D));
    expect(s.onSurfaceVariant, const Color(0xFF56625A));
    expect(s.surfaceContainerLow, const Color(0xFFF2F5F2));
    expect(s.outlineVariant, const Color(0xFFD5DDD7));
    expect(s.error, const Color(0xFFB3261E));
    expect(s.brightness, Brightness.light);
  });

  test('tipografi sesuai desain 3.2', () {
    final t = buatTema().textTheme;
    expect(t.bodyLarge!.fontSize, 17);
    expect(t.bodyLarge!.height, closeTo(26 / 17, 0.001));
    expect(t.headlineSmall!.fontWeight, FontWeight.w800);
    expect(t.labelSmall!.fontSize, 12);
    expect(t.bodyLarge!.fontFamily, 'PlusJakartaSans');
  });

  test('tombol utama berbentuk pil setinggi 56', () {
    final st = buatTema().filledButtonTheme.style!;
    expect(st.minimumSize!.resolve({}), const Size(64, 56));
    expect(st.shape!.resolve({}), isA<StadiumBorder>());
  });

  test('transisi halaman Android memakai predictive back', () {
    expect(buatTema().pageTransitionsTheme.builders[TargetPlatform.android],
        isA<PredictiveBackPageTransitionsBuilder>());
  });
}
