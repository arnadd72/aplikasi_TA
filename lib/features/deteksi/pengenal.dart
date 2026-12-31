import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_litert/flutter_litert.dart';

import 'gambar_model.dart';
import 'kelas_daun.dart';

/// Skor mentah terendah yang diterima, dari analisis data validasi.
const double ambangSkor = 0.73588014;

/// SHA-256 berkas model, dicatat pada setiap hasil yang disimpan.
const String idModel = '4063fa01ec9e3c12f27c7dd9ca4cf72bceedfdb78a68316bbdb093e07a648328';

const String asetModel = 'assets/model/mobilenetv2_rice_leaf.tflite';

abstract interface class Pengenal {
  /// Empat skor sesuai urutan [KelasDaun].
  Future<List<double>> skor(Float32List tensor);
  Future<void> tutup();
}

class PengenalTflite implements Pengenal {
  PengenalTflite._(this._interpreter);

  final Interpreter _interpreter;

  /// Satu interpreter hanya boleh dipakai satu pemeriksaan pada satu waktu.
  Future<void> _antrean = Future.value();

  /// Hanya CPU, supaya skornya sama di semua HP.
  static Future<PengenalTflite> buka() async {
    final interpreter = await Interpreter.fromAsset(asetModel);
    try {
      interpreter.allocateTensors();
      final masuk = interpreter.getInputTensor(0).shape;
      final keluar = interpreter.getOutputTensor(0).shape;
      if (!listEquals(masuk, [1, sisiModel, sisiModel, 3]) ||
          !listEquals(keluar, [1, KelasDaun.values.length])) {
        throw StateError('Bentuk model tidak sesuai: $masuk, $keluar');
      }
      return PengenalTflite._(interpreter);
    } catch (_) {
      interpreter.close();
      rethrow;
    }
  }

  @override
  Future<List<double>> skor(Float32List tensor) {
    final alamat = _interpreter.address;
    final hasil = _antrean.then((_) => _jalankan(alamat, tensor));
    _antrean = hasil.then((_) {}, onError: (_) {});
    return hasil;
  }

  @override
  Future<void> tutup() => _antrean = _antrean.then((_) => _interpreter.close());
}

/// Fungsi terpisah agar isolate hanya membawa alamat dan tensor.
/// `Isolate.run` meneruskan galat; `IsolateInterpreter` bawaan paket justru
/// menunggu selamanya bila inferensinya gagal.
Future<List<double>> _jalankan(int alamat, Float32List tensor) => Isolate.run(() {
      final interpreter = Interpreter.fromAddress(alamat);
      interpreter.getInputTensor(0).data =
          tensor.buffer.asUint8List(tensor.offsetInBytes, tensor.lengthInBytes);
      interpreter.invoke();
      final data = Uint8List.fromList(interpreter.getOutputTensor(0).data);
      return data.buffer.asFloat32List().toList();
    });
