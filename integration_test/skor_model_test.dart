import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/bantu/uji_skor.dart';

/// Jalankan di HP setelah foto uji disalin dengan `adb push`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('skor 928 foto uji di HP', (t) async {
    await t.runAsync(() => ujiSkor(
        '/storage/emulated/0/Android/data/id.ac.telkomuniversity.padi_scan/files/uji'));
  }, timeout: const Timeout(Duration(minutes: 20)));
}
