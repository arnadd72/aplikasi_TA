/// Keadaan langit dari kode WeatherAPI. Layanan itu tidak punya bahasa
/// Indonesia, jadi namanya ditulis di sini.
class Kondisi {
  const Kondisi(this.nama, this.gambar);

  /// [malam] mengganti matahari dengan bulan. Kode yang tidak terjadi di
  /// Indonesia (salju) memakai [teksAsli] dari WeatherAPI.
  factory Kondisi.dariKode(int kode, {bool malam = false, required String teksAsli}) {
    final k = switch (kode) {
      1000 => Kondisi('Cerah', malam ? 'bulan' : 'cerah'),
      1003 => Kondisi('Cerah berawan', malam ? 'bulan' : 'cerah_berawan'),
      1006 => const Kondisi('Berawan', 'berawan'),
      1009 => const Kondisi('Mendung', 'berawan'),
      1030 => const Kondisi('Berkabut tipis', 'kabut'),
      1135 || 1147 => const Kondisi('Berkabut', 'kabut'),
      1063 || 1180 || 1183 || 1240 => const Kondisi('Hujan ringan', 'hujan_ringan'),
      1150 || 1153 || 1168 || 1171 || 1072 => const Kondisi('Gerimis', 'hujan_ringan'),
      1186 || 1189 => const Kondisi('Hujan sedang', 'hujan'),
      1192 || 1195 || 1243 => const Kondisi('Hujan lebat', 'hujan'),
      1246 => const Kondisi('Hujan sangat lebat', 'hujan'),
      1087 => const Kondisi('Berpotensi petir', 'petir'),
      1273 => const Kondisi('Hujan petir', 'petir'),
      1276 => const Kondisi('Hujan lebat dan petir', 'petir'),
      1237 || 1261 || 1264 => const Kondisi('Hujan es', 'hujan'),
      _ => Kondisi(teksAsli, 'berawan'),
    };
    return Kondisi(k.nama, 'assets/gambar/fluent/${k.gambar}.png');
  }

  final String nama;
  final String gambar;
}
