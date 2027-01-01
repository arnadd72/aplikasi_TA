import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' show join;

import '../deteksi/gambar_model.dart' show FotoTidakTerbaca;
import '../deteksi/kelas_daun.dart';
import '../panduan/draf_panduan.dart';
import '../panduan/panduan.dart';
import '../panduan/sinkron.dart';
import 'drive.dart';
import 'layanan_admin.dart';
import 'penerbitan.dart';

enum Akses {
  memeriksa,
  masuk,
  ditolak,
  putus,
  boleh;
}

/// [terbuka]: pengelolaan pernah dibuka dan haknya belum dicabut, jadi suntingan
/// di dalamnya dipertahankan selagi server tidak terjangkau.
typedef StatusAkses = ({Akses akses, bool terbuka});

final aksesAdminProvider =
    NotifierProvider.autoDispose<AksesNotifier, StatusAkses>(AksesNotifier.new);

class AksesNotifier extends Notifier<StatusAkses> {
  int _urut = 0;

  LayananAdmin get _layanan => ref.read(layananAdminProvider)!;

  @override
  StatusAkses build() => (akses: Akses.memeriksa, terbuka: false);

  /// Menanyakan hak ke server. Layar yang sedang terbuka tidak berkedip.
  Future<void> periksa() async {
    final urut = ++_urut;
    Akses hasil;
    try {
      hasil = await _layanan.sesi() == null
          ? Akses.masuk
          : await _layanan.periksaHak()
              ? Akses.boleh
              : Akses.ditolak;
    } on HakDicabut {
      hasil = Akses.ditolak;
    } catch (e) {
      debugPrint('Hak admin belum bisa diperiksa: ${e.runtimeType}');
      hasil = Akses.putus;
    }
    if (!ref.mounted || urut != _urut) return;
    state = (
      akses: hasil,
      terbuka: hasil == Akses.boleh || (hasil == Akses.putus && state.terbuka),
    );
  }

  Future<void> cobaLagi() {
    state = (akses: Akses.memeriksa, terbuka: state.terbuka);
    return periksa();
  }

  Future<void> masuk(String email, String sandi) async {
    await _layanan.masuk(email, sandi);
    await periksa();
  }

  /// Dari akun yang ditolak kembali ke formulir masuk.
  Future<void> gantiAkun() async {
    await _layanan.keluar();
    await periksa();
  }
}

/// Satu baris di dasbor.
class KondisiAdmin {
  const KondisiAdmin({required this.terbit, this.draf});

  /// Versi 0 berarti panduan bawaan aplikasi.
  final PanduanTerbit terbit;
  final DrafTersimpan? draf;

  KelasDaun get kelas => terbit.kelas;
}

typedef DataDasbor = ({List<KondisiAdmin> kondisi, List<Aktivitas> aktivitas});

final dasborProvider = FutureProvider.autoDispose<DataDasbor>((ref) async {
  final layanan = ref.watch(layananAdminProvider)!;
  final [terbit, draf, aktivitas] = await Future.wait<Object>([
    ref.watch(sumberKontenProvider)!.terbit(),
    layanan.draf(),
    layanan.aktivitas(3),
  ]);
  final bawaan = await _bawaan();
  return (
    kondisi: [
      for (final k in KelasDaun.values)
        KondisiAdmin(
          terbit: (terbit as List<PanduanTerbit>).where((p) => p.kelas == k).firstOrNull ??
              bawaan.firstWhere((p) => p.kelas == k),
          draf: (draf as Map<KelasDaun, DrafTersimpan>)[k],
        ),
    ],
    aktivitas: aktivitas as List<Aktivitas>,
  );
}, retry: (_, _) => null);

/// Isi aset, titik awal kelas yang belum pernah diterbitkan.
Future<List<PanduanTerbit>> _bawaan() async {
  final akar = jsonDecode(utf8.decode(Uint8List.sublistView(await rootBundle.load(asetPanduan))))
      as Map<String, dynamic>;
  return [
    for (final p in (akar['panduan'] as List).cast<Map<String, dynamic>>())
      PanduanTerbit(
          kelas: KelasDaun.dariId(p['kelas'] as String),
          versi: 0,
          terbit: DateTime.parse(akar['terbit'] as String),
          isi: p),
  ];
}

final arsipProvider = FutureProvider.autoDispose<List<VersiArsip>>(
    (ref) => ref.watch(layananAdminProvider)!.semuaVersi(),
    retry: (_, _) => null);

final aktivitasProvider = FutureProvider.autoDispose<List<Aktivitas>>(
    (ref) => ref.watch(layananAdminProvider)!.aktivitas(100),
    retry: (_, _) => null);

/// Salinan yang aman diubah tanpa menyentuh isi aslinya.
DrafPanduan salinDraf(Map<String, dynamic> isi, KelasDaun kelas) => DrafPanduan.dariJson(
    {...jsonDecode(jsonEncode(isi)) as Map<String, dynamic>, 'kelas': kelas.id});

/// Mengecilkan foto dan menulisnya ulang sebagai JPEG, sehingga lokasi dan data
/// kamera di dalam foto asli tidak ikut terbit.
typedef SiapkanGambar = Future<Uint8List> Function(File foto);

final siapkanGambarProvider = Provider<SiapkanGambar>((_) => siapkanGambar);

const int _sisiGambar = 1280;

Future<Uint8List> siapkanGambar(File foto) async {
  try {
    final codec = await ui.instantiateImageCodecWithSize(
        await ui.ImmutableBuffer.fromFilePath(foto.path), getTargetSize: (l, t) {
      final skala = _sisiGambar / (l > t ? l : t);
      return skala >= 1
          ? const ui.TargetImageSize()
          : ui.TargetImageSize(width: (l * skala).round(), height: (t * skala).round());
    });
    final gambar = (await codec.getNextFrame()).image;
    codec.dispose();
    final (lebar, tinggi) = (gambar.width, gambar.height);
    final piksel = (await gambar.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer;
    gambar.dispose();
    return await Isolate.run(() => img.encodeJpg(
        img.Image.fromBytes(
            width: lebar, height: tinggi, bytes: piksel, numChannels: 4),
        quality: 85));
  } catch (_) {
    throw const FotoTidakTerbaca();
  }
}

/// Menyimpan foto di HP ini dengan nama sidiknya, sama seperti di HP petani.
String simpanGambar(Directory folder, Uint8List jpg) {
  final nama = '${sha256.convert(jpg)}.jpg';
  folder.createSync(recursive: true);
  File(join(folder.path, nama)).writeAsBytesSync(jpg, flush: true);
  return nama;
}

/// Kalimat untuk admin, sesuai sebab kegagalannya.
String sebabGagal(Object e) => switch (e) {
      SandiSalah() => 'Email atau kata sandi salah',
      TerlaluSering() => 'Terlalu sering mencoba. Tunggu beberapa menit, lalu coba lagi.',
      HakDicabut() => 'Akun ini tidak memiliki akses admin.',
      VersiBerubah(:final versi) =>
        'Admin lain sudah menerbitkan versi $versi. Draf Anda tetap tersimpan. Buka lagi '
            'draf ini dari daftar panduan, lalu periksa perbedaannya.',
      IzinDriveDitolak() =>
        'Google Drive belum diizinkan. Pilih akun Google SIPADI, lalu izinkan aksesnya.',
      BerbagiDitolak() || GambarTidakTerbaca() =>
        'Gambar belum bisa dibaca petani. Periksa pengaturan berbagi di akun Google Drive.',
      GambarTidakAda() =>
        'Ada foto yang tidak tersimpan di HP ini. Hapus foto itu, lalu pilih lagi.',
      _ => 'Belum tersambung ke server. Periksa internet, lalu coba lagi.',
    };
