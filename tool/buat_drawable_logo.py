"""Buat ikon aplikasi Android dari assets/logo/tanda-sipadi.svg.

Hasil di android/app/src/main/res/drawable/:
  ic_launcher_depan.xml   lapisan depan ikon adaptif
  ic_launcher_mono.xml    ikon bertema Android 13

Lapisan belakang (@color/ikon_latar) dan latar splash (@color/malam) ada di
values/colors.xml.

Jalankan: python -P tool/buat_drawable_logo.py
"""
import pathlib
import re
import xml.etree.ElementTree as ET

AKAR = pathlib.Path(__file__).resolve().parent.parent
RES = AKAR / 'android/app/src/main/res/drawable'
SVG = '{http://www.w3.org/2000/svg}'
NS = 'xmlns:android="http://schemas.android.com/apk/res/android" xmlns:aapt="http://schemas.android.com/aapt"'

# Kanvas ikon 108 dp dengan zona aman bergaris tengah 66 dp; seni 83 x 97 berpusat di (47.5, 51).
SKALA, PUSAT = 0.6, (47.5, 51)


def gradien(g: ET.Element, jalur: str) -> str:
    if g.get('gradientUnits') == 'userSpaceOnUse':
        x1, y1, x2, y2 = (float(g.get(k)) for k in ('x1', 'y1', 'x2', 'y2'))
    else:  # gradasi tegak setinggi bentuk
        y = [float(n) for n in re.findall(r'-?\d*\.?\d+', jalur)][1::2]
        x1, y1, x2, y2 = 0, min(y), 0, max(y)
    stop = ''.join(
        f'<item android:offset="{s.get("offset")}" android:color="{s.get("stop-color")}"/>' for s in g)
    return (f'<aapt:attr name="android:fillColor"><gradient android:type="linear" android:startX="{x1}" '
            f'android:startY="{y1}" android:endX="{x2}" android:endY="{y2}">{stop}</gradient></aapt:attr>')


def bentuk(induk: ET.Element, warna: dict, mono: bool) -> str:
    out = ''
    for e in induk:
        if e.tag == SVG + 'g':
            x, y, r = map(float, re.fullmatch(
                r'translate\((\S+) (\S+)\) rotate\((\S+)\)', e.get('transform')).groups())
            out += (f'<group android:translateX="{x}" android:translateY="{y}" android:rotation="{r}">'
                    f'{bentuk(e, warna, mono)}</group>')
        elif e.tag == SVG + 'path':
            d = e.get('d')
            aturan = ' android:fillType="evenOdd"' if e.get('fill-rule') else ''
            if mono:
                out += f'<path android:pathData="{d}"{aturan} android:fillColor="#FF000000"/>'
            else:
                out += f'<path android:pathData="{d}"{aturan}>{gradien(warna[e.get("fill")[5:-1]], d)}</path>'
    return out


def main() -> None:
    svg = ET.parse(AKAR / 'assets/logo/tanda-sipadi.svg').getroot()
    warna = {g.get('id'): g for g in svg.iter(SVG + 'linearGradient')}
    geser = ' '.join(f'android:translate{s}="{54 - SKALA * p:.2f}"' for s, p in zip('XY', PUSAT))
    for nama, mono in (('ic_launcher_depan', False), ('ic_launcher_mono', True)):
        isi = bentuk(svg, warna, mono)
        assert isi.count('<path ') == 18, 'jumlah bentuk logo berubah'
        teks = (f'<?xml version="1.0" encoding="utf-8"?>\n<!-- Dibuat oleh tool/buat_drawable_logo.py. -->\n'
                f'<vector {NS} android:width="108dp" android:height="108dp" android:viewportWidth="108" '
                f'android:viewportHeight="108"><group {geser} android:scaleX="{SKALA}" android:scaleY="{SKALA}">'
                f'{isi}</group></vector>\n')
        ET.fromstring(teks.encode())
        (RES / f'{nama}.xml').write_text(teks, encoding='utf-8')


if __name__ == '__main__':
    main()
