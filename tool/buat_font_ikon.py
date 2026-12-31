"""Membuat assets/fonts/IkonSipadi.ttf dan lib/core/tema/ikon.dart.

Sumbernya Material Symbols Rounded (Apache 2.0), berkas
lib/fonts/MaterialSymbolsRounded.ttf dari paket pub `material_symbols_icons`.
Font asli 15 MB dan rusak saat dipangkas `flutter build` profile/release
(sebagian ikon hilang di HP), jadi dipangkas di sini: hanya ikon terdaftar,
hanya sumbu FILL. Perlu `pip install fonttools`.

    python tool/buat_font_ikon.py <MaterialSymbolsRounded.ttf>

Menambah ikon: tambah baris di IKON (kode dari fonts.google.com/icons), jalankan ulang.
"""
import re
import sys
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

IKON = {
    'home': 0xE9B2,
    'map': 0xE55B,
    'photo_camera': 0xE412,
    'history': 0xE8B3,
    'person': 0xF0D3,
    'more_horiz': 0xE5D3,
    'info': 0xE88E,
    'location_on': 0xF1DB,
    'cloud': 0xF15C,
    'cloud_off': 0xE2C1,
    'humidity_mid': 0xF165,
}

akar = Path(__file__).resolve().parent.parent
opsi = subset.Options()
opsi.layout_features = []
font = TTFont(sys.argv[1])
hilang = [n for n, k in IKON.items() if k not in font.getBestCmap()]
assert not hilang, f'tidak ada di font sumber: {hilang}'
pemangkas = subset.Subsetter(opsi)
pemangkas.populate(unicodes=IKON.values())
pemangkas.subset(font)
instancer.instantiateVariableFont(font, {'wght': 400, 'GRAD': 0, 'opsz': 24}, inplace=True)
font.save(akar / 'assets/fonts/IkonSipadi.ttf')

baris = '\n'.join(
    f"  static const {re.sub(r'_(.)', lambda m: m[1].upper(), n)} = "
    f"IconData(0x{k:x}, fontFamily: 'IkonSipadi');"
    for n, k in IKON.items())
(akar / 'lib/core/tema/ikon.dart').write_text(f"""// Dibuat oleh tool/buat_font_ikon.py; jangan diubah dengan tangan.
import 'package:flutter/widgets.dart';

abstract final class Ikon {{
{baris}
}}
""", encoding='utf-8', newline='\n')
