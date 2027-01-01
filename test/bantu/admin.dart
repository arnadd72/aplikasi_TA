import 'dart:typed_data';

import 'package:padi_scan/features/admin/drive.dart';
import 'package:padi_scan/features/admin/layanan_admin.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/panduan/panduan.dart';

import 'konten.dart';

const putus = FormatException('putus');

/// Server tiruan: satu akun admin, draf, arsip, dan isi terbit di [konten].
class LayananAdminPalsu implements LayananAdmin {
  LayananAdminPalsu(this.konten, {this.akun});

  final SumberKontenPalsu konten;
  SesiAdmin? akun;
  bool berhak = true;

  /// Dilempar semua panggilan ke server.
  Object? galat;

  /// Dilempar [terbitkan] setelah versinya benar-benar tersimpan.
  Object? jawabanHilang;

  final isiDraf = <KelasDaun, DrafTersimpan>{};
  final isiArsip = <VersiArsip>[];
  final isiAktivitas = <Aktivitas>[];
  final suratSandi = <String>[];
  int diperiksa = 0;
  DateTime kini = DateTime(2027, 1, 2, 9, 5);

  void _server() {
    if (galat case final g?) throw g;
  }

  @override
  Future<SesiAdmin?> sesi() async => akun;

  @override
  Future<void> masuk(String email, String sandi) async {
    _server();
    if (sandi != 'benar') throw const SandiSalah();
    akun = SesiAdmin(email: email, nama: 'Admin A');
  }

  @override
  Future<bool> periksaHak() async {
    diperiksa++;
    _server();
    return berhak;
  }

  @override
  Future<void> lupaSandi(String email) async {
    _server();
    suratSandi.add(email);
  }

  @override
  Future<void> ubahNama(String nama) async {
    _server();
    akun = SesiAdmin(email: akun!.email, nama: nama);
  }

  @override
  Future<void> keluar() async => akun = null;

  @override
  Future<Map<KelasDaun, DrafTersimpan>> draf() async {
    _server();
    return Map.of(isiDraf);
  }

  @override
  Future<void> simpanDraf(KelasDaun kelas, Map<String, dynamic> isi, int versiDasar) async {
    _server();
    isiDraf[kelas] = DrafTersimpan(isi: isi, versiDasar: versiDasar, waktu: kini);
  }

  @override
  Future<PanduanTerbit> terbitkan(
      {required String id,
      required KelasDaun kelas,
      required Map<String, dynamic> isi,
      required int versiDasar,
      int? dipulihkanDari}) async {
    _server();
    final aktif = konten.isi.where((p) => p.kelas == kelas).firstOrNull?.versi ?? 0;
    if (aktif != versiDasar) throw VersiBerubah(aktif);
    final p = PanduanTerbit(kelas: kelas, versi: aktif + 1, terbit: kini, isi: isi);
    catat(p, id: id, dipulihkanDari: dipulihkanDari);
    if (dipulihkanDari == null) isiDraf.remove(kelas);
    if (jawabanHilang case final g?) throw g;
    return p;
  }

  /// Menambah versi terbit beserta arsip dan lognya.
  void catat(PanduanTerbit p, {String? id, int? dipulihkanDari, String oleh = 'Admin A'}) {
    konten.isi = [...konten.isi.where((l) => l.kelas != p.kelas), p];
    isiArsip.insert(
        0,
        VersiArsip(
            id: id ?? '${p.kelas.id}-${p.versi}',
            panduan: p,
            oleh: oleh,
            dipulihkanDari: dipulihkanDari));
    isiAktivitas.insert(
        0,
        Aktivitas(
            waktu: p.terbit,
            oleh: oleh,
            kelas: p.kelas,
            versi: p.versi,
            dipulihkanDari: dipulihkanDari));
  }

  @override
  Future<VersiArsip?> arsip(String id) async {
    _server();
    return isiArsip.where((v) => v.id == id).firstOrNull;
  }

  @override
  Future<List<VersiArsip>> semuaVersi() async {
    _server();
    return List.of(isiArsip);
  }

  @override
  Future<List<Aktivitas>> aktivitas(int batas) async {
    _server();
    return isiAktivitas.take(batas).toList();
  }
}

/// Drive tiruan. Gambar baru terbaca petani setelah dibagikan.
class PenyimpanPalsu implements PenyimpanGambar {
  PenyimpanPalsu(this.konten);

  final SumberKontenPalsu konten;
  final berkas = <String, Uint8List>{};
  final catatan = <String>[];
  Object? galatUnggah;
  Object? galatBagi;

  /// Berbagi diterima Drive, tetapi gambarnya tetap tidak terbaca.
  bool tetapTertutup = false;

  @override
  Future<String> unggah(String nama, Uint8List jpg) async {
    if (galatUnggah case final g?) throw g;
    final id = 'berkas-${berkas.length + 1}';
    berkas[id] = jpg;
    catatan.add('unggah $id');
    return id;
  }

  @override
  Future<String?> bagikan(String id) async {
    if (galatBagi case final g?) throw g;
    catatan.add('bagikan $id');
    if (!tetapTertutup) konten.gambarAda[id] = berkas[id]!;
    return 'kunci-$id';
  }

  @override
  Future<void> cabut(String id) async {
    catatan.add('cabut $id');
    konten.gambarAda.remove(id);
  }
}
