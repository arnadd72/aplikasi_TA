import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../core/pengaturan/pengaturan.dart';

const pesanTanpaSuara =
    'Suara bahasa Indonesia belum terpasang. Teks tetap bisa dibaca.';

/// Kecepatan bicara. Namanya tersimpan di basis data; jangan diubah.
enum KecepatanSuara {
  pelan('Pelan', .38),
  sedang('Sedang', .5),
  cepat('Cepat', .65);

  const KecepatanSuara(this.label, this.laju);

  final String label;

  /// 0,5 adalah kecepatan biasa mesin suara Android.
  final double laju;
}

abstract interface class MesinSuara {
  /// False bila mesin suara atau bahasa Indonesianya tidak ada.
  Future<bool> siap();

  /// Selesai saat kalimatnya habis atau dihentikan. Melempar bila gagal.
  Future<void> ucapkan(String kalimat, double laju);

  Future<void> henti();
}

class MesinSuaraHp implements MesinSuara {
  final _tts = FlutterTts();
  Completer<void>? _selesai;

  @override
  Future<bool> siap() async {
    void tuntas() => _selesai?.isCompleted ?? true ? null : _selesai!.complete();
    _tts
      ..setCompletionHandler(tuntas)
      ..setCancelHandler(tuntas)
      ..setErrorHandler((e) {
        if (!(_selesai?.isCompleted ?? true)) _selesai!.completeError(StateError('$e'));
      });
    if (await _tts.isLanguageAvailable('id-ID') != true) return false;
    await _tts.setLanguage('id-ID');
    return true;
  }

  @override
  Future<void> ucapkan(String kalimat, double laju) async {
    final selesai = _selesai = Completer<void>();
    await _tts.setSpeechRate(laju);
    if (await _tts.speak(kalimat) != 1) throw StateError('Suara tidak bisa diputar');
    await selesai.future;
  }

  @override
  Future<void> henti() async => _tts.stop();
}

final mesinSuaraProvider = Provider<MesinSuara>((_) => MesinSuaraHp());

class KecepatanNotifier extends AsyncNotifier<KecepatanSuara> {
  @override
  Future<KecepatanSuara> build() async =>
      KecepatanSuara.values.asNameMap()[
          await ref.read(pengaturanRepositoryProvider).baca(Kunci.kecepatanSuara)] ??
      KecepatanSuara.sedang;

  Future<void> ubah(KecepatanSuara k) async {
    await ref.read(pengaturanRepositoryProvider).tulis(Kunci.kecepatanSuara, k.name);
    state = AsyncData(k);
  }
}

final kecepatanSuaraProvider =
    AsyncNotifierProvider<KecepatanNotifier, KecepatanSuara>(KecepatanNotifier.new);

final suaraProvider = NotifierProvider<SuaraNotifier, Object?>(SuaraNotifier.new);

/// Nilainya pemilik bacaan yang sedang diputar, atau null bila diam. Hanya satu
/// bacaan yang berbunyi pada satu waktu.
class SuaraNotifier extends Notifier<Object?> {
  @override
  Object? build() {
    // Berhenti juga saat petani keluar dari aplikasi.
    final siklus = AppLifecycleListener(onPause: () => henti());
    ref.onDispose(siklus.dispose);
    return null;
  }

  MesinSuara get _mesin => ref.read(mesinSuaraProvider);

  /// Membacakan [kalimat] satu per satu. False bila suaranya tidak tersedia.
  Future<bool> bacakan(Object pemilik, List<String> kalimat) async {
    await henti();
    state = pemilik;
    try {
      if (!await _mesin.siap()) return false;
      final laju = (await ref.read(kecepatanSuaraProvider.future)).laju;
      for (final k in kalimat) {
        if (state != pemilik) break;
        await _mesin.ucapkan(k, laju);
      }
      return true;
    } catch (e) {
      debugPrint('Suara gagal: $e');
      return false;
    } finally {
      if (ref.mounted && state == pemilik) state = null;
    }
  }

  /// Bila [pemilik] diisi, hanya berhenti bila bacaannya yang sedang diputar.
  Future<void> henti([Object? pemilik]) async {
    if (!ref.mounted || state == null || (pemilik != null && state != pemilik)) return;
    state = null;
    try {
      await _mesin.henti();
    } catch (e) {
      debugPrint('Suara tidak bisa dihentikan: $e');
    }
  }
}
