import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/format/format.dart';

void main() {
  test('tanggal dan jam', () {
    expect(formatTanggal(DateTime(2026, 12, 15)), '15 Des 2026');
    expect(formatTanggal(DateTime(2026, 8, 1)), '1 Agu 2026');
    expect(formatJam(DateTime(2026, 1, 1, 8, 0)), '08.00');
    expect(formatJam(DateTime(2026, 1, 1, 23, 5)), '23.05');
  });

  test('luas', () {
    expect(formatLuas(3000), '3.000 m²');
    expect(formatLuas(250), '250 m²');
    expect(formatLuas(9999), '9.999 m²');
    expect(formatLuas(10000), '1 ha');
    expect(formatLuas(12000), '1,2 ha');
    expect(formatLuas(15550), '1,56 ha');
  });

  test('cuaca dan skor', () {
    expect(formatSuhu(27.4), '27°C');
    expect(formatSuhu(-0.4), '0°C');
    expect(formatHujan(5.1), '5,1 mm');
    expect(formatHujan(0), '0 mm');
    expect(formatAngin(8.2), '8 km/j');
    expect(formatSkor(0.9249), '92%');
    expect(formatSkor(0.73588014), '74%');
  });

  test('sapaan sesuai jam', () {
    expect(sapaan(DateTime(2026, 1, 1, 4)), 'Selamat pagi');
    expect(sapaan(DateTime(2026, 1, 1, 10, 59)), 'Selamat pagi');
    expect(sapaan(DateTime(2026, 1, 1, 11)), 'Selamat siang');
    expect(sapaan(DateTime(2026, 1, 1, 15)), 'Selamat sore');
    expect(sapaan(DateTime(2026, 1, 1, 18)), 'Selamat malam');
    expect(sapaan(DateTime(2026, 1, 1, 3, 59)), 'Selamat malam');
  });

  test('umur tanaman', () {
    expect(hariKe(DateTime(2026, 11, 1), DateTime(2026, 12, 15, 21)), 45);
    expect(hariKe(DateTime(2026, 12, 15), DateTime(2026, 12, 15)), 1);
  });

  test('hari relatif', () {
    final kini = DateTime(2027, 1, 1, 0, 5);
    expect(formatHari(DateTime(2027, 1, 1), kini), 'Hari ini');
    expect(formatHari(DateTime(2026, 12, 31, 23, 59), kini), 'Kemarin');
    expect(formatHari(DateTime(2026, 12, 30), kini), '30 Des 2026');
    expect(formatHari(DateTime(2027, 1, 2), kini), '2 Jan 2027');
  });

  test('luas yang diketik menjadi m²', () {
    for (final (isi, ha, m2) in [
      ('3000', false, 3000.0),
      ('3.000', false, 3000.0),
      ('12.500', false, 12500.0),
      (' 350,5 ', false, 350.5),
      ('1,2', true, 12000.0),
      ('1.2', true, 12000.0),
      ('0,25', true, 2500.0),
      ('', false, null),
      ('0', false, null),
      ('-5', true, null),
      ('dua', false, null),
      ('1,2,3', true, null),
      ('1e400', false, null),
    ]) {
      expect(uraiLuas(isi, ha: ha), m2 == null ? isNull : closeTo(m2, 1e-6), reason: isi);
    }
  });
}
