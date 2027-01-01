import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/core/pengaturan/pengaturan.dart';
import 'package:padi_scan/features/beranda/data_beranda.dart';
import 'package:padi_scan/features/cuaca/cuaca.dart';
import 'package:padi_scan/features/cuaca/layanan_cuaca.dart';
import 'package:padi_scan/features/cuaca/status_cuaca.dart';

import '../../bantu/cuaca.dart';

void main() {
  late LayananCuacaPalsu layanan;
  late DateTime kini;
  late ProviderContainer c;
  final w = Wilayah(nama: 'Sokaraja', lat: -7.46, lon: 109.29);

  setUp(() {
    layanan = LayananCuacaPalsu();
    kini = DateTime(2027, 1, 1, 8, 30);
    c = ProviderContainer(overrides: [
      pengaturanRepositoryProvider.overrideWithValue(PengaturanMemori()),
      simpananCuacaProvider.overrideWithValue(SimpananCuacaMemori()),
      layananCuacaProvider.overrideWithValue(layanan),
      cariLokasiProvider.overrideWithValue(() async => (-7.4561, 109.2891)),
      jamProvider.overrideWithValue(() => kini),
    ]);
    addTearDown(c.dispose);
    c.listen(cuacaProvider, (_, _) {});
  });

  CuacaNotifier kendali() => c.read(cuacaProvider.notifier);
  StatusCuaca status() => c.read(cuacaProvider).requireValue;

  test('belum memilih wilayah: tidak ada permintaan', () async {
    expect(await c.read(cuacaProvider.future), isA<TanpaWilayah>());
    await kendali().segarkan(paksa: true);
    expect(layanan.diminta, 0);
  });

  test('baru diminta lagi setelah 15 menit', () async {
    await kendali().pilih(w);
    expect((status() as AdaCuaca).data.kini!.suhuC, 27.2);
    kini = kini.add(const Duration(minutes: 14));
    await kendali().segarkan();
    expect(layanan.diminta, 1);
    kini = kini.add(const Duration(minutes: 1));
    await kendali().segarkan();
    expect(layanan.diminta, 2);
    expect((status() as AdaCuaca).data.diambil, kini);
  });

  test('pemicu bersamaan menjadi satu permintaan', () async {
    await kendali().pilih(w);
    kini = kini.add(const Duration(minutes: 20));
    await Future.wait([kendali().segarkan(), kendali().segarkan()]);
    expect(layanan.diminta, 2);
  });

  test('offline: data lama dipakai selama berlaku, lalu tidak tersedia', () async {
    await kendali().pilih(w);
    layanan.galat = const SocketException('offline');
    kini = kini.add(const Duration(minutes: 50));
    await kendali().segarkan();
    expect((status() as AdaCuaca).data.kini, isNotNull);
    kini = kini.add(const Duration(minutes: 20));
    await kendali().segarkan();
    expect((status() as AdaCuaca).data.kini, isNull);
    kini = kini.add(const Duration(days: 1));
    await kendali().segarkan();
    expect(status(), isA<TidakTersedia>());
    layanan.galat = null;
    await kendali().segarkan();
    expect(status(), isA<AdaCuaca>());
  });

  test('wilayah diganti selagi menunggu: jawaban lama diabaikan', () async {
    await kendali().pilih(w);
    kini = kini.add(const Duration(minutes: 20));
    final tahan = layanan.tahan = Completer<void>();
    final lama = kendali().segarkan();
    await pumpEventQueue();
    layanan.tahan = null;
    await kendali().pilih(Wilayah(nama: 'Cilacap', lat: -7.7, lon: 109));
    tahan.complete();
    await lama;
    expect((status() as AdaCuaca).wilayah.nama, 'Cilacap');
  });

  test('lokasi HP: nama dari layanan, satu permintaan, koordinat dibulatkan', () async {
    await kendali().pakaiLokasi();
    final s = status() as AdaCuaca;
    expect((s.wilayah.nama, s.wilayah.dariGps, s.wilayah.id), ('Sokaraja', true, '-7.46,109.29'));
    expect(layanan.diminta, 1);
  });

  test('lokasi HP saat offline tidak mengganti wilayah lama', () async {
    await kendali().pilih(w);
    layanan.galat = const SocketException('offline');
    await expectLater(kendali().pakaiLokasi(), throwsA(isA<SocketException>()));
    expect((status() as AdaCuaca).wilayah.dariGps, isFalse);
  });
}
