import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../lahan/lahan.dart';
import '../panduan/panduan.dart';
import 'gambar_model.dart';
import 'kelas_daun.dart';
import 'mutu_foto.dart';
import 'pemeriksaan.dart';
import 'pengenal.dart';

sealed class StatusPeriksa {
  const StatusPeriksa();
}

/// Belum ada foto.
class Kosong extends StatusPeriksa {
  const Kosong();
}

class FotoRusak extends StatusPeriksa {
  const FotoRusak();
}

sealed class AdaFoto extends StatusPeriksa {
  const AdaFoto(this.foto);

  final File foto;
}

/// Foto sedang dibaca dan mutunya dinilai.
class Membaca extends AdaFoto {
  const Membaca(super.foto);
}

class Siap extends AdaFoto {
  const Siap(super.foto, this.mutu);

  final MutuFoto mutu;
}

class Memeriksa extends AdaFoto {
  const Memeriksa(super.foto);
}

enum StatusSimpan { belum, menyimpan, tersimpan, gagal }

class Dikenali extends AdaFoto {
  const Dikenali(super.foto,
      {required this.kelas,
      required this.skor,
      required this.panduan,
      required this.waktu,
      this.simpan = StatusSimpan.belum});

  final KelasDaun kelas;
  final double skor;
  final Panduan panduan;
  final DateTime waktu;
  final StatusSimpan simpan;

  Dikenali denganSimpan(StatusSimpan s) => Dikenali(foto,
      kelas: kelas, skor: skor, panduan: panduan, waktu: waktu, simpan: s);
}

/// Skor tertinggi di bawah [ambangSkor].
class BelumDikenali extends AdaFoto {
  const BelumDikenali(super.foto);
}

/// Model tidak bisa dijalankan; berbeda dari [BelumDikenali].
class Gagal extends AdaFoto {
  const Gagal(super.foto);
}

/// Pembuka model, diganti di tes.
final bukaPengenalProvider =
    Provider<Future<Pengenal> Function()>((_) => PengenalTflite.buka);

final alurPeriksaProvider =
    NotifierProvider<AlurPeriksa, StatusPeriksa>(AlurPeriksa.new);

/// Alur satu foto dari dipilih sampai tersimpan (PRD 3.1).
class AlurPeriksa extends Notifier<StatusPeriksa> {
  /// Naik setiap kali foto dipilih, diperiksa atau dibatalkan. Hasil yang
  /// datang dengan nomor lama diabaikan.
  int _nomor = 0;
  Float32List? _tensor;
  Future<Pengenal>? _pengenal;

  @override
  StatusPeriksa build() {
    ref.onDispose(() => _pengenal?.then((p) => p.tutup()).ignore());
    return const Kosong();
  }

  Future<void> pilihFoto(File foto) async {
    final nomor = ++_nomor;
    _tensor = null;
    state = Membaca(foto);
    StatusPeriksa baru;
    Float32List? tensor;
    try {
      final (mutu, t) = await _siapkan(await bacaGambar(await foto.readAsBytes()));
      tensor = t;
      baru = mutu == MutuFoto.kosong ? const FotoRusak() : Siap(foto, mutu);
    } on Exception catch (e) {
      debugPrint('Foto tidak bisa dibaca: $e');
      baru = const FotoRusak();
    }
    if (nomor != _nomor) return;
    _tensor = tensor;
    state = baru;
  }

  /// Juga dipakai "Coba lagi" setelah [Gagal].
  Future<void> periksa() async {
    final s = state;
    if (s is! Siap && s is! Gagal) return;
    final foto = (s as AdaFoto).foto;
    final nomor = ++_nomor;
    state = Memeriksa(foto);
    StatusPeriksa baru;
    try {
      final skor = await (await _buka()).skor(_tensor!);
      if (skor.any((n) => !n.isFinite)) throw StateError('Skor tidak sah: $skor');
      var atas = 0;
      for (var i = 1; i < skor.length; i++) {
        if (skor[i] > skor[atas]) atas = i;
      }
      if (skor[atas] < ambangSkor) {
        baru = BelumDikenali(foto);
      } else {
        final kelas = KelasDaun.values[atas];
        baru = Dikenali(foto,
            kelas: kelas,
            skor: skor[atas],
            panduan: await ref.read(panduanRepositoryProvider).aktif(kelas),
            waktu: DateTime.now());
      }
    } catch (e) {
      debugPrint('Pemeriksaan gagal: $e');
      baru = Gagal(foto);
    }
    if (nomor == _nomor) state = baru;
  }

  /// Model dibuka sekali lalu dipakai ulang. Bila gagal, lain kali dicoba lagi.
  Future<Pengenal> _buka() async {
    try {
      return await (_pengenal ??= ref.read(bukaPengenalProvider)());
    } catch (_) {
      _pengenal = null;
      rethrow;
    }
  }

  Future<void> simpan() async {
    final s = state;
    if (s is! Dikenali ||
        s.simpan == StatusSimpan.menyimpan ||
        s.simpan == StatusSimpan.tersimpan) {
      return;
    }
    final nomor = _nomor;
    state = s.denganSimpan(StatusSimpan.menyimpan);
    StatusSimpan hasil;
    try {
      await ref.read(pemeriksaanRepositoryProvider).simpan(
            // Tetap sama saat dicoba lagi, jadi tidak pernah tersimpan dua kali.
            id: '${s.waktu.microsecondsSinceEpoch}',
            foto: s.foto,
            kelas: s.kelas,
            versiPanduan: s.panduan.versi,
            skor: s.skor,
            waktu: s.waktu,
            lahanId: ref.read(lahanTerpilihProvider)?.id,
          );
      hasil = StatusSimpan.tersimpan;
      ref.invalidate(riwayatProvider);
    } catch (e) {
      debugPrint('Hasil gagal disimpan: $e');
      hasil = StatusSimpan.gagal;
    }
    if (nomor == _nomor) state = s.denganSimpan(hasil);
  }

  void batal() {
    _nomor++;
    _tensor = null;
    state = const Kosong();
  }
}

/// Di luar kelas supaya isolate hanya membawa gambarnya.
Future<(MutuFoto, Float32List)> _siapkan(GambarRgba g) => Isolate.run(
    () => (nilaiMutu(g), keTensor(kecilkan(g, sisiModel, sisiModel))));
