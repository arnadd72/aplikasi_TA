# Pengujian SIPADI 1.0.0

Dokumen ini mencatat pengujian sebelum rilis pada 2 Januari 2027. Versi dengan tangkapan layar disimpan di luar repositori.

## Ringkasan

- Tes otomatis: 431 lulus, 1 dilewati, 0 gagal. Pemeriksaan kode (flutter analyze) bersih.
- Tes perantara cuaca: 10 lulus dari 10.
- Uji server: 15 dari 16 berhasil, 1 belum diuji.
- Uji di HP: 55 dari 56 berhasil, 1 menunjukkan batas model, 0 belum diuji.
- Enam temuan sudah diperbaiki dan lulus tes otomatis. T-01 sampai T-03 juga dicek ulang di HP.

Fungsi untuk petani siap dipakai: pemeriksaan daun berjalan tanpa internet, data aman saat aplikasi diperbarui, dan kesalahan pemakaian ditangani dengan pesan yang jelas. Aplikasi belum siap disebarkan sampai izin Google dipublikasikan, panduan diperiksa penyuluh, dan APK ditandatangani dengan kunci rilis.

## Lingkungan

| Bagian | Keterangan |
|---|---|
| Perangkat | Xiaomi Redmi Note 10S (M2101K7BNY), Android 13, prosesor 64-bit |
| Aplikasi | SIPADI 1.0.0, build rilis arm64 dari commit b98afce (cabang menuju-rilis). Sebagian langkah dijalankan pada build 54f8457 dan 68d077f, yang hanya berbeda pada perbaikan T-01 sampai T-03. Uji foto admin dan seterusnya (H-53 sampai H-56, H-46) memakai build e7cb0c4 |
| Tanda tangan | Kunci uji. Kunci rilis belum dibuat |
| Alat bangun | Flutter 3.41.0, Dart 3.11 |
| Server | Firebase Firestore (Jakarta) dan perantara Cloudflare Workers, keduanya server sungguhan |
| Foto uji | Foto daun dari dataset penelitian, satu foto gelap, dan satu gambar kotak warna |
| Tanggal | 2 Januari 2027 |

## Tes otomatis

| Bagian | Lulus |
|---|---|
| Deteksi, kamera dan hasil pemeriksaan | 86 |
| Beranda, pembuka, sambutan dan tentang | 72 |
| Panduan, info penyakit dan pembaruan konten | 59 |
| Mode admin | 48 |
| Lahan | 36 |
| Navigasi, tema, format angka dan aksesibilitas | 35 |
| Profil dan suara | 32 |
| Riwayat dan ekspor PDF | 29 |
| Cuaca | 22 |
| Cadangan dan pemulihan | 12 |
| **Jumlah** | **431** |

Cara mengulang:

```
flutter test --no-pub -j 6
flutter analyze --no-pub
node --test server/cuaca/worker.test.mjs
```

Jalankan hanya satu proses `flutter test` pada satu waktu; dua proses sekaligus bisa macet di Windows.

## Uji server

| Kode | Skenario | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|
| S-01 | Permintaan cuaca untuk kota di Indonesia | Data cuaca dikirim | Status 200, data lengkap | Berhasil |
| S-02 | Permintaan cuaca untuk titik di luar Indonesia | Ditolak | Status 400 | Berhasil |
| S-03 | Permintaan dengan metode selain GET | Ditolak | Status 405 | Berhasil |
| S-04 | Alamat yang tidak dikenal | Ditolak | Status 404 | Berhasil |
| S-05 | Gambar panduan dengan nomor berkas palsu | Ditolak tanpa membocorkan kunci | Status 404 | Berhasil |
| S-06 | Permintaan beruntun dari satu alamat | Dibatasi sesudah batas tercapai | 28 permintaan dilayani, berikutnya status 429 | Berhasil |
| S-07 | Membaca empat panduan di Firestore tanpa akun | Diizinkan | Diizinkan. Panduan yang belum terbit dijawab 404; sesudah Daun sehat versi 1 terbit, isinya terbaca | Berhasil |
| S-08 | Membaca data lain atau menulis ke Firestore tanpa akun | Ditolak | Status 403 | Berhasil |
| S-09 | Mendaftar akun sendiri | Ditolak | Pendaftaran tertutup | Berhasil |
| S-10 | Mencari kunci rahasia di riwayat git | Tidak ada | Tidak ditemukan | Berhasil |
| S-11 | Masuk sebagai admin dengan sandi salah, lalu benar | Sandi salah ditolak | Ditolak, lalu berhasil masuk | Berhasil |
| S-12 | Sebagai admin: baca draf, arsip dan aktivitas | Diizinkan | Diizinkan | Berhasil |
| S-13 | Sebagai admin: ubah hak sendiri, angkat admin baru, atau lihat daftar admin | Ditolak | Status 403 | Berhasil |
| S-14 | Sebagai admin: terbit tanpa arsip, arsip tanpa terbit, aktivitas palsu, atau draf atas nama orang lain | Ditolak | Status 403 | Berhasil |
| S-15 | Sebagai admin: hapus panduan terbit, arsip atau aktivitas | Ditolak | Status 403 | Berhasil |
| S-16 | Membaca dan menulis dengan akun yang masuk tetapi bukan admin | Ditolak | Perlu akun kedua | Belum diuji |

## Uji di HP

### Periksa daun

| Kode | Skenario | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|
| H-01 | Pilih foto blas daun dari galeri, lalu periksa (daring) | Blas daun, skor mendekati acuan 98,3% | Blas daun, 98% | Berhasil |
| H-02 | Periksa foto bercak cokelat tanpa internet | Bercak cokelat, acuan 98,4% | Bercak cokelat, 99%; selisih kurang dari satu poin | Berhasil |
| H-03 | Periksa foto hawar daun tanpa internet | Hawar daun, acuan 99,9% | Hawar Daun, 100% | Berhasil |
| H-04 | Periksa foto daun sehat tanpa internet | Daun sehat, acuan 99,6% | Daun sehat, 100% | Berhasil |
| H-05 | Periksa foto yang skor tertingginya di bawah ambang 73,6% | Aplikasi tidak menebak | "Gambar belum dapat dikenali", tanpa tombol simpan | Berhasil |
| H-06 | Pilih foto gelap | Ada peringatan sebelum diperiksa | "Foto agak gelap. Coba ulangi di tempat yang lebih terang." | Berhasil |
| H-07 | Ambil foto lewat tombol kamera | Foto masuk ke pratinjau | Foto masuk; peringatan gelap muncul karena ruangan gelap | Berhasil |
| H-08 | Periksa gambar kotak warna (bukan daun) | Ditolak | Dikenali sebagai Blas daun 98% | Batas model |
| H-09 | Perbesar foto hasil | Foto tampil penuh | Sesuai | Berhasil |
| H-10 | Simpan hasil | Hasil masuk Riwayat | "Hasil tersimpan", tombol Lihat membuka hasilnya | Berhasil |
| H-11 | Keluar tanpa menyimpan | Ada pertanyaan dulu | "Buang hasil ini?" | Berhasil |
| H-12 | Tolak izin kamera | Ada penjelasan dan jalan lain | "Kamera belum diizinkan", pilihan galeri dan pengaturan | Berhasil |
| H-13 | Izinkan kamera lagi, lalu buka Periksa daun | Kamera berjalan | Kamera berjalan | Berhasil |

### Riwayat

| Kode | Skenario | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|
| H-14 | Buka daftar, saring menurut kondisi, cari "blas" | Daftar sesuai saringan dan kata | Sesuai | Berhasil |
| H-15 | Buka detail hasil | Foto, skor, penanganan dan sumber tampil | Sesuai | Berhasil |
| H-16 | Ekspor PDF dengan saringan aktif | Isi PDF sama dengan daftar | Jumlah, saringan, skor dan sumber benar | Berhasil |
| H-17 | Hapus hasil | Ada konfirmasi, lalu hilang dari daftar | Sesuai, sampai daftar kosong | Berhasil |

### Lahan

| Kode | Skenario | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|
| H-18 | Simpan lahan tanpa nama | Ditolak dengan pesan | "Nama lahan wajib diisi" | Berhasil |
| H-19 | Tambah lahan dengan foto, luas, varietas dan tanggal tanam | Lahan tersimpan, umur tanaman dihitung | 3.000 m², Hari ke-19 | Berhasil |
| H-20 | Pilih tanggal tanam sesudah hari ini | Tidak bisa dipilih | Tanggal dinonaktifkan | Berhasil |
| H-21 | Ubah varietas lahan | Perubahan tampil di detail dan daftar | Ciherang menjadi Inpari 32 | Berhasil |
| H-22 | Kaitkan hasil pemeriksaan ke lahan | Hasil tampil di detail lahan | Sesuai | Berhasil |
| H-23 | Buka hasil yang terkait lahan pada teks Normal dan Besar | Skor, varietas dan umur terbaca utuh | Berjajar bila muat, bersusun bila tidak | Berhasil |
| H-24 | Hapus lahan | Ada konfirmasi; riwayat tetap ada | Lahan hilang, hasil pemeriksaan tetap tersimpan | Berhasil |

### Cuaca

| Kode | Skenario | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|
| H-25 | Buka Cuaca dengan internet | Cuaca kini dan prakiraan tiga hari | Sesuai | Berhasil |
| H-26 | Buka lagi sesudah data berumur lebih dari 15 menit | Data diperbarui sendiri | Jam pengamatan berubah dari 03.45 menjadi 04.00 | Berhasil |
| H-27 | Buka Beranda dan Cuaca tanpa internet | Data terakhir tetap tampil | Tanda Offline dan cuaca tersimpan tampil | Berhasil |
| H-28 | Cari "Purwokerto", lalu pilih | Cuaca berganti wilayah | Purwokerto, Jawa Tengah | Berhasil |
| H-29 | Cari nama yang tidak ada | Ada pesan | "Wilayah tidak ditemukan. Coba nama kecamatan atau kota terdekat." | Berhasil |
| H-30 | Tolak izin lokasi | Ada pesan dan jalan lain | Petani tetap bisa mengetik nama kecamatan | Berhasil |
| H-31 | Pakai lokasi HP | Cuaca sesuai lokasi | Nama wilayah benar dan bertanda GPS | Berhasil |

### Info penyakit, suara dan profil

| Kode | Skenario | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|
| H-32 | Buka daftar dan detail info penyakit | Gejala, penanganan dan sumber tampil | Sesuai | Berhasil |
| H-33 | Ketuk Dengarkan, lalu Hentikan | Suara mulai dan berhenti | Sesuai | Berhasil |
| H-34 | Ketuk Coba suara di Profil | Contoh suara diputar | Suara diputar | Berhasil |
| H-35 | Ubah nama panggilan | Nama tampil di Profil dan sapaan Beranda | "Selamat pagi, Bu Siti" | Berhasil |
| H-36 | Ganti avatar | Avatar berganti di Profil dan Beranda | Sesuai | Berhasil |
| H-37 | Ubah ukuran teks ke Besar dan Terbesar | Semua teks ikut membesar dan tetap terbaca | Sesuai sesudah perbaikan T-03 | Berhasil |
| H-38 | Perbarui konten dengan internet | Waktu pemeriksaan berubah | Waktu berubah; belum ada versi baru untuk diunduh | Berhasil |
| H-39 | Perbarui konten tanpa internet | Ada pesan, panduan lama tetap ada | Sesuai | Berhasil |
| H-40 | Buka Tentang aplikasi | Versi, sumber foto dan lisensi tampil | Sesuai | Berhasil |

### Cadangan, pemulihan dan pembaruan aplikasi

| Kode | Skenario | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|
| H-41 | Buat cadangan | ZIP berisi data dan foto | ZIP sah; peringatan bahwa isi tidak terenkripsi tampil | Berhasil |
| H-42 | Hapus satu hasil, lalu pulihkan cadangan | Isi cadangan diperlihatkan, ada konfirmasi, data kembali | Hasil yang dihapus kembali | Berhasil |
| H-43 | Pulihkan dari ZIP yang rusak | Ditolak, data di HP tidak berubah | "Berkas ini bukan cadangan SIPADI." | Berhasil |
| H-44 | Pasang versi baru di atas versi lama | Data tetap ada | Semua data tetap ada | Berhasil |
| H-45 | Periksa catatan sistem sesudah seluruh pengujian | Tidak ada aplikasi berhenti mendadak | Tidak ada | Berhasil |
| H-46 | Buka aplikasi pertama kali pada pemasangan kosong | Sambutan dan permintaan izin tampil | Data aplikasi dihapus lalu dibuka: sambutan tampil, izin kamera diminta saat pertama dipakai, panduan terbaru terunduh | Berhasil |

### Mode admin

| Kode | Skenario | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|
| H-47 | Masuk dengan isian kosong, sandi salah, lalu sandi benar | Ada pesan, lalu dasbor terbuka | Sesuai | Berhasil |
| H-48 | Ubah deskripsi dan simpan draf | Draf tersimpan, petani belum melihatnya | Dasbor bertanda "Draf belum terbit" | Berhasil |
| H-49 | Terbitkan perubahan teks | Versi baru terbit dan tercatat | Versi 1 terbit; aktivitas mencatat waktu dan akun | Berhasil |
| H-50 | Buka Info penyakit sebagai petani sesudah terbit | Perubahan tampil | Deskripsi baru tampil | Berhasil |
| H-51 | Tinggalkan dasbor tanpa keluar | Ada peringatan | "Anda masih masuk sebagai admin", pilihan Tetap masuk dan Keluar | Berhasil |
| H-52 | Terbitkan foto, lalu batalkan izin Google Drive | Tidak ada yang terbit, ada pesan | Versi lama tetap aktif, tombol Coba lagi tersedia | Berhasil |
| H-53 | Terbitkan foto dengan izin Google Drive | Foto sampai ke HP petani | Versi 2 terbit; foto tampil di halaman petani sesudah data aplikasi dihapus, di HP yang sama | Berhasil |
| H-54 | Pulihkan versi lama dari Riwayat versi | Isi versi lama terbit lagi sebagai versi baru | Versi 1 terbit sebagai versi 3 | Berhasil |
| H-55 | Terbitkan perubahan teks dan lepas foto | Petani mendapat isi terbaru | Versi 4 terbit; foto hilang dari halaman petani | Berhasil |
| H-56 | Pilih Keluar, lalu buka mode admin lagi | Diminta masuk ulang | Sesuai | Berhasil |

## Temuan dan perbaikan

| Kode | Temuan | Tindakan | Commit |
|---|---|---|---|
| T-01 | Papan ketik muncul lagi sesudah memilih tanggal tanam atau foto lahan dan menutupi isian. | Diperbaiki | 68d077f |
| T-02 | Varietas dan umur tanaman tidak tampil di hasil pemeriksaan, padahal ada di rancangan. | Ditambahkan | 68d077f |
| T-03 | Nama varietas "Ciherang" terpotong menjadi dua baris pada teks Besar. | Diperbaiki; kotak bersusun bila tidak muat | b98afce |
| T-04 | Nama cuaca kabut asap dan debu tampil dalam bahasa Inggris. | Diperbaiki | a0e3813 |
| T-05 | Admin bisa meninggalkan dasbor tanpa sadar masih masuk. | Ditambahkan peringatan | 54f8457 |
| T-06 | Tulisan tombol "Kembali mengedit" turun dua baris dan rata kiri. | Diratakan ke tengah | e7cb0c4 |

## Batas yang diketahui

- Model hanya mengenal empat kelas. Gambar yang bukan daun bisa tetap diberi nama penyakit dengan skor tinggi (H-08), karena model tidak pernah dilatih dengan gambar bukan daun. Aplikasi mengingatkan bahwa hasil hanya dugaan dan hanya untuk daun padi.
- Skor dibulatkan ke persen terdekat, sehingga 99,6% tampil sebagai 100%.
- Pengujian memakai satu HP. HP 32-bit, HP dengan RAM 2 GB, dan versi Android lain belum dicoba.
- Ketepatan model tidak diukur di sini. Empat foto hanya menunjukkan bahwa kelas yang dikenali di HP sama dengan acuan di komputer, dengan selisih skor di bawah satu poin.
- Satu tes otomatis dilewati karena memerlukan folder foto uji yang sengaja tidak disimpan di repositori.

## Yang belum diuji

- Izin Google masih mode uji: hanya akun penguji yang bisa mengunggah foto. Publikasi izin perlu alamat beranda dan kebijakan privasi.
- Pemasangan APK dan pengunduhan foto admin di HP lain.
- Aturan Firestore untuk akun yang sudah masuk tetapi bukan admin (S-16).
- APK yang ditandatangani kunci rilis.
- Daun asli di sawah lewat kamera, dan pemeriksaan isi panduan oleh penyuluh.
