import 'dart:async';

import 'package:padi_scan/features/suara/suara.dart';

/// Mesin suara yang mencatat ucapannya. Kalimat selesai saat [lanjut] dipanggil.
class MesinSuaraPalsu implements MesinSuara {
  bool ada = true;
  bool gagal = false;
  double? laju;
  final ucapan = <String>[];
  Completer<void>? _kini;

  void lanjut() => _kini!.complete();

  @override
  Future<bool> siap() async => ada;

  @override
  Future<void> ucapkan(String kalimat, double laju) {
    if (gagal) throw StateError('rusak');
    ucapan.add(kalimat);
    this.laju = laju;
    return (_kini = Completer<void>()).future;
  }

  @override
  Future<void> henti() async {
    if (_kini case final k? when !k.isCompleted) k.complete();
  }
}
