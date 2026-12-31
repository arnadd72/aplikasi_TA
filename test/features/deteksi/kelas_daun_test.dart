import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';

void main() {
  test('urutan kelas sama dengan labels.txt model', () {
    expect(KelasDaun.values.map((k) => k.id),
        ['bercak_cokelat', 'blas_daun', 'hawar_daun_bakteri', 'daun_sehat']);
    expect(KelasDaun.hawarDaun.nama, 'Hawar Daun');
    expect(KelasDaun.dariId('blas_daun'), KelasDaun.blasDaun);
  });
}
