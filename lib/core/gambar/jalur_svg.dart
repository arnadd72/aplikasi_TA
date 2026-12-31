import 'dart:ui';

/// Mengubah data path SVG absolut (M, L, H, V, C, Z) menjadi [Path].
Path jalurSvg(String d) {
  final p = Path();
  final bagian = RegExp(r'[MLHVCZ]|-?\d*\.?\d+').allMatches(d).map((m) => m[0]!).toList();
  var i = 0, x = 0.0, y = 0.0, perintah = '';
  double angka() => double.parse(bagian[i++]);
  while (i < bagian.length) {
    if (RegExp('[A-Z]').hasMatch(bagian[i])) perintah = bagian[i++];
    switch (perintah) {
      case 'M':
        p.moveTo(x = angka(), y = angka());
        perintah = 'L';
      case 'L':
        p.lineTo(x = angka(), y = angka());
      case 'H':
        p.lineTo(x = angka(), y);
      case 'V':
        p.lineTo(x, y = angka());
      case 'C':
        p.cubicTo(angka(), angka(), angka(), angka(), x = angka(), y = angka());
      case 'Z':
        p.close();
    }
  }
  return p;
}
