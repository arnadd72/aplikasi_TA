# Merilis SIPADI

Panduan ini untuk membuat berkas yang dipasang petani. Ada dua jalur: membagikan APK langsung, atau lewat Play Store.

## 1. Membuat kunci rilis (sekali saja)

Kunci ini membuktikan bahwa pembaruan berasal dari pembuat yang sama. **Bila kunci atau sandinya hilang, aplikasi yang dibagikan langsung tidak bisa diperbarui.** Petani harus menghapus aplikasi, dan data yang belum dicadangkan ikut hilang.

Jalankan di terminal, di luar folder proyek:

```
keytool -genkeypair -v -keystore C:\Users\hp_5c\kunci-sipadi.jks -alias sipadi -keyalg RSA -keysize 2048 -validity 10000
```

Perintah itu akan meminta sandi baru. Bila `keytool` tidak dikenal, pakai yang ada di folder `jbr\bin` milik Android Studio.

Lalu buat berkas `android/key.properties`. Berkas ini sudah diabaikan git dan tidak boleh diunggah.

```
storeFile=C:/Users/hp_5c/kunci-sipadi.jks
storePassword=SANDI
keyAlias=sipadi
keyPassword=SANDI
```

Simpan salinan `kunci-sipadi.jks` dan sandinya di dua tempat lain, misalnya flashdisk dan pengelola sandi.

## 2. Menyiapkan server (sekali saja)

Tanpa bagian ini aplikasi tetap berjalan, tetapi cuaca tampil "belum tersedia", panduan tidak bisa diperbarui dari jauh, dan mode admin tidak bisa dibuka.

**Cuaca dan gambar panduan.** Ikuti `server/cuaca/README.md`. Hasilnya satu alamat `https://….workers.dev`.

**Firebase.**

1. Buat proyek di Firebase Console dengan paket gratis (Spark). Tambahkan aplikasi Android dengan nama paket `id.ac.telkomuniversity.padi_scan`.
2. Di Authentication, aktifkan hanya Email/Password. Matikan pendaftaran mandiri bila pilihannya tersedia, karena akun admin dibuat oleh pengelola.
3. Periksa `firebase.json` berisi `"location": "asia-southeast2"` (Jakarta). Tanpa isian itu, Firebase CLI membuat database di Amerika, dan lokasi tidak bisa diubah sesudahnya.
4. Buat database sekaligus pasang aturan akses: `firebase deploy --only firestore:rules --project ID-PROYEK`. Aturan baru berlaku setelah beberapa menit, paling lama sekitar 10 menit. Selama itu semua permintaan ditolak (403). Lalu cegah penghapusan tidak sengaja: `firebase firestore:databases:update "(default)" --delete-protection ENABLED --project ID-PROYEK`.
5. Buat akun admin di Authentication. Salin UID-nya, lalu di Firestore buat dokumen `admins/UID` dengan isian `active` bertipe boolean bernilai `true`. Mencabut hak cukup dengan mengubahnya menjadi `false`.

**Google Drive untuk gambar.** Di proyek Google Cloud yang sama:

1. Aktifkan Google Drive API.
2. Atur layar izin OAuth dengan cakupan `drive.file`.
3. Buat OAuth client jenis Android dengan nama paket di atas dan SHA-1 kunci rilis. SHA-1 terlihat dengan `keytool -list -v -keystore C:\Users\hp_5c\kunci-sipadi.jks -alias sipadi`. Selama pengujian dengan kunci lain, SHA-1 kunci itu juga perlu didaftarkan. Bila terbit lewat Play Store, tambahkan satu client lagi dengan SHA-1 dari Play Console.
4. Buat kunci API yang dibatasi hanya untuk Google Drive API, lalu simpan di perantara sebagai `DRIVE_KEY`.

**Berkas konfigurasi.** Salin `konfigurasi.contoh.json` menjadi `konfigurasi.json`, lalu isi dari Firebase Console (Project settings). Berkas ini diabaikan git.

| Isian | Asalnya |
|---|---|
| `SIPADI_CUACA` | Alamat perantara |
| `SIPADI_FIREBASE_KUNCI` | API key |
| `SIPADI_FIREBASE_APLIKASI` | App ID |
| `SIPADI_FIREBASE_PENGIRIM` | Sender ID |
| `SIPADI_FIREBASE_PROYEK` | Project ID |

## 3. Membangun

Naikkan `version` di `pubspec.yaml` setiap kali merilis, misalnya `1.0.1+2`. Angka sesudah `+` harus selalu naik. Samakan juga `versiAplikasi` di `lib/features/tentang/layar_tentang.dart`; ada tes yang menjaganya.

APK untuk dibagikan langsung:

```
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64 --dart-define-from-file=konfigurasi.json
```

Bagikan `app-arm64-v8a-release.apk` (sekitar 36 MB). HP lama 32-bit memakai `app-armeabi-v7a-release.apk` (sekitar 28 MB).

Selalu pakai `--split-per-abi` untuk APK yang dibagikan. Opsi itu menaikkan nomor versi di dalam APK (misalnya 1 menjadi 2001), sehingga APK tanpa opsi itu dianggap versi lama dan ditolak HP.

Paket untuk Play Store:

```
flutter build appbundle --release --dart-define-from-file=konfigurasi.json
```

- **Jangan memakai `--no-pub`** pada build rilis. Daftar plugin lama ikut terpakai dan build gagal karena plugin `integration_test`.
- **Tanpa `konfigurasi.json`**, cuaca, pembaruan panduan dan mode admin tidak aktif.
- **Jangan menurunkan versi Kotlin** di `android/settings.gradle.kts` di bawah 2.3.0. Pustaka Firebase memerlukannya.
- **Tanpa `key.properties`**, hasilnya tidak bertanda tangan dan tidak bisa dipasang.

## 4. Memeriksa sebelum dibagikan

- `flutter analyze` bersih dan semua tes lulus.
- Pasang APK rilis di HP, lalu coba: periksa daun dari kamera dan galeri, simpan hasil, buka Riwayat, buat cadangan, pulihkan, dengarkan panduan, buka Cuaca.
- Pasang versi baru di atas versi lama dan pastikan data tetap ada.
- Dari HP admin, terbitkan satu perubahan teks dan satu foto. Di HP lain tanpa akun, pilih "Perbarui konten" dan pastikan keduanya tampil.
- Keempat panduan sudah dibaca penyuluh.

## 5. Play Store

Perlu akun Google Play Console milik pengembang, yang berbayar dan perlu verifikasi identitas. Syarat akun dan pengujian dapat berubah, jadi baca yang tampil di Play Console saat mendaftar.

Yang perlu disiapkan: paket `.aab`, ikon 512 × 512, gambar fitur 1024 × 500, tangkapan layar, deskripsi, formulir Keamanan Data, dan alamat web kebijakan privasi. Naskahnya ada di `docs/KEBIJAKAN_PRIVASI.md`.

## Pindah dari APK uji

APK uji yang pernah dibagikan memakai kunci lain. Android menolak APK rilis dipasang di atasnya. Cadangkan data dari Profil, hapus APK uji, pasang APK rilis, lalu pulihkan datanya.
