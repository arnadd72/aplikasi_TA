import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show join;

import '../../core/jaringan/jaringan.dart';
import '../../core/pengaturan/pengaturan.dart';
import '../beranda/data_beranda.dart' show jamProvider;
import 'draf_panduan.dart';
import 'panduan.dart';

/// Panduan terbit milik admin. Semua panggilan langsung ke server, bukan cache.
abstract interface class SumberKonten {
  /// Versi terbit tiap kelas. Kelas yang belum pernah terbit tidak ikut.
  Future<List<PanduanTerbit>> terbit();

  Future<Uint8List> gambar(GambarPanduan g);
}

/// Null bila aplikasi dibangun tanpa alamat layanan.
final sumberKontenProvider = Provider<SumberKonten?>((_) => null);

bool cocok(GambarPanduan g, List<int> bita) => g.berkas == '${sha256.convert(bita)}.jpg';

/// Mengunduh versi baru dan mengaktifkannya hanya bila lengkap (PRD 5.1).
class MesinSinkron {
  const MesinSinkron(this.sumber, this.repo, this.folder);

  final SumberKonten sumber;
  final PanduanRepository repo;
  final Directory folder;

  /// Melempar bila server tidak terjangkau. Kelas yang gagal dihitung
  /// [tertunda] dan tetap memakai versi lengkap terakhirnya.
  Future<({int baru, int tertunda})> jalankan() async {
    var (baru, tertunda) = (0, 0);
    for (final p in await sumber.terbit()) {
      try {
        if (await _perbarui(p)) baru++;
      } catch (e) {
        debugPrint('Panduan ${p.kelas.id} v${p.versi} belum bisa dipasang: $e');
        tertunda++;
      }
    }
    return (baru: baru, tertunda: tertunda);
  }

  Future<bool> _perbarui(PanduanTerbit p) async {
    final kini = (await repo.aktif(p.kelas)).versi;
    if (p.versi < kini) return false;
    final draf = DrafPanduan.dariJson({...p.isi, 'kelas': p.kelas.id});
    if (draf.kekurangan() case final k when k.isNotEmpty) throw FormatException('$k');
    final diunduh = await lengkapiGambar(draf.gambar);
    if (p.versi == kini) return diunduh > 0;
    await repo.pasang(p);
    return true;
  }

  /// Mengunduh gambar yang belum ada atau rusak. Mengembalikan jumlahnya.
  Future<int> lengkapiGambar(List<GambarPanduan> gambar) async {
    var n = 0;
    for (final g in gambar) {
      if (g.bawaan) continue;
      final f = File(join(folder.path, g.berkas));
      if (f.existsSync() && cocok(g, await f.readAsBytes())) continue;
      final bita = await sumber.gambar(g);
      if (!cocok(g, bita)) throw const FormatException('isi gambar tidak cocok');
      await folder.create(recursive: true);
      // Ditulis ke samping dulu, supaya berkas setengah jadi tidak pernah dipakai.
      final sementara = File('${f.path}.unduh');
      await sementara.writeAsBytes(bita, flush: true);
      await sementara.rename(f.path);
      n++;
    }
    return n;
  }
}

enum HasilKonten { terbaru, diperbarui, tertunda, gagal }

class StatusKonten {
  const StatusKonten({this.terakhir, this.tertunda = 0, this.berjalan = false});

  /// Pemeriksaan terakhir yang benar-benar dijawab server.
  final DateTime? terakhir;

  /// Panduan baru yang unduhannya belum lengkap.
  final int tertunda;
  final bool berjalan;
}

final kontenProvider = AsyncNotifierProvider<KontenNotifier, StatusKonten>(KontenNotifier.new);

/// Satu proses pembaruan untuk semua pemicu: aplikasi dibuka atau aktif lagi,
/// internet pulih, dan tombol "Perbarui konten".
class KontenNotifier extends AsyncNotifier<StatusKonten> {
  static const _jedaUlang = [
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 2),
    Duration(minutes: 5),
    Duration(minutes: 10),
  ];

  Future<HasilKonten>? _jalan;
  bool _dimintaLagi = false;
  Timer? _ulang;
  int _gagal = 0;

  PengaturanRepository get _pengaturan => ref.read(pengaturanRepositoryProvider);

  @override
  Future<StatusKonten> build() async {
    ref.onDispose(jeda);
    final t = int.tryParse(await _pengaturan.baca(Kunci.kontenTerakhir) ?? '');
    return StatusKonten(
      terakhir: t == null ? null : DateTime.fromMillisecondsSinceEpoch(t),
      tertunda: int.tryParse(await _pengaturan.baca(Kunci.kontenTertunda) ?? '') ?? 0,
    );
  }

  Future<HasilKonten> segarkan() {
    final sumber = ref.read(sumberKontenProvider);
    if (sumber == null || ref.read(offlineProvider).value == true) {
      return Future.value(HasilKonten.gagal);
    }
    _dimintaLagi = _jalan != null;
    return _jalan ??= _proses(sumber).whenComplete(() => _jalan = null);
  }

  /// Menghentikan percobaan ulang selagi aplikasi tidak dipakai.
  void jeda() {
    _ulang?.cancel();
    _ulang = null;
  }

  Future<HasilKonten> _proses(SumberKonten sumber) async {
    jeda();
    final awal = await future;
    state = AsyncData(
        StatusKonten(terakhir: awal.terakhir, tertunda: awal.tertunda, berjalan: true));
    var hasil = await _sekali(sumber);
    if (hasil == HasilKonten.gagal && _dimintaLagi && ref.mounted) hasil = await _sekali(sumber);
    if (!ref.mounted) return hasil;
    if (hasil == HasilKonten.gagal) state = AsyncData(awal);
    if (hasil == HasilKonten.gagal || hasil == HasilKonten.tertunda) {
      _ulang = Timer(_jedaUlang[_gagal.clamp(0, _jedaUlang.length - 1)], segarkan);
      _gagal++;
    } else {
      _gagal = 0;
    }
    return hasil;
  }

  Future<HasilKonten> _sekali(SumberKonten sumber) async {
    try {
      final h = await MesinSinkron(
              sumber, ref.read(panduanRepositoryProvider), ref.read(folderPanduanProvider))
          .jalankan();
      if (!ref.mounted) return HasilKonten.gagal;
      final kini = ref.read(jamProvider)();
      if (h.baru > 0) ref.invalidate(semuaPanduanProvider);
      state = AsyncData(StatusKonten(terakhir: kini, tertunda: h.tertunda));
      await _pengaturan.tulis(Kunci.kontenTerakhir, '${kini.millisecondsSinceEpoch}');
      await _pengaturan.tulis(Kunci.kontenTertunda, h.tertunda == 0 ? null : '${h.tertunda}');
      return h.tertunda > 0
          ? HasilKonten.tertunda
          : h.baru > 0
              ? HasilKonten.diperbarui
              : HasilKonten.terbaru;
    } catch (e) {
      debugPrint('Panduan belum bisa diperiksa: ${e.runtimeType}');
      return HasilKonten.gagal;
    }
  }
}

/// Tombol "Perbarui konten" di Profil.
Future<void> perbaruiKonten(BuildContext context, WidgetRef ref) async {
  final pesan = ScaffoldMessenger.of(context);
  final hasil = await ref.read(kontenProvider.notifier).segarkan();
  pesan
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(switch (hasil) {
        HasilKonten.terbaru => 'Panduan sudah yang terbaru',
        HasilKonten.diperbarui => 'Panduan berhasil diperbarui',
        HasilKonten.tertunda =>
          'Ada panduan yang belum lengkap diunduh. Panduan lama tetap bisa dibaca.',
        HasilKonten.gagal =>
          'Belum bisa memeriksa panduan. Cek internet, lalu coba lagi. Panduan di HP tetap bisa dibaca.',
      }),
    ));
}
