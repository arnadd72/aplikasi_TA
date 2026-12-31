import 'package:flutter/widgets.dart';

import '../../core/widget/lembar_pilihan.dart';
import 'lahan.dart';

/// Nilai pilihan "Tanpa lahan"; null berarti petani menutup lembarnya.
const String tanpaLahan = '';

Future<String?> tampilkanPilihLahan(BuildContext context, List<Lahan> lahan,
        {String judul = 'Pilih lahan', String? terpilih}) =>
    tampilkanPilihan(context, judul,
        [for (final l in lahan) (l.id, l.nama, null), (tanpaLahan, 'Tanpa lahan', null)],
        terpilih: terpilih);
