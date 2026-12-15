import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

const String namaBawaan = 'Petani';
const int panjangNamaMaks = 30;

/// Profil lokal satu instalasi (PRD tabel `profil`, id tetap 1).
class Profil {
  const Profil({this.nama = namaBawaan, this.sudahSambutan = false});

  final String nama;
  final bool sudahSambutan;
}

/// Rapikan spasi, kosong menjadi "Petani", potong 30 karakter.
String normalisasiNama(String? masukan) {
  final rapi = (masukan ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
  if (rapi.isEmpty) return namaBawaan;
  return rapi.characters.take(panjangNamaMaks).toString().trimRight();
}

abstract interface class ProfilRepository {
  Future<Profil> baca();
  Future<void> simpan(Profil p);
}

class ProfilSqlite implements ProfilRepository {
  ProfilSqlite(this._db);

  final Database _db;

  @override
  Future<Profil> baca() async {
    final baris = await _db.query('profil', where: 'id = 1');
    if (baris.isEmpty) return const Profil();
    return Profil(
      nama: baris.first['nama']! as String,
      sudahSambutan: baris.first['sudah_sambutan'] == 1,
    );
  }

  @override
  Future<void> simpan(Profil p) => _db.update(
        'profil',
        {'nama': normalisasiNama(p.nama), 'sudah_sambutan': p.sudahSambutan ? 1 : 0},
        where: 'id = 1',
      );
}

/// Di-override di `main` dengan [ProfilSqlite] dan di tes dengan repositori memori.
final profilRepositoryProvider =
    Provider<ProfilRepository>((_) => throw UnimplementedError('profilRepositoryProvider'));

class ProfilNotifier extends AsyncNotifier<Profil> {
  @override
  Future<Profil> build() => ref.read(profilRepositoryProvider).baca();

  Future<void> selesaikanSambutan({String? nama}) async {
    final lama = state.value ?? const Profil();
    final baru = Profil(
      nama: nama == null ? lama.nama : normalisasiNama(nama),
      sudahSambutan: true,
    );
    await ref.read(profilRepositoryProvider).simpan(baru);
    state = AsyncData(baru);
  }
}

final profilProvider = AsyncNotifierProvider<ProfilNotifier, Profil>(ProfilNotifier.new);
