import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

// Diisi saat membangun aplikasi lewat `--dart-define-from-file=konfigurasi.json`
// (docs/RILIS.md). Nilainya penanda proyek, bukan rahasia; akses dijaga aturan Firestore.
const _kunci = String.fromEnvironment('SIPADI_FIREBASE_KUNCI');
const _aplikasi = String.fromEnvironment('SIPADI_FIREBASE_APLIKASI');
const _pengirim = String.fromEnvironment('SIPADI_FIREBASE_PENGIRIM');
const _proyek = String.fromEnvironment('SIPADI_FIREBASE_PROYEK');

const bool firebaseTerpasang = _kunci != '' && _aplikasi != '' && _proyek != '';

Future<FirebaseFirestore>? _siap;

/// Firestore siap pakai. Firebase baru dinyalakan saat pertama kali diperlukan.
Future<FirebaseFirestore> bukaFirestore() => _siap ??= _nyalakan().catchError((Object e) {
      _siap = null;
      throw e;
    });

Future<FirebaseFirestore> _nyalakan() async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
          apiKey: _kunci, appId: _aplikasi, messagingSenderId: _pengirim, projectId: _proyek),
    );
  }
  // Panduan offline sudah ada di SQLite; draf admin tidak boleh tertinggal di HP.
  return FirebaseFirestore.instance..settings = const Settings(persistenceEnabled: false);
}

/// Batas tunggu satu permintaan. Tanpa internet, Firestore bisa menunggu selamanya.
const batasFirestore = Duration(seconds: 20);

const dariServer = GetOptions(source: Source.server);
