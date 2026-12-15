# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack

Flutter (Dart) untuk Android, sesuai proposal TA. Usulan PRD: Riverpod, GoRouter, sqflite, tflite_flutter, Firebase Authentication, Cloud Firestore, Google Drive (`drive.file`), WeatherAPI melalui perantara Cloudflare Workers, flutter_tts.

## Users

- **Petani** (pengguna utama). Kelompok umurnya campuran: ada petani muda yang lancar memakai HP dan petani senior yang terbiasa dengan WhatsApp saja. Mereka memakai HP Android kelas bawah (RAM 2–4 GB) di pinggir sawah, sering dengan satu tangan, di bawah sinar matahari terang, dan kadang tanpa sinyal. Tugasnya: memotret satu daun padi, memahami dugaan kondisinya, membaca atau mendengarkan langkah penanganan, lalu memantau tindak lanjut. Petani tidak membuat akun.
- **Admin** (pengguna kedua). Perwakilan kelompok tani yang memperbarui panduan empat kondisi daun beserta gambar dan sumbernya. Admin masuk lewat jalur tersembunyi, yaitu lima ketukan pada nomor versi.

## Product Purpose

SIPADI (Sistem Identifikasi Penyakit Padi) menjalankan MobileNetV2 TFLite di perangkat untuk menduga satu dari empat kondisi daun padi: Bercak cokelat, Blas daun, Hawar Daun, atau Daun sehat. Aplikasi lalu menampilkan panduan penanganan bersumber dan membantu petani memantau tindak lanjutnya tanpa internet. Judul TA: *Sistem Deteksi Penyakit Padi Menggunakan MobileNetV2 dengan Rekomendasi Penanganan Berbasis Mobile*.

Ukuran keberhasilan diambil dari proposal:
- Kesesuaian fungsi 10 dari 10 skenario black-box.
- Akurasi minimal 90% sebelum dan sesudah integrasi.
- Rata-rata waktu inferensi di bawah 1 detik.
- Skor SUS minimal 68 dari 20–30 petani.

## Positioning

SIPADI memeriksa daun sepenuhnya offline di HP petani. Panduannya dikelola kelompok tani sendiri dari aplikasi yang sama, sehingga perbaruan panduan tidak membutuhkan APK baru. Setiap anjuran terhubung ke sumbernya. Foto petani tidak pernah dikirim ke server.

## Operating Context

- Pemeriksaan dilakukan di sawah. Sinyal bisa putus kapan saja.
- Data petani disimpan di SQLite: profil, lahan, pemeriksaan, rangkaian pemantauan, catatan, dan pengingat.
- Panduan disinkronkan otomatis dari Firestore setiap kali koneksi pulih.
- Cadangan berupa ZIP manual tanpa akun.
- Pengujian dan evaluasi: black-box BB01–BB10, unit UT01–UT03, integrasi IT01–IT02, pengukuran K01–K02, dan SUS dengan 20–30 petani.

## Capabilities and Constraints

- **Model tetap**, tanpa OOD, model kedua, atau pelatihan ulang. Empat kelas: indeks 0 Bercak cokelat, 1 Blas daun, 2 Hawar Daun, 3 Daun sehat. Kandidat ambang skor maksimum 0,73588014.
- **Foto di luar padi bisa lolos.** Contoh: foto bunga mendapat skor 99,82% sebagai Blas daun. Aplikasi tidak boleh mengklaim memverifikasi spesies tanaman. Hasil disajikan sebagai prediksi pada foto.
- **Alur pemeriksaan:** pratinjau dengan konfirmasi "Ya, periksa daun padi ini". Hasil disimpan hanya setelah petani memilih "Simpan hasil". Skor di bawah ambang tidak menghasilkan rekomendasi, riwayat, maupun statistik.
- **Fitur petani:** lahan, pemantauan (daftar centang, catatan, pengingat lokal, timeline, periksa ulang), riwayat dan PDF, statistik, ensiklopedia empat kondisi, TTS, ukuran teks, cuaca WeatherAPI, cadangan dan pemulihan ZIP, serta sinkronisasi panduan otomatis.
- **Fitur admin:** login Firebase, dasbor empat kondisi, editor dengan paling banyak 3 gambar per kondisi, draf, publikasi, riwayat versi, pemulihan versi, dan log aktivitas.
- **Istilah tetap:** "Hawar Daun" (bukan "hawar daun bakteri"), "Skor model", "Pemantauan", "Periksa ulang", "Rangkaian".
- **Belum diputuskan:** tema gelap, ukuran maksimum gambar admin, dan kebijakan penyimpanan versi.

## Brand Commitments

- Nama: **SIPADI**.
- Referensi visual yang mengikat: `docs/referensi/desain-referensi-1.png`, milik pengguna. Isinya header langit dan sawah, kartu putih, ikon 3D, aksen hijau padi, dan tombol kamera hitam di tengah navigasi. Pengguna meminta tampilan "persis" seperti referensi ini, tetapi disesuaikan dengan fitur PRD.
- Semua teks untuk pengguna memakai bahasa Indonesia.
- Desain harus berbeda total dari aplikasi lama di `D:\TUGAS AKHIR\aplikasi TA` (putih hangat, hijau tua, Source Sans).

## Evidence on Hand

- PRD lengkap: `docs/PRD_SIPADI_Draf_0.11.md`.
- Hasil uji model di CPU: 902 dari 928 benar (97,20%).
- Ikon 3D Fluent Emoji (MIT) di `docs/mockup/aset/fluent/`.
- **Belum ada:** foto lahan atau daun asli milik petani, konten panduan resmi, testimoni, dan hasil SUS. Jangan dikarang; mockup memakai data contoh yang diberi tanda.

## Product Principles

1. **Kerja dulu, internet belakangan.** Memeriksa, membaca panduan, dan memantau selalu bisa dilakukan offline. Layanan daring tidak boleh menahan alur utama.
2. **Jujur soal batas model.** Hasil adalah dugaan dari foto, bukan diagnosis. Skor rendah meminta foto ulang tanpa rekomendasi palsu.
3. **Satu tindakan jelas per layar.** Petani senior harus tahu langkah berikutnya tanpa membaca panjang.
4. **Setiap anjuran punya sumber.** Sumber tetap terbaca saat offline.
5. **Data petani milik petani.** Foto tidak dikirim ke server. Cadangan bersifat manual dan disertai peringatan privasi.

## Accessibility & Inclusion

- Target sentuh minimal 48×48 dp.
- Kontras teks minimal 4,5:1.
- Teks mengikuti pengaturan ukuran huruf sistem hingga 200%, dan ada pengaturan ukuran teks di dalam aplikasi.
- Hasil, panduan, dan ensiklopedia bisa didengarkan lewat TTS bahasa Indonesia.
- Warna tidak pernah menjadi satu-satunya penanda.
- Label TalkBack tersedia di semua kontrol.
- Animasi berkurang saat pengaturan "hapus animasi" di Android aktif.
