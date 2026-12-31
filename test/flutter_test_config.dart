import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Muat font asli agar lebar teks di tes sama dengan di HP, sehingga tes
/// posisi Beranda bermakna (font tes bawaan jauh lebih lebar).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader('PlusJakartaSans');
  for (final bobot in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/PlusJakartaSans-$bobot.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
  // Ikon Material Symbols dari aset paket, agar golden menampilkan ikon asli.
  final ikon = FontLoader('IkonSipadi')
    ..addFont(rootBundle.load('assets/fonts/IkonSipadi.ttf'));
  await ikon.load();
  // Ikon bawaan Flutter, dipakai kalender.
  final bawaan = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await bawaan.load();
  await testMain();
}
