import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Benar bila HP tidak tersambung ke jaringan apa pun. Hanya untuk penanda
/// "Offline"; tersambung belum tentu berarti internetnya jalan.
final offlineProvider = StreamProvider<bool>((_) async* {
  final jaringan = Connectivity();
  bool putus(List<ConnectivityResult> h) => h.contains(ConnectivityResult.none);
  yield putus(await jaringan.checkConnectivity());
  yield* jaringan.onConnectivityChanged.map(putus);
});
