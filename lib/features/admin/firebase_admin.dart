import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/firebase/firebase_sipadi.dart';
import '../deteksi/kelas_daun.dart';
import '../panduan/panduan.dart';
import '../panduan/sumber_firestore.dart';
import 'layanan_admin.dart';

/// Firebase Authentication dan Firestore. Aturan aksesnya di `firestore.rules`.
class FirebaseAdmin implements LayananAdmin {
  const FirebaseAdmin();

  Future<T> _jalankan<T>(Future<T> Function(FirebaseFirestore db, FirebaseAuth akun) kerja) async {
    final db = await bukaFirestore();
    try {
      return await kerja(db, FirebaseAuth.instance).timeout(batasFirestore);
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'invalid-email' ||
        'user-disabled' =>
          const SandiSalah(),
        'too-many-requests' => const TerlaluSering(),
        'permission-denied' ||
        'unauthenticated' ||
        'user-token-expired' ||
        'invalid-user-token' =>
          const HakDicabut(),
        _ => e,
      };
    }
  }

  User _pengguna(FirebaseAuth akun) => akun.currentUser ?? (throw const HakDicabut());

  static String _nama(User u) => switch (u.displayName?.trim()) {
        final n? when n.isNotEmpty => n,
        _ => u.email ?? u.uid,
      };

  @override
  Future<SesiAdmin?> sesi() => _jalankan((_, akun) async {
        // Kejadian pertama datang setelah sesi tersimpan selesai dibaca.
        final u = await akun.authStateChanges().first;
        return u == null ? null : SesiAdmin(email: u.email ?? '', nama: u.displayName);
      });

  @override
  Future<void> masuk(String email, String sandi) => _jalankan((_, akun) async {
        await akun.signInWithEmailAndPassword(email: email, password: sandi);
      });

  @override
  Future<bool> periksaHak() async {
    try {
      return await _jalankan((db, akun) async =>
          (await db.doc('admins/${_pengguna(akun).uid}').get(dariServer)).data()?['active'] ==
          true);
    } on HakDicabut {
      return false;
    } on SandiSalah {
      return false; // Akunnya dinonaktifkan atau dihapus.
    }
  }

  @override
  Future<void> lupaSandi(String email) =>
      _jalankan((_, akun) => akun.sendPasswordResetEmail(email: email));

  @override
  Future<void> ubahNama(String nama) =>
      _jalankan((_, akun) => _pengguna(akun).updateDisplayName(nama));

  @override
  Future<void> keluar() async {
    await FirebaseAuth.instance.signOut();
    try {
      // Izin Drive ikut dilepas supaya peminjam HP tidak memakai akun Google yang sama.
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Drive belum pernah dipakai di sesi ini.
    }
  }

  @override
  Future<Map<KelasDaun, DrafTersimpan>> draf() => _jalankan((db, _) async => {
        for (final d in (await db.collection('drafts').get(dariServer)).docs)
          KelasDaun.dariId(d.id): DrafTersimpan(
            isi: d['payload'] as Map<String, dynamic>,
            versiDasar: d['versiDasar'] as int,
            waktu: (d['updatedAt'] as Timestamp).toDate(),
          ),
      });

  @override
  Future<void> simpanDraf(KelasDaun kelas, Map<String, dynamic> isi, int versiDasar) =>
      _jalankan((db, akun) => db.doc('drafts/${kelas.id}').set({
            'kelas': kelas.id,
            'payload': isi,
            'versiDasar': versiDasar,
            'updatedBy': _pengguna(akun).uid,
            'updatedAt': FieldValue.serverTimestamp(),
          }));

  @override
  Future<PanduanTerbit> terbitkan(
      {required String id,
      required KelasDaun kelas,
      required Map<String, dynamic> isi,
      required int versiDasar,
      int? dipulihkanDari}) =>
      _jalankan((db, akun) async {
        final u = _pengguna(akun);
        final aktif = db.doc('published/${kelas.id}');
        final versi = await db.runTransaction((t) async {
          final kini = (await t.get(aktif)).data()?['versi'] as int? ?? 0;
          if (kini != versiDasar) throw VersiBerubah(kini);
          final konten = {
            'kelas': kelas.id,
            'versi': kini + 1,
            'publicationId': id,
            'publishedAt': FieldValue.serverTimestamp(),
            'payload': isi,
          };
          final jejak = {'uid': u.uid, 'oleh': _nama(u), 'restoredFrom': ?dipulihkanDari};
          t
            ..set(aktif, konten)
            ..set(db.doc('versions/$id'), {...konten, ...jejak})
            ..set(db.doc('activity/$id'), {
              ...jejak,
              'kelas': kelas.id,
              'versi': kini + 1,
              'publicationId': id,
              'waktu': FieldValue.serverTimestamp(),
            });
          if (dipulihkanDari == null) t.delete(db.doc('drafts/${kelas.id}'));
          return kini + 1;
        });
        return PanduanTerbit(kelas: kelas, versi: versi, terbit: DateTime.now(), isi: isi);
      });

  VersiArsip _versi(String id, Map<String, dynamic> d) => VersiArsip(
        id: id,
        panduan: bacaTerbit(d),
        oleh: d['oleh'] as String,
        dipulihkanDari: d['restoredFrom'] as int?,
      );

  @override
  Future<VersiArsip?> arsip(String id) => _jalankan((db, _) async =>
      switch ((await db.doc('versions/$id').get(dariServer)).data()) {
        final d? => _versi(id, d),
        null => null,
      });

  // shortcut: seluruh arsip dibaca sekaligus. Beri halaman bila terbitannya ratusan.
  @override
  Future<List<VersiArsip>> semuaVersi() => _jalankan((db, _) async => [
        for (final d in (await db
                .collection('versions')
                .orderBy('publishedAt', descending: true)
                .get(dariServer))
            .docs)
          _versi(d.id, d.data()),
      ]);

  @override
  Future<List<Aktivitas>> aktivitas(int batas) => _jalankan((db, _) async => [
        for (final d in (await db
                .collection('activity')
                .orderBy('waktu', descending: true)
                .limit(batas)
                .get(dariServer))
            .docs)
          Aktivitas(
            waktu: (d['waktu'] as Timestamp).toDate(),
            oleh: d['oleh'] as String,
            kelas: KelasDaun.dariId(d['kelas'] as String),
            versi: d['versi'] as int,
            dipulihkanDari: d.data()['restoredFrom'] as int?,
          ),
      ]);
}
