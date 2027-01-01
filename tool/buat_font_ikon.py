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
    'arrow_back': 0xE5C4,
    'zoom_out_map': 0xE56B,
    'close': 0xE5CD,
    'menu_book': 0xEA19,
    'check': 0xE668,
    'expand_more': 0xE5CF,
    'open_in_new': 0xE89E,
    'eco': 0xEA35,
    'center_focus_strong': 0xE3B4,
    'wb_sunny': 0xE430,
    'check_circle': 0xF0BE,
    'error': 0xF8B6,
    'flash_off': 0xE3E6,
    'flash_on': 0xE3E7,
    'photo_library': 0xE413,
    'help': 0xE8FD,
    'edit': 0xF097,
    'sync': 0xE627,
    'backup': 0xE864,
    'settings_backup_restore': 0xE8BA,
    'chevron_right': 0xE5CC,
    'delete': 0xE92E,
    'add': 0xE145,
    'more_vert': 0xE5D4,
    'search': 0xEF7A,
    'calendar_month': 0xEBCC,
    'add_a_photo': 0xE439,
    'my_location': 0xE55C,
    'volume_up': 0xE050,
    'stop_circle': 0xEF71,
    'picture_as_pdf': 0xE415,
    'refresh': 0xE5D5,
    'lock_open': 0xE898,
    'visibility': 0xE8F4,
    'visibility_off': 0xE8F5,
    'logout': 0xE9BA,
    'publish': 0xE255,
    'description': 0xE873,
    'download': 0xF090,
    'warning': 0xF083,
    'lock': 0xE899,
    'mail': 0xE159,
    'sell': 0xF05B,
    'link': 0xE250,
    'verified_user': 0xF013,
    'image': 0xE3F4,
    'arrow_upward': 0xE5D8,
    'arrow_downward': 0xE5DB,
    'admin_panel_settings': 0xEF3D,
    'account_circle': 0xF20B,
    'drag_indicator': 0xE945,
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
