import 'dart:io';

import 'package:padi_scan/features/cadangan/berkas_hp.dart';
import 'package:padi_scan/features/cadangan/cadangan.dart';

/// Cadangan tiruan; mesin aslinya diuji di `cadangan_test.dart`.
class CadanganPalsu implements Cadangan {
  Object? galat;
  Jumlah hp = (lahan: 2, pemeriksaan: 14);
  int dibuat = 0;
  IsiCadangan? dipulihkan;

  @override
  Future<({File zip, DateTime dibuat, int pemeriksaan})> buat() async {
    if (galat case final g?) throw g;
    dibuat++;
    return (zip: BerkasPalsu('c.zip'), dibuat: DateTime(2026, 12, 14, 9, 5), pemeriksaan: 14);
  }

  @override
  Future<Jumlah> isiHp() async => hp;

  @override
  Future<IsiCadangan> periksa(File zip) async {
    if (galat case final g?) throw g;
    return IsiCadangan(
        dibuat: DateTime(2026, 12, 10), jumlah: (lahan: 2, pemeriksaan: 12), foto: 12);
  }

  @override
  Future<void> pulihkan(IsiCadangan isi) async {
    if (galat case final g?) throw g;
    dipulihkan = isi;
  }

  @override
  Future<void> batal() async {}
}

/// Berkas tanpa isi nyata, karena I/O asli tidak selesai di tes widget.
class BerkasPalsu implements File {
  BerkasPalsu(this.path);

  @override
  final String path;

  @override
  Future<int> length() async => 3200000;

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async => this;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class BerkasHpPalsu implements BerkasHp {
  /// False meniru petani yang menekan kembali.
  bool dipilih = true;
  String? nama;

  @override
  Future<bool> simpan(File f, {required String nama, required String mime}) async {
    this.nama = nama;
    return dipilih;
  }

  @override
  Future<File?> bukaZip() async => dipilih ? BerkasPalsu('c.zip') : null;
}
