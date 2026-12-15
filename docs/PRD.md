# PRD Padi Scan

Draf 1, 14 Desember 2026.

## 0. Cara membaca dokumen ini

| Bagian | Asal isi | Status |
|---|---|---|
| Teknologi (bagian 3) | Proposal TA versi 7 Desember 2026 | Ditetapkan |
| Replikasi model (bagian 4) | Proposal TA, dilengkapi rancangan replikasi di `sempro1_1/docs` | Ditetapkan |
| Produk (bagian 1, 2, 5, 6, 7) | Usulan draf, belum disetujui | Boleh diubah atau dibuang |

Jika bagian produk nanti berbeda dari batasan masalah di proposal, perbedaan itu perlu dikonfirmasi ke dosen pembimbing.

## 1. Masalah dan tujuan (usulan)

Gejala penyakit daun padi mirip satu sama lain, sehingga petani dapat salah mengenali penyakit dan salah menanganinya. Sawah belum tentu memiliki sinyal internet, dan pendampingan penyuluh terbatas.

Padi Scan membantu petani memeriksa satu foto daun di lahan, tanpa internet, lalu memberi langkah penanganan awal beserta sumbernya. Aplikasi ini alat bantu identifikasi awal, bukan pengganti pemeriksaan penyuluh.

## 2. Pengguna (usulan)

| Pengguna | Kebutuhan | Akses |
|---|---|---|
| Petani | Tahu penyakit apa dan apa yang harus dilakukan | Tanpa login |
| Administrator (perwakilan kelompok tani) | Memperbarui informasi penyakit dan rekomendasi | Login |

## 3. Teknologi

| Lapisan | Pilihan | Peran |
|---|---|---|
| Aplikasi | Flutter dan Dart, hanya Android | Antarmuka dan logika aplikasi |
| Inferensi | TensorFlow Lite lewat `tflite_flutter` | Menjalankan model di perangkat |
| Penyimpanan lokal | SQLite lewat `sqflite` | Riwayat, salinan konten, metadata sinkronisasi |
| Autentikasi | Firebase Authentication | Login administrator |
| Data pusat | Cloud Firestore dengan Security Rules | Konten penyakit, rekomendasi, riwayat perubahan |
| Pelatihan model | Google Colab dan TensorFlow | Replikasi, evaluasi, konversi |
| Pengembangan | VS Code, Android Studio, Git dan GitHub | Penulisan kode dan versi |
| Pengujian | `flutter test`, black-box, SUS (Google Forms, Excel) | Lihat bagian 7 |

Perangkat uji: ponsel Android 13, RAM 8 GB.

Paket tambahan untuk kamera, galeri, berkas, dan inisialisasi Firebase belum disebut proposal. Pemilihannya dicatat saat proyek disiapkan.

### Alur data

1. Konten penyakit dan rekomendasi disimpan di Firestore.
2. Saat ada internet, aplikasi menyalin konten terbaru ke SQLite.
3. Identifikasi dan pembacaan rekomendasi hanya memakai model dan SQLite di ponsel.
4. Administrator hanya dapat mengubah konten saat ada internet. Hak tulis ditegakkan oleh Security Rules di server, bukan hanya oleh tampilan aplikasi.
5. Foto daun tidak dikirim ke server.

## 4. Rencana replikasi model

### 4.1 Lingkup

Model MobileNetV2 dari Mustofa dkk. (2026) dilatih ulang tanpa mengubah arsitektur, konfigurasi pelatihan, atau dataset. Replikasi hanya mencakup pelatihan ulang, konversi ke TensorFlow Lite, dan pemeriksaan akurasi.

### 4.2 Data

| Aspek | Nilai |
|---|---|
| Dataset | Kaggle `thntrngtnh/data-rice-leaf-fn` (Data Rice Leaf FN) |
| Jumlah | 6.180 citra JPEG 224 x 224, empat kelas seimbang (1.545 per kelas) |
| Urutan label | `brown_spot`, `leaf_blast`, `leaf_blight`, `normal` |
| Pembagian | Stratified 70:15:15, `random_state = 42` |
| Latih, validasi, uji | 4.324, 928, 928 citra |

Urutan label di aplikasi harus sama persis dengan urutan di atas.

### 4.3 Pelatihan

- Masukan 224 x 224 x 3, dinormalisasi dengan membagi 255 (rentang 0 sampai 1). Batch 32.
- Augmentasi adaptif hanya pada data latih: rotasi 40, geser 0,25, zoom 0,25, shear 0,20, flip horizontal dan vertikal, `channel_shift_range` 25,5, kecerahan 0,7 sampai 1,3.
- Basis MobileNetV2 berbobot ImageNet, lalu GlobalAveragePooling, BatchNormalization, Dropout 0,5, Dense 256 ReLU, BatchNormalization, Dropout 0,3, Dense 4 softmax.
- Adam dengan learning rate 1e-4, loss categorical cross-entropy, `SEED = 42`.
- Fase 1: seluruh basis dibekukan, 5 epoch.
- Fase 2: 20 lapisan terakhir dibuka, maksimal 30 epoch, early stopping pada akurasi validasi dengan patience 3.

### 4.4 Konversi dan evaluasi

1. Evaluasi model Keras pada 928 citra uji: confusion matrix, akurasi, precision, recall, F1.
2. Konversi ke TensorFlow Lite dengan `tf.lite.Optimize.DEFAULT` dan operator bawaan saja. Simpan juga versi FP32 sebagai pembanding.
3. Evaluasi ulang berkas `.tflite` pada 928 citra uji yang sama.
4. Tetapkan ambang "tidak dikenali" dari sebaran keyakinan pada data validasi, bukan dari data uji.
5. Simpan `labels.txt`, `experiment_config.json`, dan arsip citra uji (`test_928.zip`).

Berkas kerja: `sempro1_1/colab/Replikasi_MobileNetV2_Mustofa2026.ipynb` dan panduannya. Dokumen ini tidak memeriksa apakah notebook itu sudah dijalankan.

### 4.5 Kriteria lulus model

| Ukuran | Target |
|---|---|
| Akurasi pada 928 citra uji sebelum integrasi | minimal 90% |
| Akurasi pada 928 citra uji setelah integrasi | minimal 90% |
| Rata-rata waktu inferensi, 30 citra uji di perangkat uji | kurang dari 1 detik per citra |

Waktu inferensi dihitung sejak citra yang sudah dipraproses masuk ke model sampai probabilitas keluar.

Jika akurasi belum tercapai, periksa dataset, prapemrosesan, dan konfigurasi terhadap penelitian acuan, lalu ulangi tanpa mengubah arsitektur, hyperparameter, atau dataset.

## 5. Fitur (usulan)

| ID | Fitur | Selesai jika |
|---|---|---|
| F-01 | Pilih akses petani atau administrator | Petani masuk tanpa login |
| F-02 | Ambil foto daun dari kamera atau galeri | Foto dapat dipratinjau dan diganti sebelum diperiksa |
| F-03 | Periksa daun secara offline | Hasil dan keyakinan tampil dalam mode pesawat |
| F-04 | Tolak hasil yang tidak meyakinkan | Di bawah ambang, tampil "tidak dikenali" dan ajakan foto ulang |
| F-05 | Rekomendasi penanganan | Tiap rekomendasi punya judul sumber, penulis atau lembaga, tahun, dan tautan |
| F-06 | Riwayat pemeriksaan | Tersimpan di ponsel dan dapat dihapus |
| F-07 | Informasi empat kondisi daun | Terbaca tanpa internet |
| F-08 | Login administrator | Akun tanpa hak admin ditolak |
| F-09 | Ubah deskripsi, penyebab, gejala, rekomendasi | Perubahan tersimpan di Firestore; kelas tidak dapat ditambah atau dihapus |
| F-10 | Riwayat perubahan konten | Tercatat waktu, admin, dan isi yang berubah |
| F-11 | Sinkronisasi konten | Perangkat petani memakai konten terbaru setelah terhubung |

Konten awal tidak memuat pengendalian kimia. Administrator dapat menambahkannya dengan sumber resmi.

## 6. Di luar lingkup (usulan)

Modifikasi model atau dataset, penyakit di batang, malai, atau akar, deteksi hama, iOS atau web, dan akun untuk petani.

## 7. Kualitas dan pengujian

| Jenis | Cakupan | Lulus jika |
|---|---|---|
| Unit | Pemetaan kelas ke rekomendasi, riwayat, sinkronisasi | Semua lulus |
| Integrasi | Citra, prapemrosesan, inferensi, hasil, rekomendasi | Semua lulus |
| Black-box | Fungsi petani dan administrator, offline, hak akses | Seluruh skenario berhasil |
| Model | Bagian 4.5 | Target tercapai |
| SUS | 20 sampai 30 petani | Skor minimal 68 |

Metode pengembangan: V-Model.

## 8. Urutan kerja (usulan)

1. Jalankan replikasi model dan pastikan akurasi lulus.
2. Kuesioner petani dan wawancara 3 perwakilan kelompok tani, lalu kunci bagian 5.
3. Rancang layar dan struktur data.
4. Bangun alur petani offline (F-01 sampai F-07).
5. Bangun administrator dan sinkronisasi (F-08 sampai F-11).
6. Pengujian teknis, lalu SUS.

Kebutuhan pada bagian 5 bersifat sementara sampai langkah 2 selesai.

## 9. Risiko

| Risiko | Penanganan |
|---|---|
| Dataset memuat hasil augmentasi dari foto yang sama, sehingga akurasi uji dapat lebih tinggi daripada di lapangan | Sebutkan sebagai keterbatasan; uji juga dengan foto lapangan sebagai catatan |
| Versi runtime `tflite_flutter` lebih lama daripada TensorFlow pelatih, sehingga model gagal dimuat | Pakai `tflite_flutter` 0.12.1 atau lebih baru dan uji muat model di ponsel sejak awal |
| Prapemrosesan di aplikasi berbeda dengan saat pelatihan | Uji akurasi 928 citra lewat alur aplikasi |
| Model dipaksa memilih satu dari empat kelas untuk foto bukan daun padi | Ambang keyakinan; catat bahwa ambang tidak menjamin foto asing tertolak |

## 10. Belum diputuskan

1. Apakah daftar fitur di bagian 5 sudah sesuai, atau ada yang ditambah dan dibuang?
2. Proyek dan akun Firebase mana yang dipakai, dan bagaimana akun administrator dibuat?
3. Versi Android minimum.
4. Jumlah parameter model: proposal menulis sekitar 3,4 juta (angka MobileNetV2 umum), sedangkan arsitektur replikasi dengan lapisan klasifikasi di atas berjumlah sekitar 2,59 juta. Cocokkan kalimat di proposal sebelum sidang.
