import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/rute.dart';
import 'core/db/basis_data.dart';
import 'features/profil/profil.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Dibaca sebelum runApp selagi splash sistem tampil; tanpa timer tambahan.
  final repo = ProfilSqlite(await bukaBasisData());
  final profil = await repo.baca();
  runApp(ProviderScope(
    overrides: [profilRepositoryProvider.overrideWithValue(repo)],
    child: SipadiApp(
      lokasiAwal: profil.sudahSambutan ? Rute.beranda : Rute.sambutan,
    ),
  ));
}
