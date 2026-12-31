import 'package:flutter/material.dart';

import 'warna.dart';

export 'warna.dart';

const String fontSipadi = 'PlusJakartaSans';

/// Radius dan spasi (desain bagian 3.3).
abstract final class Bentuk {
  static const double kecil = 8;
  static const double sedang = 12;
  static const double kartu = 16;
  static const double lembar = 28;
  static const double margin = 16;
}

/// Token gerak (desain bagian 7.1).
abstract final class Gerak {
  static const sentuh = Duration(milliseconds: 100);
  static const pendek = Duration(milliseconds: 200);
  static const sedang = Duration(milliseconds: 300);
  static const panjang = Duration(milliseconds: 400);
  static const keluar = Duration(milliseconds: 150);

  /// Crossfade tetap 100 ms saat "Hapus animasi" aktif (desain 7.5).
  static Duration crossfade(BuildContext c) =>
      MediaQuery.disableAnimationsOf(c) ? sentuh : pendek;
}

TextStyle _gaya(double ukuran, double tinggiBaris, FontWeight bobot) => TextStyle(
      fontFamily: fontSipadi,
      fontSize: ukuran,
      height: tinggiBaris / ukuran,
      fontWeight: bobot,
      // Bawaan Material 3 merenggangkan huruf sampai 0,5; desain tidak.
      letterSpacing: 0,
      color: Warna.tinta,
    );

ThemeData buatTema() {
  const skema = ColorScheme(
    brightness: Brightness.light,
    primary: Warna.primer,
    onPrimary: Warna.diAtasPrimer,
    primaryContainer: Warna.wadahPrimer,
    onPrimaryContainer: Warna.diAtasWadahPrimer,
    secondary: Warna.diAtasWadahLangit,
    onSecondary: Warna.diAtasPrimer,
    secondaryContainer: Warna.wadahLangit,
    onSecondaryContainer: Warna.diAtasWadahLangit,
    error: Warna.galat,
    onError: Warna.diAtasPrimer,
    surface: Warna.permukaan,
    onSurface: Warna.tinta,
    onSurfaceVariant: Warna.tintaLembut,
    surfaceContainerLow: Warna.kartu,
    surfaceContainerHighest: Warna.kartuTegas,
    outline: Warna.tintaLembut,
    outlineVariant: Warna.garis,
    inverseSurface: Warna.tintaPekat,
    onInverseSurface: Warna.diAtasPrimer,
  );

  final teks = TextTheme(
    displaySmall: _gaya(34, 40, FontWeight.w800)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    headlineSmall: _gaya(24, 32, FontWeight.w800),
    titleLarge: _gaya(20, 28, FontWeight.w700),
    titleMedium: _gaya(17, 24, FontWeight.w700),
    bodyLarge: _gaya(17, 26, FontWeight.w400),
    bodyMedium: _gaya(15, 22, FontWeight.w400),
    labelLarge: _gaya(16, 24, FontWeight.w700),
    labelMedium: _gaya(13, 18, FontWeight.w600),
    labelSmall: _gaya(12, 16, FontWeight.w500),
  );

  const pil = StadiumBorder();
  const ukuranTombol = Size(64, 56);

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    fontFamily: fontSipadi,
    textTheme: teks,
    iconTheme: const IconThemeData(size: 24, color: Warna.tinta),
    scaffoldBackgroundColor: Warna.permukaan,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: ukuranTombol,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: pil,
        textStyle: teks.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: ukuranTombol,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: pil,
        foregroundColor: Warna.tinta,
        backgroundColor: Warna.permukaan,
        side: const BorderSide(color: Warna.garis, width: 1.5),
        textStyle: teks.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: teks.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Warna.permukaan,
      hintStyle: teks.bodyLarge!.copyWith(color: Warna.tintaLembut),
      contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 15),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Bentuk.sedang)),
        borderSide: BorderSide(color: Warna.garis, width: 1.5),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Bentuk.sedang)),
        borderSide: BorderSide(color: Warna.garis, width: 1.5),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Bentuk.sedang)),
        borderSide: BorderSide(color: Warna.primer, width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Bentuk.sedang)),
        borderSide: BorderSide(color: Warna.galat, width: 2),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Warna.tintaPekat,
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Warna.permukaan,
      modalBarrierColor: Warna.tirai,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Bentuk.lembar)),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: PredictiveBackPageTransitionsBuilder()},
    ),
  );
}
