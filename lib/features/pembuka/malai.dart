import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../core/gambar/jalur_svg.dart';
import '../../core/tema/tema.dart';

// Malai dan tulisan "sipadi" untuk splash. Bentuk dan waktunya disalin dari
// docs/mockup/sipadi-mockup.html: satuan 360 × 760, waktu dalam milidetik.

const Cubic kurvaKeluar = Cubic(.16, 1, .3, 1);
const _kurvaAyun = Cubic(.35, 0, .3, 1);
const _kurvaJatuh = Cubic(.55, .02, .85, .6);
const _kurvaGeser = Cubic(.3, .3, .6, 1);

/// Letak malai di adegan, dan kotak gambar tanda-sipadi.svg (viewBox -7 -4 108 108).
const Offset letakMalai = Offset(97.8, 109.2);
const double skalaMalai = 1.75;
const Rect kotakTanda = Rect.fromLTWH(-7, -4, 108, 108);

/// Kemajuan 0..1 dari gerakan yang mulai di [mulai] selama [durasi].
double langkah(double t, double mulai, double durasi, [Curve kurva = Curves.linear]) =>
    kurva.transform(((t - mulai) / durasi).clamp(0.0, 1.0));

double _derajat(double d) => d * math.pi / 180;

typedef _Isi = ({Path jalur, Paint cat});

_Isi _isi(Path jalur, List<Color> warna, Offset a, Offset b) =>
    (jalur: jalur, cat: Paint()..shader = ui.Gradient.linear(a, b, warna));

/// Isi dengan gradasi tegak setinggi bentuknya.
_Isi _tegak(String d, List<Color> warna) {
  final jalur = jalurSvg(d);
  final k = jalur.getBounds();
  return _isi(jalur, warna, k.topCenter, k.bottomCenter);
}

_Isi _pita(String d) => _isi(jalurSvg(d)..fillType = PathFillType.evenOdd, WarnaPembuka.pita,
    const Offset(76, 50), const Offset(50, 98));

/// Satu bulir: pangkal di (0, 0), ujung runcing di atas.
_Isi _bulir(double a, double h, List<Color> warna) => _tegak(
    'M0 0C${-a} ${-.2 * h} ${-1.05 * a} ${-.62 * h} 0 ${-h}C${1.05 * a} ${-.62 * h} $a ${-.2 * h} 0 0Z',
    warna);

final _daun = [
  (
    pangkal: const Offset(13, 94),
    putar: 14.0,
    mulai: 420.0,
    isi: [
      _tegak('M13 27C27 37 33.5 50 28.5 62C24.5 72 14.5 77 13 94C5 83 6 69 11 57C16 46 19 38 13 27Z',
          WarnaPembuka.daunKiriBelakang),
      _tegak('M13 27C27 37 33.5 50 28.5 62C24.5 72 14.5 77 13 94C11 80 19.5 71 22.5 58C24.5 47 21 37 13 27Z',
          WarnaPembuka.daunKiriDepan),
    ],
  ),
  (
    pangkal: const Offset(42, 101),
    putar: 10.0,
    mulai: 330.0,
    isi: [
      _tegak('M46.5 52C29 60 20.5 72 24 85C27 93 34 98 42 101C37.5 90 42 82 49.5 76.5C56 71 54 60 46.5 52Z',
          WarnaPembuka.daunTengahBelakang),
      _tegak('M46.5 52C45 65 32.5 72 32.5 86C33.5 92 37 97 42 101C37.5 90 42 82 49.5 76.5C56 71 54 60 46.5 52Z',
          WarnaPembuka.daunTengahDepan),
    ],
  ),
  (
    pangkal: const Offset(48, 101),
    putar: -12.0,
    mulai: 240.0,
    isi: [
      _pita('M48 101C42 90 46 82 56 78C69 73 81 68 86 55C89 73 79 83 67 88C58.5 91.5 51.5 93 48 101Z'
          'M53 91C57.5 83.5 69 82 77.5 71C73 82.5 61.5 84.5 53 91Z'),
    ],
  ),
];

final _batang = _pita(
    'M56.29 84.40L60.90 79.51L64.78 74.30L67.93 68.85L70.36 63.22L72.07 57.48L73.06 51.69'
    'L73.35 45.92L72.94 40.23L71.83 34.70L70.04 29.37L67.55 24.33L64.40 19.63L60.58 15.34'
    'L56.09 11.52L50.96 8.23L45.19 5.54L44.81 6.46L50.38 9.25L55.27 12.59L59.49 16.41'
    'L63.04 20.65L65.92 25.24L68.13 30.12L69.68 35.24L70.56 40.52L70.78 45.91L70.34 51.35'
    'L69.23 56.77L67.46 62.12L65.02 67.34L61.92 72.37L58.15 77.14L53.71 81.60Z');

/// Garis tengah tangkai; dipakai sebagai topeng saat tangkai tumbuh.
final _tulangBatang = jalurSvg('M55 83C81 59 77 19 45 6').computeMetrics().single;

/// Dua belas bulir dari bawah ke ujung: letak, putaran, setengah lebar, tinggi.
final _bulirMalai = [
  for (final (i, (x, y, putar, a, h)) in const [
    (67.94, 57.58, -31.6, 4.79, 15.52), (73.46, 56.08, 39.1, 4.77, 15.45),
    (69.55, 46.96, -45.3, 4.70, 15.24), (74.55, 44.28, 25.3, 4.68, 15.17),
    (68.57, 36.58, -59.6, 4.62, 14.95), (72.76, 32.79, 10.9, 4.59, 14.88),
    (65.04, 26.91, -74.6, 4.53, 14.67), (67.85, 21.75, -4.9, 4.50, 14.59),
    (59.00, 18.41, -90.2, 4.44, 14.39), (59.87, 12.27, -21.2, 4.41, 14.29),
    (51.21, 11.98, -104.6, 4.36, 14.12), (46.20, 6.49, -71.9, 4.20, 13.93),
  ].indexed)
    (
      letak: Offset(x, y),
      putar: putar,
      mulai: 640.0 + 44 * i,
      isi: _bulir(a, h, switch (i) {
        < 4 => WarnaPembuka.bulirBawah,
        < 7 => WarnaPembuka.bulirTengah,
        _ => WarnaPembuka.bulirPucuk,
      }),
    ),
];

void _gambar(Canvas c, _Isi isi, double alfa) {
  if (alfa <= 0) return;
  isi.cat.color = const Color(0xFF000000).withValues(alpha: alfa);
  c.drawPath(isi.jalur, isi.cat);
}

/// Ayunan malai setelah tumbuh, paling jauh 1,5° lalu tenang.
double _sudutAyun(double t) {
  const kunci = [(0.0, 0.0), (.28, 1.5), (.58, -.7), (.82, .25), (1.0, 0.0)];
  final p = langkah(t, 1100, 1500);
  for (var i = 1; i < kunci.length; i++) {
    final (akhir, ke) = kunci[i];
    if (p <= akhir) {
      final (awal, dari) = kunci[i - 1];
      return dari + (ke - dari) * _kurvaAyun.transform((p - awal) / (akhir - awal));
    }
  }
  return 0;
}

/// Daun, tangkai dan bulir dalam koordinat logo, pada waktu [t].
void gambarMalai(Canvas c, double t) {
  for (final d in _daun) {
    final p = langkah(t, d.mulai, 720, kurvaKeluar);
    final skala = .2 + .8 * p;
    c.save();
    c.translate(d.pangkal.dx, d.pangkal.dy);
    c.rotate(_derajat(d.putar * (1 - p)));
    c.scale(skala);
    c.translate(-d.pangkal.dx, -d.pangkal.dy);
    for (final isi in d.isi) {
      _gambar(c, isi, langkah(t, d.mulai, 288, kurvaKeluar));
    }
    c.restore();
  }

  c.save();
  c.translate(55, 83);
  c.rotate(_derajat(_sudutAyun(t)));
  c.translate(-55, -83);
  final tumbuh = langkah(t, 420, 640, const Cubic(.4, 0, .2, 1));
  if (tumbuh == 1) {
    _gambar(c, _batang, 1);
  } else if (tumbuh > 0) {
    const kotak = Rect.fromLTRB(40, 0, 80, 90);
    c.saveLayer(kotak, Paint());
    _gambar(c, _batang, 1);
    c.saveLayer(kotak, Paint()..blendMode = BlendMode.dstIn);
    c.drawPath(
      _tulangBatang.extractPath(0, _tulangBatang.length * tumbuh),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
    c.restore();
    c.restore();
  }
  for (final b in _bulirMalai) {
    final p = langkah(t, b.mulai, 560, kurvaKeluar);
    c.save();
    c.translate(b.letak.dx, b.letak.dy);
    c.rotate(_derajat(b.putar + 22 * (1 - p)));
    c.scale(.1 + .9 * p);
    _gambar(c, b.isi, langkah(t, b.mulai, 252, kurvaKeluar));
    c.restore();
  }
  c.restore();
}

const _jendelaTulisan = Rect.fromLTWH(-14, -888, 2888, 1160);

Path _lingkaran(double x) =>
    Path()..addOval(Rect.fromCircle(center: Offset(x, -280), radius: 219));

final _huruf = [
  jalurSvg('M357 -421C323 -477 273 -499 215 -499C137 -499 79 -457 79 -393C79 -315 153 -298 221 -282'
      'C297 -264 367 -245 367 -169C367 -103 305 -61 223 -61C155 -61 97 -87 61 -145'),
  jalurSvg('M575 -499V-61'),
  jalurSvg('M821 -499V200')..addPath(_lingkaran(1040), Offset.zero),
  jalurSvg('M1885 -499V-61')..addPath(_lingkaran(1666), Offset.zero),
  jalurSvg('M2519 -800V-61')..addPath(_lingkaran(2300), Offset.zero),
  jalurSvg('M2765 -499V-61'),
];

final _catHuruf = Paint()
  ..color = WarnaPembuka.tulisan
  ..style = PaintingStyle.stroke
  ..strokeWidth = 122
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Dua bulir yang jatuh dari malai dan menjadi titik kedua huruf i.
final _titik = [
  (x: 139.66, dx: 70.3, dy: -115.2, putar: -71.0, skala: .9615, turun: 7.62, mulai: 1480.0,
      isi: _bulir(4.70, 15.24, WarnaPembuka.bulirPucuk)),
  (x: 246.61, dx: -48.6, dy: -178.2, putar: -47.0, skala: 1.0248, turun: 7.15, mulai: 1600.0,
      isi: _bulir(4.41, 14.29, WarnaPembuka.bulirPucuk)),
];

/// Tulisan "sipadi" dan dua titiknya dalam koordinat adegan 360 × 760.
void gambarTulisan(Canvas c, double t) {
  c.save();
  c.translate(111, 334);
  c.scale(.04883);
  c.clipRect(_jendelaTulisan);
  for (final (i, h) in _huruf.indexed) {
    final p = langkah(t, 1000 + 45.0 * i, 600, kurvaKeluar);
    if (p == 0) continue;
    c.drawPath(h.shift(Offset(0, 1180 * (1 - p))), _catHuruf);
  }
  c.restore();

  for (final b in _titik) {
    if (t < b.mulai) continue;
    final g = 1 - langkah(t, b.mulai, 480, _kurvaGeser);
    final j = 1 - langkah(t, b.mulai, 480, _kurvaJatuh);
    c.save();
    c.translate(b.x + b.dx * g, 297.28 + b.dy * j);
    c.rotate(_derajat(26 + b.putar * g));
    c.scale(b.skala);
    c.translate(0, b.turun);
    _gambar(c, b.isi, 1);
    c.restore();
  }
}
