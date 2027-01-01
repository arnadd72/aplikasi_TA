/// Format tampilan SIPADI (desain bagian 8, Format). Ditulis manual agar
/// tidak bergantung pada data lokal paket intl.
library;

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String _dua(int n) => n.toString().padLeft(2, '0');

/// "15 Des 2026"
String formatTanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// "Hari ini", "Kemarin", atau tanggalnya.
String formatHari(DateTime d, DateTime kini) => switch (hariKe(d, kini)) {
      1 => 'Hari ini',
      2 => 'Kemarin',
      _ => formatTanggal(d),
    };

const _namaHari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

/// "Hari ini", lalu "Selasa" dan seterusnya.
String formatNamaHari(DateTime d, DateTime kini) =>
    hariKe(d, kini) == 1 ? 'Hari ini' : _namaHari[d.weekday - 1];

/// "08.00" (24 jam, titik)
String formatJam(DateTime d) => '${_dua(d.hour)}.${_dua(d.minute)}';

String _ribuan(int n) {
  final s = n.abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

/// Desimal koma, paling banyak [maks] angka di belakang koma, tanpa nol sisa.
String _desimal(double x, int maks) {
  var s = x.toStringAsFixed(maks);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  if (s == '-0') s = '0';
  return s.replaceFirst('.', ',');
}

/// "3.000 m²" di bawah 1 ha, "1,2 ha" mulai 1 ha.
String formatLuas(double m2) => m2 < 10000
    ? '${_ribuan(m2.round())} m²'
    // Bulatkan ke 0,01 ha dari m² agar 15.550 m² menjadi 1,56, bukan 1,55.
    : '${_desimal((m2 / 100).round() / 100, 2)} ha';

/// Angka luas yang diketik petani menjadi m², atau null bila tidak sah.
/// "3.000" berarti tiga ribu untuk m², tetapi "1.2" berarti 1,2 untuk ha.
double? uraiLuas(String isi, {required bool ha}) {
  var s = isi.trim();
  if (!ha && RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(s)) s = s.replaceAll('.', '');
  final n = double.tryParse(s.replaceFirst(',', '.'));
  if (n == null) return null;
  // Dibulatkan supaya 1,1 ha tidak menjadi 11000,000000000002 m².
  final m2 = ha && n.isFinite ? (n * 10000).roundToDouble() : n;
  return m2.isFinite && m2 > 0 ? m2 : null;
}

/// "3,2 MB", atau "840 KB" di bawah 1 MB.
String formatUkuran(int bita) => bita < 1000000
    ? '${(bita / 1000).ceil()} KB'
    : '${_desimal(bita / 1000000, 1)} MB';

/// "27°C"
String formatSuhu(double c) => '${_desimal(c, 0)}°C';

/// "5,1 mm"
String formatHujan(double mm) => '${_desimal(mm, 1)} mm';

/// "8 km/j"
String formatAngin(double kmj) => '${_desimal(kmj, 0)} km/j';

/// Skor 0–1 menjadi "92%". Angka mentah tetap disimpan oleh pemanggil.
String formatSkor(double skor01) => '${(skor01 * 100).round()}%';

/// Sapaan netral sesuai jam setempat.
String sapaan(DateTime d) {
  final j = d.hour;
  if (j >= 4 && j < 11) return 'Selamat pagi';
  if (j >= 11 && j < 15) return 'Selamat siang';
  if (j >= 15 && j < 18) return 'Selamat sore';
  return 'Selamat malam';
}

/// Umur tanaman "Hari ke-N": selisih tanggal kalender + 1. Tanggal tanam di
/// masa depan menghasilkan nilai ≤ 0; pemanggil yang menyembunyikannya.
int hariKe(DateTime tanam, DateTime hariIni) {
  final a = DateTime.utc(tanam.year, tanam.month, tanam.day);
  final b = DateTime.utc(hariIni.year, hariIni.month, hariIni.day);
  return b.difference(a).inDays + 1;
}
