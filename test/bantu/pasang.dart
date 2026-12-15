import 'package:padi_scan/features/profil/profil.dart';

/// Repositori profil di memori untuk tes widget.
class ProfilMemori implements ProfilRepository {
  ProfilMemori([this.profil = const Profil()]);

  Profil profil;

  @override
  Future<Profil> baca() async => profil;

  @override
  Future<void> simpan(Profil p) async => profil = p;
}
