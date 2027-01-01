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

## 2. Membangun

Naikkan `version` di `pubspec.yaml` setiap kali merilis, misalnya `1.0.1+2`. Angka sesudah `+` harus selalu naik. Samakan juga `versiAplikasi` di `lib/features/tentang/layar_tentang.dart`; ada tes yang menjaganya.

APK untuk dibagikan langsung:

```
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64 --dart-define=SIPADI_CUACA=https://ALAMAT-PERANTARA.workers.dev
```

Bagikan `app-arm64-v8a-release.apk` (sekitar 36 MB). HP lama 32-bit memakai `app-armeabi-v7a-release.apk` (sekitar 28 MB).

Selalu pakai `--split-per-abi` untuk APK yang dibagikan. Opsi itu menaikkan nomor versi di dalam APK (misalnya 1 menjadi 2001), sehingga APK tanpa opsi itu dianggap versi lama dan ditolak HP.

Paket untuk Play Store:

```
flutter build appbundle --release --dart-define=SIPADI_CUACA=https://ALAMAT-PERANTARA.workers.dev
```

- **Jangan memakai `--no-pub`** pada build rilis. Daftar plugin lama ikut terpakai dan build gagal karena plugin `integration_test`.
- **Tanpa `SIPADI_CUACA`**, cuaca selalu tampil "belum tersedia". Alamatnya dibuat dengan langkah di `server/cuaca/README.md`.
- **Tanpa `key.properties`**, hasilnya tidak bertanda tangan dan tidak bisa dipasang.

## 3. Memeriksa sebelum dibagikan

- `flutter analyze` bersih dan semua tes lulus.
- Pasang APK rilis di HP, lalu coba: periksa daun dari kamera dan galeri, simpan hasil, buka Riwayat, buat cadangan, pulihkan, dengarkan panduan, buka Cuaca.
- Pasang versi baru di atas versi lama dan pastikan data tetap ada.
- Keempat panduan sudah dibaca penyuluh.

## 4. Play Store

Perlu akun Google Play Console milik pengembang, yang berbayar dan perlu verifikasi identitas. Syarat akun dan pengujian dapat berubah, jadi baca yang tampil di Play Console saat mendaftar.

Yang perlu disiapkan: paket `.aab`, ikon 512 × 512, gambar fitur 1024 × 500, tangkapan layar, deskripsi, formulir Keamanan Data, dan alamat web kebijakan privasi. Naskahnya ada di `docs/KEBIJAKAN_PRIVASI.md`.

## Pindah dari APK uji

APK uji yang pernah dibagikan memakai kunci lain. Android menolak APK rilis dipasang di atasnya. Cadangkan data dari Profil, hapus APK uji, pasang APK rilis, lalu pulihkan datanya.
