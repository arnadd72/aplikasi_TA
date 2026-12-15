"""Buat drawable Android SIPADI dari data logo (assets/logo/logo-sipadi.svg).

Hasil di android/app/src/main/res/drawable/:
  logo_sipadi.xml            logo diam (splash Android 8-11)
  ic_launcher_latar.xml      lapisan belakang ikon adaptif
  ic_launcher_depan.xml      lapisan depan ikon adaptif
  ic_launcher_mono.xml       ikon bertema Android 13
  splash_logo_animasi.xml    animated-vector splash Android 12 (desain bagian 6)
  splash_wordmark.xml        gambar branding "SIPADI" dari glif font

Jalankan: python -P tool/buat_drawable_logo.py
Data bentuk di bawah disalin dari logo-sipadi.svg; ubah keduanya bersamaan.
"""
from __future__ import annotations

import pathlib
import sys
import xml.etree.ElementTree as ET

AKAR = pathlib.Path(__file__).resolve().parent.parent
RES = AKAR / 'android/app/src/main/res'
FONT = AKAR / 'assets/fonts/PlusJakartaSans-ExtraBold.ttf'

NS = 'xmlns:android="http://schemas.android.com/apk/res/android" xmlns:aapt="http://schemas.android.com/aapt"'

KOTAK = 'M26,0 H70 A26,26 0 0 1 96,26 V70 A26,26 0 0 1 70,96 H26 A26,26 0 0 1 0,70 V26 A26,26 0 0 1 26,0 Z'
SUDUT = [  # (pathData, arah geser awal animasi)
    ('M17,32 V24 A7,7 0 0 1 24,17 H32', (-7, -7)),
    ('M64,17 H72 A7,7 0 0 1 79,24 V32', (7, -7)),
    ('M79,64 V72 A7,7 0 0 1 72,79 H64', (7, 7)),
    ('M32,79 H24 A7,7 0 0 1 17,72 V64', (-7, 7)),
]
DAUN = 'M43.5,64.5 C34,65.5 27,60 24.5,51 C34.1,51.4 41.1,56.6 43.5,64.5 Z'
BATANG = 'M43,74 C42,60 47,45 60,29'
BULIR = [  # rx, ry, tx, ty, rotasi
    (3.28, 6.23, 49.15, 57.04, 48.5), (3.13, 5.94, 42.25, 50.78, -11.9),
    (2.97, 5.65, 51.61, 50.34, 55.6), (2.82, 5.36, 45.64, 43.04, -5.0),
    (2.67, 5.07, 55.14, 43.42, 62.1), (2.51, 4.78, 50.17, 35.22, 1.1),
    (2.36, 4.49, 59.79, 36.27, 67.9), (2.79, 5.90, 61.55, 27.09, 39.1),
]
MINT = '#FFB4F2C4'


def elips(rx: float, ry: float) -> str:
    return f'M{-rx},0 A{rx},{ry} 0 1,0 {rx},0 A{rx},{ry} 0 1,0 {-rx},0 Z'


def gradien_linier(x1, y1, x2, y2, stop) -> str:
    items = ''.join(f'<item android:offset="{o}" android:color="{c}"/>' for o, c in stop)
    return (f'<aapt:attr name="android:fillColor"><gradient android:type="linear" '
            f'android:startX="{x1}" android:startY="{y1}" android:endX="{x2}" android:endY="{y2}">'
            f'{items}</gradient></aapt:attr>')


def latar(ukuran: float, nama: str = '', alfa_awal: float = 1) -> str:
    """Kotak (ukuran 96 dengan sudut) atau persegi penuh untuk ikon adaptif."""
    data = KOTAK if ukuran == 96 else f'M0,0 H{ukuran} V{ukuran} H0 Z'
    n = f' android:name="{nama}"' if nama else ''
    k = f' android:name="{nama}_kilau"' if nama else ''
    s = ukuran
    return (
        f'<path{n} android:pathData="{data}" android:fillAlpha="{alfa_awal}">'
        + gradien_linier(0, 0, s, s, [(0, '#FF36A852'), (0.6, '#FF1D7434'), (1, '#FF11502A')])
        + '</path>'
        f'<path{k} android:pathData="{data}" android:fillAlpha="{alfa_awal}">'
        f'<aapt:attr name="android:fillColor"><gradient android:type="radial" '
        f'android:centerX="{0.22 * s:.2f}" android:centerY="{0.12 * s:.2f}" android:gradientRadius="{0.8 * s:.2f}">'
        f'<item android:offset="0" android:color="#42FFFFFF"/><item android:offset="0.6" android:color="#00FFFFFF"/>'
        f'</gradient></aapt:attr></path>'
    )


def seni(mono: bool = False, animasi: bool = False) -> str:
    """Sudut, daun, batang dan bulir dalam koordinat 96."""
    hitam = '#FF000000'
    out = []
    for i, (d, (dx, dy)) in enumerate(SUDUT, 1):
        geser = f' android:translateX="{dx}" android:translateY="{dy}"' if animasi else ''
        out.append(
            f'<group android:name="sudut_{i}"{geser}><path android:pathData="{d}" '
            f'android:strokeColor="{hitam if mono else MINT}" android:strokeWidth="4.6" '
            f'android:strokeLineCap="round" android:strokeLineJoin="round"/></group>')
    alfa = ' android:fillAlpha="0"' if animasi else ''
    skala = ' android:scaleX="0.3" android:scaleY="0.3"' if animasi else ''
    isi_daun = (f' android:fillColor="{hitam}">' if mono else '>' + gradien_linier(
        24.5, 65.5, 43.5, 51, [(0, '#FF8EDB72'), (1, '#FFE4F9D6')]))
    out.append(
        f'<group android:name="daun" android:pivotX="43.5" android:pivotY="64.5"{skala}>'
        f'<path android:name="daun_isi" android:pathData="{DAUN}"{alfa}{isi_daun}</path></group>')
    trim = ' android:trimPathEnd="0"' if animasi else ''
    out.append(
        f'<path android:name="batang" android:pathData="{BATANG}" '
        f'android:strokeColor="{hitam if mono else "#FFF3F8EC"}" android:strokeWidth="2.8" '
        f'android:strokeLineCap="round"{trim}/>')
    for i, (rx, ry, tx, ty, rot) in enumerate(BULIR, 1):
        s0 = ' android:scaleX="0" android:scaleY="0"' if animasi else ''
        isi = (f' android:fillColor="{hitam}"/>' if mono else '>' + gradien_linier(
            -rx, -ry, rx, ry, [(0, '#FFFFEB9C'), (0.55, '#FFF5C842'), (1, '#FFD89A1E')]) + '</path>')
        out.append(
            f'<group android:translateX="{tx}" android:translateY="{ty}" android:rotation="{rot}">'
            f'<group android:name="bulir_{i}"{s0}><path android:pathData="{elips(rx, ry)}"{isi}</group></group>')
    return ''.join(out)


def vektor(isi: str, dp: float, viewport: float) -> str:
    return (f'<vector {NS} android:width="{dp}dp" android:height="{dp}dp" '
            f'android:viewportWidth="{viewport}" android:viewportHeight="{viewport}">{isi}</vector>')


def animator(target: str, props: list[tuple[str, float, float]], mulai: int, durasi: int,
             interp: str) -> str:
    anim = ''.join(
        f'<objectAnimator android:propertyName="{p}" android:valueFrom="{a}" android:valueTo="{b}" '
        f'android:valueType="floatType" android:startOffset="{mulai}" android:duration="{durasi}" '
        f'android:interpolator="{interp}"/>' for p, a, b in props)
    return (f'<target android:name="{target}"><aapt:attr name="android:animation">'
            f'<set>{anim}</set></aapt:attr></target>')


DEC = '@interpolator/emphasized_decelerate'
ACC = '@interpolator/emphasized_accelerate'
STD = '@android:interpolator/fast_out_slow_in'


def splash_animasi() -> str:
    # Kotak 128 dp di kanvas 240: muat di lingkaran aman 160 dp.
    isi = (
        '<group android:translateX="56" android:translateY="56" android:scaleX="1.3333" android:scaleY="1.3333">'
        '<group android:name="kotak" android:pivotX="48" android:pivotY="48" android:scaleX="0.82" android:scaleY="0.82">'
        + latar(96, 'latar', alfa_awal=0) + '</group>'
        + seni(animasi=True)
        + '<group android:name="pindai"><path android:name="garis_pindai" android:pathData="M22,17 H74" '
        f'android:strokeColor="{MINT}" android:strokeWidth="2" android:strokeLineCap="round" '
        'android:strokeAlpha="0"/></group></group>')
    target = [
        animator('kotak', [('scaleX', 0.82, 1), ('scaleY', 0.82, 1)], 0, 260, DEC),
        animator('latar', [('fillAlpha', 0, 1)], 0, 260, DEC),
        animator('latar_kilau', [('fillAlpha', 0, 1)], 0, 260, DEC),
    ]
    for i, (_, (dx, dy)) in enumerate(SUDUT, 1):
        target.append(animator(f'sudut_{i}', [('translateX', dx, 0), ('translateY', dy, 0)], 120, 300, DEC))
    target.append(animator('batang', [('trimPathEnd', 0, 1)], 260, 300, STD))
    target.append(animator('daun', [('scaleX', 0.3, 1), ('scaleY', 0.3, 1)], 420, 260, DEC))
    target.append(animator('daun_isi', [('fillAlpha', 0, 1)], 420, 260, DEC))
    for i in range(1, 9):
        # 160 ms per bulir agar bulir ke-8 selesai tepat di 1000 ms.
        target.append(animator(f'bulir_{i}', [('scaleX', 0, 1), ('scaleY', 0, 1)], 525 + 45 * (i - 1), 160, DEC))
    target.append(animator('pindai', [('translateY', 0, 57)], 700, 300, ACC))
    target.append(
        '<target android:name="garis_pindai"><aapt:attr name="android:animation">'
        '<objectAnimator android:propertyName="strokeAlpha" android:startOffset="700" android:duration="300" '
        f'android:interpolator="{ACC}"><propertyValuesHolder android:propertyName="strokeAlpha">'
        '<keyframe android:fraction="0" android:value="0"/><keyframe android:fraction="0.2" android:value="0.95"/>'
        '<keyframe android:fraction="1" android:value="0"/></propertyValuesHolder></objectAnimator>'
        '</aapt:attr></target>')
    return (f'<animated-vector {NS}><aapt:attr name="android:drawable">'
            + vektor(isi, 240, 240).replace(f' {NS}', '', 1)
            + '</aapt:attr>' + ''.join(target) + '</animated-vector>')


def wordmark() -> str:
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.ttLib import TTFont

    font = TTFont(FONT)
    cmap, gs = font.getBestCmap(), font.getGlyphSet()
    upm = font['head'].unitsPerEm
    tinggi_huruf = font['OS/2'].sCapHeight
    lebar_dp, tinggi_dp, huruf_dp = 200, 80, 34
    skala = huruf_dp / tinggi_huruf
    spasi = -0.4 / 22 * upm  # letterSpacing -0.4 pada 22 sp
    total = sum(gs[cmap[ord(c)]].width + spasi for c in 'SIPADI') - spasi
    x = (lebar_dp / skala - total) / 2
    dasar = (tinggi_dp + huruf_dp) / 2  # baseline agar huruf kapital di tengah
    jalur = []
    for i, c in enumerate('SIPADI'):
        g = gs[cmap[ord(c)]]
        pen = SVGPathPen(gs)
        g.draw(TransformPen(pen, (skala, 0, 0, -skala, x * skala, dasar)))
        warna = '#FF1B211D' if i < 2 else '#FF2E7D32'
        jalur.append(f'<path android:pathData="{pen.getCommands()}" android:fillColor="{warna}"/>')
        x += g.width + spasi
    return (f'<vector {NS.split(" ")[0]} android:width="{lebar_dp}dp" android:height="{tinggi_dp}dp" '
            f'android:viewportWidth="{lebar_dp}" android:viewportHeight="{tinggi_dp}">{"".join(jalur)}</vector>')


def tulis(nama: str, isi: str) -> None:
    jalur = RES / nama
    jalur.parent.mkdir(parents=True, exist_ok=True)
    teks = '<?xml version="1.0" encoding="utf-8"?>\n' + isi + '\n'
    ET.fromstring(teks.encode())  # cek: XML valid
    jalur.write_text(teks, encoding='utf-8')
    print('tulis', jalur.relative_to(AKAR))


def main() -> None:
    # Ikon adaptif: seni 96 diskalakan 0,75 di kanvas 108 (zona aman 66 dp).
    depan = '<group android:translateX="18" android:translateY="18" android:scaleX="0.75" android:scaleY="0.75">{}</group>'
    tulis('drawable/logo_sipadi.xml', vektor(latar(96) + seni(), 96, 96))
    tulis('drawable/ic_launcher_latar.xml', vektor(latar(108), 108, 108))
    tulis('drawable/ic_launcher_depan.xml', vektor(depan.format(seni()), 108, 108))
    tulis('drawable/ic_launcher_mono.xml', vektor(depan.format(seni(mono=True)), 108, 108))
    tulis('drawable/splash_logo_animasi.xml', splash_animasi())
    tulis('drawable/splash_wordmark.xml', wordmark())

    # Pemeriksaan diri: jumlah bagian sesuai logo.
    anim = (RES / 'drawable/splash_logo_animasi.xml').read_text(encoding='utf-8')
    assert anim.count('<target ') == 3 + 4 + 1 + 2 + 8 + 2, 'jumlah target animasi'
    assert (RES / 'drawable/splash_wordmark.xml').read_text(encoding='utf-8').count('<path ') == 6
    assert (RES / 'drawable/logo_sipadi.xml').read_text(encoding='utf-8').count('<path ') == 2 + 4 + 1 + 1 + 8


if __name__ == '__main__':
    sys.exit(main())
