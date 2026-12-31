/// Empat kondisi yang dikenal model. Urutannya sama dengan indeks keluaran
/// model (labels.txt), jadi jangan diubah.
enum KelasDaun {
  bercakCokelat('bercak_cokelat', 'Bercak cokelat'),
  blasDaun('blas_daun', 'Blas daun'),
  hawarDaun('hawar_daun_bakteri', 'Hawar Daun'),
  daunSehat('daun_sehat', 'Daun sehat');

  const KelasDaun(this.id, this.nama);

  final String id;
  final String nama;

  static KelasDaun dariId(String id) => values.firstWhere((k) => k.id == id);
}
