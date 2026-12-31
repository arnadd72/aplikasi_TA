import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'avatar.dart';

export 'avatar.dart';

const String namaBawaan = 'Petani';
const int panjangNamaMaks = 30;

/// Pilihan ukuran teks aplikasi, dikalikan dengan skala sistem (desain 3.2).
/// Namanya tersimpan di basis data; jangan diubah.
enum UkuranTeks {
  normal('Normal', 1),
  besar('Besar', 1.2),
  terbesar('Terbesar', 1.4);

  const UkuranTeks(this.label, this.skala);

  final String label;
  final double skala;
}

/// Profil lokal satu instalasi (PRD tabel `profil`, id tetap 1).
class Profil {
  const Profil({
    this.nama = namaBawaan,
    this.sudahSambutan = false,
    this.ukuranTeks = UkuranTeks.normal,
    this.avatar = Avatar.caping,
  });

  final String nama;
  final bool sudahSambutan;
  final UkuranTeks ukuranTeks;
  final Avatar avatar;

  Profil salin({
    String? nama,
    bool? sudahSambutan,
    UkuranTeks? ukuranTeks,
    Avatar? avatar,
  }) =>
      Profil(
        nama: nama ?? this.nama,
        sudahSambutan: sudahSambutan ?? this.sudahSambutan,
        ukuranTeks: ukuranTeks ?? this.ukuranTeks,
        avatar: avatar ?? this.avatar,
      );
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
      ukuranTeks: UkuranTeks.values.byName(baris.first['ukuran_teks']! as String),
      avatar: Avatar.values.asNameMap()[baris.first['avatar']] ?? Avatar.caping,
    );
  }

  @override
  Future<void> simpan(Profil p) => _db.update(
        'profil',
        {
          'nama': normalisasiNama(p.nama),
          'sudah_sambutan': p.sudahSambutan ? 1 : 0,
          'ukuran_teks': p.ukuranTeks.name,
          'avatar': p.avatar.name,
        },
        where: 'id = 1',
      );
}

/// Di-override di `main` dengan [ProfilSqlite] dan di tes dengan repositori memori.
final profilRepositoryProvider =
    Provider<ProfilRepository>((_) => throw UnimplementedError('profilRepositoryProvider'));

class ProfilNotifier extends AsyncNotifier<Profil> {
  @override
  Future<Profil> build() => ref.read(profilRepositoryProvider).baca();

  Future<void> selesaikanSambutan({String? nama}) => _ubah((p) => p.salin(
      nama: nama == null ? null : normalisasiNama(nama), sudahSambutan: true));

  Future<void> ubahNama(String nama) => _ubah((p) => p.salin(nama: normalisasiNama(nama)));

  Future<void> ubahUkuranTeks(UkuranTeks u) => _ubah((p) => p.salin(ukuranTeks: u));

  Future<void> ubahAvatar(Avatar a) => _ubah((p) => p.salin(avatar: a));

  /// Layar baru berubah setelah penyimpanan berhasil.
  Future<void> _ubah(Profil Function(Profil lama) ubah) async {
    final baru = ubah(await future);
    await ref.read(profilRepositoryProvider).simpan(baru);
    state = AsyncData(baru);
  }
}

final profilProvider = AsyncNotifierProvider<ProfilNotifier, Profil>(ProfilNotifier.new);
