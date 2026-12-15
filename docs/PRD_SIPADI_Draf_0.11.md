# SIPADI | Sistem Identifikasi Penyakit Padi

**Draf PRD fungsional dan teknis 0.12 · 14 Desember 2026 · Flutter untuk Android**

Judul penelitian *Sistem Deteksi Penyakit Padi Menggunakan MobileNetV2 dengan Rekomendasi Penanganan Berbasis Mobile*.

**Keputusan versi 0.12**

Bagian 12 membagi pengembangan menjadi lima tahap mengikuti jadwal penelitian. Target pertama ialah satu pemeriksaan offline yang dapat dibuka kembali dari riwayat. Cakupan model, fitur dan pengujian tetap mengikuti versi 0.11. Desain UI/UX dibahas terpisah.

**Pengujian**

Bagian 5.3 merangkum penanganan kesalahan. Bagian 6 menetapkan 10 skenario black-box inti, 3 uji unit, 2 uji integrasi, 2 pengukuran teknis dan 1 evaluasi SUS. Daftar U01–U35 dari versi 0.10 dipertahankan di lampiran sebagai variasi untuk pengembang. Hasil aplikasi Android dan SUS masih menunggu pelaksanaan.

**Sesi admin dan privasi**

Sesi admin bertahan sampai admin memilih **Keluar**, selama sesi masih valid dan hak akses tetap aktif. SIPADI tidak menerapkan batas waktu karena tidak aktif. Cadangan manual memakai ZIP tanpa kata sandi dan tanpa enkripsi. Petani menerima peringatan privasi sebelum ekspor. Bagian 2, 5.2 dan 8 menjelaskan aturan ini. Lihat variasi U32–U35 di lampiran.

**Pencadangan dan pemulihan**

Petani mencadangkan data secara manual ke satu berkas ZIP dan memilih sendiri berkas yang akan dipulihkan. SIPADI memeriksa cadangan, menampilkan ringkasan dan meminta konfirmasi sebelum mengganti seluruh data petani pada HP tujuan. Lihat bagian 5.2 dan variasi U11 serta U28–U31 di lampiran.

**Sinkronisasi panduan**

SIPADI memeriksa pembaruan panduan saat aplikasi dibuka atau kembali aktif dengan internet, serta setiap kali koneksi pulih saat aplikasi aktif. Tidak ada masa tunggu harian. Petani tetap bisa memeriksa daun selama sinkronisasi. Bagian 5.1 dan variasi U24–U27 di lampiran merinci perilaku ini.

**Konten panduan**

Setiap panduan memuat maksimal tiga gambar referensi. Pengendalian kimia bersifat opsional, terpisah dari langkah umum dan wajib memiliki sumber resmi jika diisi. Hasil untuk `leaf_blight` memakai nama **Hawar Daun** sesuai proposal. Lihat bagian 3.2 dan variasi U20–U23 di lampiran.

**Pemantauan**

Pemantauan mencakup foto awal dan foto pemeriksaan ulang, catatan, daftar centang penanganan, pengingat lokal dan timeline perkembangan. Bagian 4.1 menjelaskan alurnya. Variasi U18 dan U19 di lampiran melengkapi pengujian.

**Keputusan model yang tetap berlaku**

SIPADI menggunakan MobileNetV2 TFLite asli dengan empat kelas, tanpa OOD, model tambahan, atau pelatihan ulang. Petani meninjau foto sebelum pemeriksaan. Aplikasi memeriksa mutu foto dan memakai skor tertinggi untuk menentukan kapan perlu meminta foto ulang. Angka 73,59% masih menjadi kandidat ambang untuk pengujian Android.

## 1. Tujuan dan keputusan utama

Petani dapat memeriksa foto daun padi, membaca atau mendengarkan panduan, lalu mencatat tindak lanjut meski koneksi di sawah terputus. Admin memperbarui panduan dan gambar dari aplikasi yang sama. Petani tidak perlu memasang APK baru setiap kali panduan berubah.

| Keputusan | Batas penerapan |
|---|---|
| Satu aplikasi, dua peran | Aplikasi langsung membuka mode petani. Tidak ada pemilihan peran saat instalasi. |
| Petani tanpa akun | Satu profil lokal, nama panggilan opsional dan banyak lahan. Pendaftaran lahan tidak menghalangi deteksi. |
| Admin mengunggah dari SIPADI | Admin memilih foto, menulis panduan, meninjau dan menerbitkan konten. Tidak ada langkah membuka Drive atau menyalin tautan. |
| Cloud Firestore | Menyimpan teks, referensi, urutan tindakan, versi konten, status publikasi, catatan aktivitas dan ID gambar di Drive. |
| Google Drive | Menyimpan berkas gambar edukasi yang admin kelola. Foto pribadi petani tetap di perangkat. |
| Target biaya layanan Rp0 | Gunakan paket gratis tanpa kartu kredit atau aktivasi penagihan. Jika kuota habis, tunda akses daring dan pertahankan fungsi lokal. |
| Desain UI/UX | Ditunda. Draf ini menetapkan perilaku aplikasi. Pilihan visual dan tata letak belum ditetapkan. |

## 2. Alur utama admin

**Kebutuhan admin**  
Saya ingin mengganti gambar dan memperbarui langkah penanganan dalam satu proses agar petani menerima gambar yang sesuai dengan panduannya.

### Akses dan wewenang

1. Admin mengetuk nomor versi lima kali di menu Tentang Aplikasi. Jika sesi masih valid, aplikasi memeriksa hak admin sebelum membuka dasbor. Jika belum ada sesi atau sesi tidak valid, aplikasi menampilkan formulir masuk.
2. Saat perlu masuk, admin memakai email dan kata sandi melalui Firebase Authentication. Pengelola proyek membuat akun dan menetapkan akses admin di Firebase Console. Tidak ada pendaftaran admin di SIPADI.
3. Saat pertama mengunggah gambar, admin memilih akun Google yang akan menyimpan gambar dan memberikan izin melalui dialog Google. SIPADI dapat meminta izin kembali jika akses dicabut. Petani tidak menjalani proses ini.
4. Admin dapat mengatur ulang kata sandi melalui email dan mengedit profil. Saat admin memilih **Keluar**, aplikasi mengakhiri sesi, menutup halaman admin dan kembali ke mode petani. Data lokal petani tetap tersimpan. Tombol kembali tidak boleh membuka ulang dasbor.

**Sesi dan hak akses**

- Menutup aplikasi atau membiarkan HP tidak aktif tidak memicu logout. Saat dibuka kembali, SIPADI tetap menampilkan mode petani. Admin dapat kembali melalui lima ketukan tanpa mengetik ulang kata sandi selama sesi valid dan hak aktif.
- Periksa status admin di server sebelum membuka dasbor dan saat kembali ke halaman admin dari latar belakang. Jika hak dicabut, tutup akses pengelolaan. Jika server belum terjangkau, tunda akses admin dan tawarkan coba lagi. Fitur offline petani tetap berjalan.
- Firestore memeriksa hak setiap kali akun mengakses data khusus admin. Lima ketukan hanya membuka jalur masuk. Jangan simpan kata sandi atau salinan token di SQLite, log aplikasi atau ZIP.
- Ingatkan admin untuk memilih **Keluar** sebelum meminjamkan HP karena orang yang memegang HP terbuka dapat menggunakan sesi yang masih aktif.

### Penyuntingan dan publikasi

1. Admin memilih salah satu dari empat kondisi daun. Admin dapat melihat status, draf, riwayat perubahan, dan versi aktif.
2. Admin mengubah deskripsi, gejala atau ciri daun sehat, kemungkinan penyebab, langkah, pencegahan, pengendalian lanjutan dan sumber sesuai bagian 3.2. Admin dapat menambah, menyunting, mengurutkan dan menghapus langkah.
3. Admin memilih gambar dari galeri, mengatur urutan, mengganti atau menghapus gambar. Hitung gambar lama yang dipertahankan dan gambar baru dalam satu versi. Jika sudah ada tiga, tawarkan penggantian sebelum mengunggah gambar lain. Tampilkan pratinjau bersama teks. Gunakan kembali ID gambar yang tidak berubah.
4. **Simpan Draf** mempertahankan perubahan untuk admin. Petani tetap melihat versi terbit sebelumnya. Gambar draf baru tetap privat.
5. **Publikasikan** memeriksa isi dan sumber sesuai bagian 3.2 sebelum mengunggah dan memverifikasi gambar. Aplikasi memberi tahu admin jika unggah gagal, izin berbagi ditolak atau penerbitan gagal. Admin dapat mencoba lagi tanpa mengetik ulang isi draf.
6. Setelah publikasi berhasil, dasbor menampilkan versi dan waktu terbit. Riwayat mencatat tindakan, identitas admin dan versi terkait. Dasbor tidak menghitung aktivitas pribadi petani.
7. **Pulihkan versi** membuka pratinjau konten lama. Setelah admin mengonfirmasi, aplikasi menerbitkannya sebagai versi baru agar riwayat tetap utuh.

### Usulan teknis agar teks dan gambar tetap sesuai

Gunakan satu akun Drive khusus SIPADI dan izin terbatas `drive.file`. Login Firebase menentukan hak admin di SIPADI. Otorisasi Google memberi akses pada berkas Drive yang dikelola aplikasi. Jangan menyimpan token akses di dokumen publik.

| Tahap | Perilaku yang diusulkan |
|---|---|
| Siapkan gambar | Kompres gambar dan unggah sebagai berkas baru. Jangan menimpa gambar yang masih dipakai versi sebelumnya. |
| Verifikasi akses | Untuk gambar edukasi yang akan diterbitkan, beri akses baca melalui tautan dan verifikasi unduhan tanpa sesi admin. Simpan ID berkas dan kunci sumber daya jika diperlukan. Hindari URL pratinjau sementara. |
| Aktifkan konten | Setelah gambar siap, tulis versi terbit, penunjuk versi aktif dan log di Firestore dalam satu operasi atomik. Pisahkan dokumen draf dan log dari dokumen yang dapat dibaca petani. |
| Tangani kegagalan | Jika status publikasi belum jelas, cek ID publikasi sebelum mencoba ulang. Jika gagal, pertahankan versi lama dan cabut akses publik berkas baru yang tidak terpakai. |
| Sinkronkan perangkat | Unduh versi baru ke area sementara. Periksa gambar lalu aktifkan konten lokal yang lengkap. Jika jaringan terputus, petani tetap melihat versi sebelumnya. |

**Batas privasi**  
Siapa pun yang memiliki tautan gambar terbit dapat membacanya. Hanya gunakan gambar edukasi yang boleh dibagikan. Jangan membuka seluruh folder Drive untuk publik. Jika pengaturan akun melarang akses publik, tunda penerbitan gambar dan beri tahu admin. Simpan foto hasil deteksi, koordinat pribadi dan catatan petani di luar folder ini.

## 3. Batas model dan konten

| Kelas tetap | Informasi yang ditampilkan |
|---|---|
| Blas daun | Deskripsi, gejala, penyebab, penanganan, pencegahan, gambar dan sumber |
| Hawar Daun | Deskripsi, gejala, kemungkinan penyebab, anjuran konfirmasi lapangan, penanganan, pencegahan, gambar dan sumber |
| Bercak cokelat | Deskripsi, gejala, penyebab, penanganan, pencegahan, gambar dan sumber |
| Daun sehat | Deskripsi, ciri daun sehat, pemeliharaan, pencegahan, gambar dan sumber |

Admin tidak dapat mengubah kelas, indeks keluaran, model atau hasil deteksi. Urutan tabel tidak menentukan indeks keluaran TFLite. Cocokkan berkas model dengan label, ukuran input, tipe data dan prapemrosesan saat pelatihan.

Tampilkan hasil sebagai prediksi pada foto. Skor keyakinan tidak mengukur keparahan penyakit atau kesembuhan. Jika hasil meragukan, tawarkan foto ulang. Tentukan ambang dari data validasi sesuai bagian 11. Jangan menjanjikan bahwa model empat kelas dapat menolak semua foto di luar cakupan.

### 3.1. Penanganan input dengan satu model

**Keputusan tetap**  
SIPADI memakai satu berkas MobileNetV2 TFLite dengan empat kelas. Tidak ada model kedua, pelatihan ulang atau perubahan kelas dalam rancangan ini. Pemeriksaan teknis foto berjalan di perangkat. Status foto ulang hanya mengatur alur penggunaan.

**Batas kemampuan**  
Keempat skor membandingkan kemungkinan kelas yang dikenal model. Foto bunga dapat memberi skor tinggi pada blas daun. Pemeriksaan kualitas dapat menemukan foto kosong atau sulit dibaca, tetapi tidak dapat memastikan spesies tanaman. Konfirmasi pengguna membantu mencegah salah pilih foto. Pengguna yang mengonfirmasi objek lain masih dapat menerima prediksi keliru.

**Alur pemeriksaan**  
Gunakan pratinjau yang sudah ada. Hindari dialog tambahan untuk setiap foto. Sajikan foto dalam ukuran yang cukup agar petani dapat melihat objek dan bagian daun yang diperiksa.

| Kondisi | Respons aplikasi | Pengaruh pada data |
|---|---|---|
| Gagal membuka berkas atau seluruh piksel sama | “Foto tidak terbaca atau kosong. Ambil foto lain.” | Hentikan sebelum inferensi. Pertahankan foto asli di galeri. |
| Foto tampak gelap, terlalu terang atau buram | Sarankan perbaikan sesuai masalah. Beri pilihan ulang atau lanjut setelah ditinjau. | Peringatan saja sampai batas mutu teruji pada perangkat. |
| Foto dapat diproses | “Pastikan satu daun padi terlihat jelas dan memenuhi bingkai.” Tampilkan pilihan **Ganti foto** dan **Ya, periksa daun padi ini**. | Jika diganti atau dibatalkan, jangan jalankan model dan jangan simpan hasil. |
| Skor maksimum di bawah ambang | “Gambar belum dapat dikenali. Coba foto ulang satu daun padi dengan lebih jelas.” | Jangan tampilkan rekomendasi spesifik, simpan ke riwayat atau tambah hitungan statistik. |
| Skor maksimum sama dengan atau melebihi ambang | Tampilkan prediksi, skor, contoh gambar, ciri kondisi dan panduan yang sesuai. Beri pilihan **Foto ulang** dan **Simpan hasil**. | Simpan ke riwayat dan statistik hanya setelah petani memilih simpan. Mulai pemantauan tetap opsional. |
| Foto ulang dari pemantauan gagal atau dibatalkan | Kembali ke pemantauan yang sedang berjalan. | Jangan ubah foto awal, catatan, centang atau jadwal lama. |

Pilihan simpan manual di atas adalah usulan untuk mengurangi pencatatan foto yang keliru. Uji kemudahannya bersama petani. Gunakan skor asli sebelum pembulatan. Tampilkan keterangan singkat bahwa pemeriksaan hanya ditujukan untuk daun padi. Jangan menyatakan “objek bukan daun padi” hanya karena skornya rendah.

**Usulan teknis minimal**  
Cek keberhasilan dekode dan rentang piksel tiap kanal. Untuk peringatan pencahayaan, ukur proporsi piksel yang mendekati hitam atau putih. Untuk ketajaman, uji variasi Laplacian pada ukuran gambar yang konsisten. Kalibrasikan peringatan dengan foto lapangan yang mencakup daun menguning dan bercak cokelat. Hindari penolakan otomatis hanya berdasarkan dominasi hijau. Jangan gunakan data uji 928 foto untuk menetapkan ambang.

**Batas implementasi**

Gunakan empat skor dari keluaran asli model. Jangan sertakan model eksperimen, vektor acuan atau perhitungan jarak fitur di APK. Status “Gambar belum dapat dikenali” hanya menentukan respons aplikasi. Pengujian foto nonpadi tetap dilakukan sesuai Subbab 2.2.8 dan 3.4.5 proposal.

### 3.2. Konten dan aturan publikasi

Satu versi panduan menjadi sumber informasi untuk hasil pemeriksaan baru dan ensiklopedia. Saat petani memulai pemantauan, aplikasi menyalin langkah umum dari versi yang dipilih ke daftar centang. Perubahan berikutnya tidak mengubah centang atau panduan pada hasil lama.

| Bagian | Aturan |
|---|---|
| Nama dan waktu | Aplikasi menetapkan nama dari pemetaan kelas dan mencatat waktu terbit. Petani dapat melihat kapan panduan terakhir diperbarui. |
| Gambar referensi | Maksimal tiga gambar per kondisi per versi, termasuk daun sehat. Batas ini tidak berlaku untuk foto pemeriksaan petani. |
| Penanganan dan pencegahan | Pisahkan tindakan yang dapat dicentang dari informasi pencegahan dan penjelasan kapan perlu meminta bantuan penyuluh. |
| Hawar Daun | Gunakan nama Hawar Daun pada hasil, panduan, riwayat, suara dan PDF. Jelaskan bahwa penyebabnya perlu dikonfirmasi di lapangan. Prediksi foto tidak memastikan penyebab bakteri. |
| Daun sehat | Tampilkan ciri, pemeliharaan dan pencegahan. Sembunyikan bagian penyebab penyakit dan pengendalian kimia. |
| Sumber | Hubungkan setiap rekomendasi dengan sumbernya. Cantumkan judul, penulis atau lembaga, tahun jika tersedia dan tautan. Satu sumber dapat mendukung beberapa langkah. Tampilkan identitas sumber saat offline. |

**Pengendalian kimia**

- Panduan awal tidak memuat bahan aktif, merek dagang atau dosis. Admin dapat menambahkan informasi pengendalian kimia di bagian tersendiri pada panduan penyakit.
- Jika bagian ini kosong, sembunyikan dari tampilan petani. Jika diisi, setiap anjuran wajib merujuk sumber resmi yang relevan, misalnya publikasi Dinas Pertanian. Admin memeriksa kesesuaian isi dengan sumber sebelum menerbitkan.
- Aplikasi memeriksa kelengkapan rujukan. Jika rujukan wajib belum ada, pertahankan draf, tandai bagian yang perlu dilengkapi dan biarkan versi terbit tetap aktif. Terapkan aturan yang sama saat memulihkan versi.
- Tampilkan informasi ini bersama sumbernya secara terpisah. Jangan masukkan otomatis ke daftar centang. Pengujian menilai fungsi pengelolaan dan penyajian sumber. Validitas agronomis konten tambahan berada di luar cakupan pengujian aplikasi.

Dasar keputusan mengacu pada proposal, Subbab 1.5 butir 8 dan 10, Subbab 2.2.2 serta Tabel 2.2.

## 4. Kebutuhan petani

| ID | Kebutuhan | Kriteria penerimaan |
|---|---|---|
| P01 | Mulai tanpa akun | Petani dapat melewati nama panggilan, izin lokasi dan pendaftaran lahan. Pada instalasi pertama tanpa internet, model dan panduan awal sudah tersedia. |
| P02 | Kelola lahan sederhana | Hanya nama lahan yang wajib. Foto, lokasi, luas, varietas, tanggal tanam dan catatan bersifat opsional. Jika ada tanggal tanam, hitung umur tanaman dalam hari. Menghapus lahan tetap mempertahankan riwayat. |
| P03 | Periksa daun | Petani dapat membuka panduan foto, memakai kamera atau galeri, melihat pratinjau, mengambil ulang dan menjalankan MobileNetV2 TFLite di perangkat. Jika kamera ditolak, galeri tetap tersedia. |
| P04 | Pahami hasil | Tampilkan foto, waktu, kelas, skor serta informasi sesuai kondisi. Petani dapat melihat ensiklopedia tanpa melakukan deteksi. |
| P05 | Pantau penanganan | Dari hasil tersimpan, petani dapat memulai pemantauan, mencentang langkah penanganan, menulis catatan, mengatur pengingat lokal dan memeriksa ulang daun. |
| P06 | Lihat timeline perkembangan | Tampilkan foto awal, hasil pemeriksaan ulang dan catatan menurut waktu dalam satu rangkaian. Petani dapat membuka setiap foto. Centang tetap terhubung ke langkah panduan semula meski admin memperbarui konten. |
| P07 | Telusuri riwayat | Petani dapat mencari, menyaring menurut tanggal, kondisi dan lahan, melihat detail, mengaitkan lahan, menghapus riwayat serta mengekspor PDF. |
| P08 | Lihat statistik | Tampilkan jumlah pemeriksaan dan distribusi prediksi per tanggal atau lahan. Angka mewakili pemeriksaan yang disimpan. Jangan menafsirkannya sebagai luas sawah terserang. |
| P09 | Akses teks dan suara | Petani dapat mengubah ukuran teks, mendengarkan hasil, panduan dan ensiklopedia dalam bahasa Indonesia, serta menghentikan suara. Jika suara lokal belum tersedia, teks tetap dapat dibaca. |
| P10 | Lihat cuaca | Gunakan WeatherAPI dengan GPS opsional atau wilayah pilihan. Tampilkan sumber, lokasi, waktu pengamatan dan prakiraan tiga hari. Jika lokasi ditolak, deteksi tetap berjalan. |
| P11 | Cadangkan dan pulihkan | Petani dapat mengekspor dan mengimpor ZIP secara manual tanpa akun. Aplikasi hanya mengganti data petani setelah validasi dan konfirmasi. Jika petani membatalkan atau proses gagal, data lama tetap tersedia. |
| P12 | Terima pembaruan otomatis | Saat koneksi pulih melalui Wi-Fi atau data seluler, aplikasi aktif memeriksa versi keempat panduan tanpa perlu ketukan. Pengguna tetap dapat membaca panduan lokal dan melakukan identifikasi. |

### 4.1. Pemantauan sederhana

1. Petani memilih **Mulai pemantauan** pada hasil yang sudah disimpan. Foto awal dan hasilnya menjadi entri pertama. Aplikasi menyalin langkah penanganan dari versi panduan yang digunakan.
2. Petani dapat mencentang langkah yang sudah dilakukan, menulis catatan singkat dan memilih waktu pengingat pemeriksaan ulang. Semua pilihan ini opsional.
3. Petani memilih **Periksa ulang** dari rangkaian yang sama. Setelah hasil memenuhi ambang dan petani memilih **Simpan hasil**, aplikasi menambahkan foto, tanggal, waktu dan prediksi ke timeline. Foto awal tetap tersedia.
4. Petani dapat melihat foto awal dan foto berikutnya dengan membuka masing-masing entri. Catatan muncul sesuai waktu pencatatan. Petani tidak perlu mengisi laporan perkembangan terpisah.

**Batas fitur**

Timeline hanya memuat pemeriksaan yang disimpan dan catatan petani. Perubahan centang dan pengingat tidak menghasilkan entri. Tidak ada layar perbandingan khusus, riwayat setiap tindakan, persentase progres atau kewajiban mengubah status pemantauan. Aplikasi tidak menyimpulkan kesembuhan atau efektivitas penanganan dari perubahan prediksi atau skor.

## 5. Data dan konektivitas

| Lokasi | Data dan perilaku |
|---|---|
| Aset APK | Model TFLite, label terverifikasi, informasi awal empat kelas dan gambar awal yang boleh dibagikan. |
| SQLite | Profil, lahan, pemeriksaan, pemantauan, langkah, catatan, pengingat, versi konten lokal dan lokasi berkas. |
| Penyimpanan perangkat | Foto petani, salinan gambar edukasi dan berkas yang sedang diproses. Petani memilih tujuan ekspor PDF atau cadangan. |
| Firestore Spark | Konten terbit dapat dibaca tanpa akun. Hanya admin berwenang yang dapat mengelola draf, versi, referensi dan log. |
| Google Drive | Berkas gambar edukasi. Pertahankan gambar yang masih dirujuk versi yang dapat dipulihkan. |
| WeatherAPI Free | Periksa pembaruan saat halaman aktif dan data berusia setidaknya 15 menit. Batasi penyimpanan kondisi terkini hingga 60 menit dan prakiraan hingga 24 jam. Tampilkan waktu data. Hapus data kedaluwarsa. |

**Usulan pengamanan cuaca**  
Gunakan perantara gratis seperti Cloudflare Workers Free untuk menyimpan kunci WeatherAPI di sisi server dan membatasi permintaan. Kirim hanya informasi lokasi yang diperlukan untuk cuaca. Tampilkan atribusi WeatherAPI.com. Gangguan layanan cuaca tidak boleh menahan proses deteksi atau pembukaan aplikasi.

### 5.1. Sinkronisasi otomatis panduan

Aplikasi langsung membuka data lokal. Pada instalasi pertama, aplikasi mengisi SQLite dengan empat panduan bawaan sebelum memeriksa pembaruan. Petani tidak perlu login. Sinkronisasi ini hanya mengunduh konten terbit milik admin. Foto pemeriksaan, catatan dan riwayat petani tetap di perangkat.

| Keadaan | Perilaku aplikasi |
|---|---|
| Aplikasi dibuka atau kembali aktif saat daring | Periksa versi terbit di server Firestore tanpa menunggu interaksi petani. |
| Koneksi pulih saat aplikasi aktif | Mulai pemeriksaan otomatis melalui Wi-Fi atau data seluler, meski pemeriksaan sebelumnya baru saja selesai. |
| Wi-Fi tersambung tetapi server belum terjangkau | Tetap gunakan data lokal. Coba lagi dengan jeda bertahap selama aplikasi aktif. Jangan catat keberhasilan berdasarkan status jaringan atau salinan cache. |
| Koneksi pulih saat aplikasi ditutup atau di latar belakang | Periksa otomatis saat aplikasi aktif kembali. Rancangan ini tidak menjanjikan pembaruan seketika ketika aplikasi tertutup. |
| Aplikasi tetap terbuka dan koneksi stabil | Tidak ada polling berkala. Petani dapat memilih **Perbarui Konten** untuk memeriksa publikasi baru tanpa menutup aplikasi. |
| Beberapa pemicu muncul bersamaan | Jalankan satu proses. Gabungkan permintaan ganda. Jika proses gagal saat koneksi pulih, coba kembali setelah proses tersebut selesai. |

**Penerapan pembaruan**

1. Bandingkan versi tiap kelas dengan versi aktif di SQLite. Jika sama dan salinan lokal lengkap, lewati unduhan gambar. Ambil hanya gambar yang berubah, hilang atau rusak.
2. Periksa kelengkapan teks, sumber dan gambar sebelum mengaktifkan versi baru per kelas. Jika unduhan gagal, pertahankan versi lengkap terakhir. Saat koneksi pulih, periksa kembali versi server sebelum mencoba ulang.
3. Tampilkan waktu pemeriksaan terakhir yang berhasil dan status pembaruan di pengaturan. Jika sebagian panduan belum lengkap, tandai pembaruan tertunda. Tindakan manual mengikuti aturan yang sama.
4. Pertahankan versi panduan pada riwayat dan daftar centang yang sudah dibuat. Jadwal pembaruan cuaca tetap mengikuti aturan WeatherAPI di atas.

### 5.2. Pencadangan dan pemulihan manual

SIPADI menjalankan pencadangan hanya saat petani memilih **Cadangkan Data**. Fitur ini dapat digunakan tanpa internet untuk berkas lokal. Sinkronisasi panduan melalui Wi-Fi atau data seluler tidak memicu pencadangan atau pengiriman data pribadi ke admin.

| Data | Perlakuan |
|---|---|
| Profil, pengaturan petani dan lahan | Sertakan dalam ZIP. Izin perangkat tetap mengikuti pengaturan HP tujuan. |
| Riwayat, foto dan pemantauan | Sertakan hasil pemeriksaan beserta foto, hubungan antarpemeriksaan, catatan, daftar centang dan jadwal pengingat. |
| Panduan yang terkait riwayat | Sertakan versi dan berkas yang diperlukan agar riwayat lama dapat dibaca tanpa internet. Pertahankan versi panduan aktif pada HP tujuan. |
| Timeline dan statistik | Susun kembali dari pemeriksaan dan catatan yang dipulihkan agar hasil tidak terhitung ganda. |
| Data yang dikecualikan | Jangan sertakan berkas model, cache cuaca, draf admin, kredensial atau token akses. |

**Ekspor ZIP tanpa kata sandi**

1. Di Pengaturan, petani memilih **Cadangkan Data**. Sebelum membuat berkas, tampilkan pesan “ZIP ini tidak dienkripsi. Siapa pun yang memiliki berkas ini dapat membaca foto, catatan dan lokasi lahan yang tersimpan. Simpan di tempat pribadi.” Berikan pilihan **Batal** dan **Lanjutkan**. Jika petani melanjutkan, minta lokasi penyimpanan. Contoh nama berkas ialah `SIPADI_Backup_2026-12-14.zip`.
2. Aplikasi membuat satu ZIP berisi data dan foto. Setelah penulisan berhasil, tampilkan waktu pencadangan, ukuran berkas dan jumlah pemeriksaan. Jika ekspor batal atau gagal, jangan ubah waktu pencadangan terakhir yang berhasil.
3. Sarankan menyimpan salinan di tempat pribadi di luar HP agar data dapat dipulihkan jika HP hilang.

**Impor pada HP yang sama atau HP baru**

1. Petani memilih **Pulihkan Data** lalu membuka ZIP SIPADI tanpa memasukkan kata sandi. Anjurkan petani memilih cadangan miliknya sendiri. Periksa format, versi, kelengkapan data, integritas foto, hubungan antarcatatan dan ruang penyimpanan di area sementara.
2. Tampilkan tanggal cadangan serta jumlah lahan, pemeriksaan dan foto. Tampilkan juga jumlah pemeriksaan yang ada di HP tujuan. Jika datanya berbeda, petani dapat membatalkan untuk mengekspor data saat ini terlebih dahulu.
3. Minta konfirmasi dengan pesan “Semua data petani di HP ini akan diganti dengan isi cadangan. Data yang tidak ada di cadangan akan hilang dari aplikasi.” Sediakan pilihan **Batal** dan **Ganti dan Pulihkan**.
4. Setelah konfirmasi, ganti data petani beserta foto yang dikelola aplikasi sebagai satu kesatuan. Jangan gabungkan riwayat lama dan baru. Pertahankan data sebelumnya sampai pemulihan berhasil. Jika proses gagal atau terputus, kembalikan kondisi semula. Foto asli di galeri dan berkas ZIP tetap utuh.
5. Setelah berhasil, batalkan pengingat dari data yang diganti dan jadwalkan kembali pengingat mendatang dari cadangan jika izin tersedia. Tampilkan ringkasan hasil pemulihan.

### 5.3. Penanganan kesalahan

Tulis pesan singkat dalam bahasa Indonesia dan beri satu tindakan yang jelas. Gunakan pesan pada bagian yang bermasalah untuk kesalahan input, pemberitahuan singkat untuk gangguan ringan dan dialog jika pengguna perlu mengambil keputusan terkait data. Simpan detail teknis seperlunya di log lokal selama pengembangan tanpa kata sandi, token, foto atau koordinat. Tidak perlu layanan pelaporan tambahan.

| Situasi | Respons SIPADI |
|---|---|
| Kamera ditolak atau foto bermasalah | Tawarkan galeri atau pengaturan jika izin ditolak. Minta foto lain jika berkas rusak. Beri saran untuk foto gelap atau buram sesuai bagian 3.1. |
| Inferensi gagal atau skor rendah | Bedakan kegagalan menjalankan model dari skor di bawah ambang. Tawarkan coba lagi atau foto ulang sesuai penyebabnya. Jangan membuat hasil, rekomendasi atau statistik palsu. |
| Jaringan hilang atau kuota habis | Gunakan indikator offline tanpa dialog berulang jika jaringan terputus. Pertahankan panduan lengkap terakhir. Terapkan percobaan ulang sesuai bagian 5.1 saat jaringan tersedia dan hentikan permintaan jika kuota habis. |
| Cuaca, lokasi, suara atau notifikasi tidak tersedia | Tawarkan wilayah manual, tampilkan data cuaca yang masih berlaku atau pesan singkat. Sediakan teks saat suara tidak tersedia dan izinkan pemeriksaan ulang manual. |
| Penyimpanan penuh, PDF atau ZIP gagal | Pertahankan pratinjau jika hasil belum tersimpan. Minta pengguna mengosongkan ruang bila perlu. Izinkan percobaan ulang tanpa menggandakan data. Jika impor gagal, pertahankan data lama. |
| Akses atau publikasi admin gagal | Tolak akses yang tidak sah. Tandai kolom atau sumber yang kurang, pertahankan draf dan versi terbit terakhir, lalu tawarkan coba lagi jika unggahan gagal. |
| Riwayat masih kosong | Jelaskan bahwa belum ada pemeriksaan tersimpan dan tawarkan pemeriksaan pertama. |

## 6. Rencana pengujian V-Model

### Pemetaan V-Model

Rencana ini mengikuti Gambar 2.6, Gambar 3.1, Subbab 1.6, Tabel 3.3 dan Subbab 3.4.5 proposal. Jumlah skenario merupakan keputusan rancangan SIPADI. Sepuluh skenario black-box menjadi dasar perhitungan kesesuaian fungsi. Pengujian lain memiliki ukuran masing-masing.

| Hasil pengembangan | Pasangan pengujian | ID |
|---|---|---|
| Kode fungsi | Uji unit dengan `flutter test` | UT01–UT03 |
| Desain alur citra | Uji integrasi subsistem identifikasi | IT01 |
| Arsitektur penyimpanan dan sinkronisasi | Uji integrasi sistem | IT02 |
| Kebutuhan sistem | Uji sistem melalui black-box dan pengukuran teknis | BB01–BB10, K01–K02 |
| Kebutuhan pengguna | Evaluasi kemudahan penggunaan dengan SUS setelah uji teknis | SUS01 |

### Uji unit dan integrasi

| ID | Langkah uji | Hasil yang diharapkan |
|---|---|---|
| UT01 | Berikan empat indeks keluaran dan skor tiruan di bawah, tepat pada, serta di atas ambang yang ditetapkan dari data validasi. | Indeks 0–3 berurutan menuju Bercak Cokelat, Blas Daun, Hawar Daun dan Daun Sehat. Hanya skor di bawah ambang yang menahan rekomendasi. |
| UT02 | Simpan satu hasil ke penyimpanan uji, baca kembali lalu simulasikan kegagalan penyimpanan berikutnya. | Foto, kelas, skor dan versi panduan sesuai data awal. Transaksi gagal tidak menambah baris atau menghapus hasil pertama. |
| UT03 | Bandingkan versi lokal dengan versi server yang sama, lebih lama dan lebih baru. | Hanya versi lebih baru yang lengkap dapat menggantikan versi aktif. Versi baru yang belum lengkap tetap tertunda. |
| IT01 | Jalankan satu foto acuan per kelas melalui prapemrosesan Flutter, TFLite dan pemetaan panduan. Gunakan foto dengan hasil acuan yang memenuhi ambang. | Input RGB 224 × 224 sesuai spesifikasi. Indeks prediksi cocok dengan hasil TFLite acuan untuk foto yang sama. Nama, skor dan panduan sesuai pemetaan. |
| IT02 | Siapkan riwayat lokal. Terbitkan revisi uji di Firestore dan gambar di Drive. Putuskan koneksi saat unduhan, lalu sambungkan lagi. | SQLite mempertahankan versi lama saat unduhan terputus. Setelah lengkap, teks dan gambar berganti bersama tepat satu kali. Riwayat dan centang lama utuh. |

### Sepuluh skenario black-box

Gunakan data uji dan akun khusus pengujian. Siapkan satu foto padi dengan skor rendah yang sudah diketahui dan satu foto nonpadi yang ditentukan sebelum pengujian. Catat versi aplikasi, ambang, perangkat dan kondisi jaringan sebelum mulai.

| ID | Tindakan pengguna | Hasil yang diharapkan |
|---|---|---|
| BB01 | Pada instalasi baru, aktifkan mode pesawat. Tanpa login, ambil foto daun padi dengan kamera, konfirmasi dan periksa. | Petani dapat membuka aplikasi, menjalankan identifikasi dan membaca panduan awal beserta sumbernya tanpa internet untuk hasil yang memenuhi ambang. |
| BB02 | Pilih foto acuan daun sehat dari galeri dan konfirmasi pemeriksaan. | Aplikasi menampilkan pratinjau, hasil Daun Sehat beserta skor dan panduan pemeliharaan. |
| BB03 | Periksa foto berskor rendah, lalu ulangi dengan foto nonpadi. Catat kedua hasil. | Jika skor di bawah ambang, aplikasi meminta foto ulang tanpa rekomendasi, riwayat atau tambahan statistik. Jika foto nonpadi lolos, catat sebagai salah terima dan laporkan terpisah. |
| BB04 | Simpan hasil pemeriksaan pada lahan, tutup aplikasi lalu buka riwayat tanpa internet. | Foto, waktu, lahan, prediksi dan panduan yang tersimpan dapat dibuka. Statistik bertambah satu kali. |
| BB05 | Mulai pemantauan dari hasil tersimpan, centang langkah, tulis catatan dan simpan pemeriksaan ulang. | Centang bertahan. Timeline menampilkan foto awal, catatan dan foto ulang secara berurutan dalam satu rangkaian. |
| BB06 | Ketuk versi lima kali, masuk sebagai admin aktif, lalu keluar dan tekan tombol kembali. | Dasbor terbuka untuk admin. Setelah keluar, aplikasi kembali ke mode petani dan dasbor memerlukan login ulang. |
| BB07 | Coba masuk dengan akun tanpa hak admin. Ulangi dengan akun yang haknya sudah dicabut. | Kedua akun ditolak saat membuka pengelolaan. Draf tidak terbuka dan konten terbit tidak berubah. |
| BB08 | Sebagai admin aktif, perbarui deskripsi, gambar dan satu langkah rekomendasi beserta sumbernya. Simpan draf, terbitkan lalu buka riwayat perubahan. | Draf belum mengubah panduan publik. Publikasi menghasilkan versi baru dan log berisi identitas admin, tindakan, versi dan waktu. |
| BB09 | Pada HP petani yang offline, sambungkan Wi-Fi setelah publikasi. Ulangi dengan revisi lain melalui data seluler. Buka kembali panduan tanpa internet. | Kedua koneksi memicu pembaruan otomatis tanpa ketukan. Panduan baru tetap terbaca offline. Riwayat lama tetap tersedia. |
| BB10 | Ekspor ZIP berisi dua hasil uji. Tambah hasil ketiga. Impor ZIP, batalkan sekali lalu ulangi dan konfirmasi. | Peringatan privasi tampil. Pembatalan mempertahankan tiga hasil. Konfirmasi mengembalikan dua hasil beserta fotonya tanpa duplikasi. |

**Cara menilai BB03.** Nilai fungsi berdasarkan kesesuaian respons terhadap ambang. Tuliskan skor dan keputusan setiap foto, termasuk foto nonpadi dengan skor tinggi. Jika foto nonpadi lolos, jangan menyebutnya berhasil ditolak. Laporkan keterbatasan ini meskipun logika ambang bekerja sesuai rancangan.

### Pengukuran dan evaluasi pengguna

| ID | Prosedur | Kriteria |
|---|---|---|
| K01 | Jalankan 928 foto uji yang sama sebelum dan sesudah integrasi. Bandingkan kelas dengan label sebenarnya dari seluruh foto sebelum penyaringan skor. Susun matriks kebingungan empat kelas dan hitung akurasi untuk tiap tahap. | Akurasi minimal 90% pada masing-masing tahap. Laporkan presisi, recall dan F1 sesuai proposal. Hasil awal CPU 902/928 (97,20%) hanya menjadi pembanding. |
| K02 | Pilih dan catat 30 ID foto dari data uji. Pada HP Android 13 di Tabel 3.1, ukur tiap inferensi dari masuknya tensor yang sudah diproses sampai empat probabilitas keluar. | Rata-rata 30 durasi harus kurang dari 1.000 ms per foto. Keluarkan waktu kamera, prapemrosesan, penyimpanan dan tampilan. Hasil berlaku untuk perangkat uji. |
| SUS01 | Setelah syarat teknis terpenuhi, minta 20–30 petani masing-masing mencoba satu kali alur memeriksa foto, membaca rekomendasi, menyimpan hasil dan membuka riwayat. Setiap petani menjawab 10 butir SUS dengan skala 1–5. | Rata-rata SUS minimal 68 dari 100. Gunakan kode responden dan sajikan hasil agregat. |

**Catatan waktu.** Tabel 3.3 menyebut hasil tampil, sedangkan Subbab 3.4.5 menetapkan batas hingga probabilitas keluar. K02 mengikuti definisi rinci Subbab 3.4.5. Jika durasi sampai tampilan diukur, laporkan sebagai ukuran terpisah.

### Rekap untuk Bab IV

- **Unit dan integrasi.** Simpan hasil otomatis UT01–UT03 dan bukti alur IT01–IT02. Perbaiki kegagalan sebelum melanjutkan. Pemeriksaan internal IT02 dan pengalaman petani BB09 dapat menggunakan satu rangkaian publikasi dengan bukti terpisah.
- **H1.** Persentase kesesuaian fungsi = jumlah skenario BB yang sesuai dibagi jumlah skenario BB yang dijalankan × 100%. Target akhir 10 dari 10. Jika baru sebagian dijalankan, tulis jumlahnya dan tandai pengujian belum lengkap. Satu skenario yang memiliki beberapa kondisi hanya lulus bila seluruh respons yang disyaratkan sesuai. Catat kegagalan awal dan hasil uji ulang secara terpisah.
- **H2.** Gunakan bukti mode pesawat dari BB01 dan panduan hasil sinkronisasi yang kembali dibuka offline pada BB09.
- **H4.** Sajikan hasil K01 dan K02 secara terpisah. Akurasi dihitung dari jumlah prediksi benar dibagi 928 × 100%. Waktu rata-rata dihitung dari total durasi dibagi 30.
- **H3.** Untuk tiap responden, jumlahkan jawaban butir ganjil dikurangi 1 per butir dan 5 dikurangi jawaban tiap butir genap. Kalikan jumlahnya dengan 2,5. Rata-ratakan skor seluruh responden sesuai Persamaan (2.6) dan (2.7). Skor SUS dilaporkan dalam poin.
- **Urutan.** Tuntaskan uji teknis dan uji ulang yang diperlukan sebelum SUS. Jika syarat teknis belum terpenuhi, kembali ke bagian implementasi atau integrasi yang bermasalah sesuai Gambar 3.1. Jangan mengubah model atau data uji untuk mengejar target.

## 7. Rancangan data lokal

**Contoh penggunaan**  
Petani memulai pemantauan dari hasil yang disimpan pada Senin. Ia mencentang satu langkah dan mengatur pengingat untuk Kamis. Timeline berikut menunjukkan contoh data yang bisa ia tinjau.

| Waktu | Entri timeline | Isi |
|---|---|---|
| Senin, 08.00 | Pemeriksaan awal | Foto pertama dan prediksi blas daun |
| Selasa, 09.15 | Catatan petani | “Ada bercak di ujung daun.” |
| Kamis, 08.30 | Pemeriksaan ulang | Foto kedua dan prediksi blas daun |

Statistik mencatat dua pemeriksaan. Untuk menyusun timeline, baca pemeriksaan dan catatan dengan ID rangkaian yang sama dari SQLite, lalu urutkan dari waktu paling awal. Gunakan ID sebagai pembeda bila waktu sama. Tidak perlu tabel tambahan atau sinkronisasi ke Firestore.

Satu rangkaian menyatukan foto awal dan semua pemeriksaan ulang yang sengaja dihubungkan petani. Menyimpan hasil **Deteksi baru** membuat rangkaian baru meskipun lahan dan kelasnya sama. **Periksa ulang** menambah foto dalam rangkaian yang dipilih.

| Tabel | Kunci dan relasi penting | Aturan |
|---|---|---|
| profil | id tetap 1 | Satu profil lokal untuk seluruh basis data. Nama awal Petani. |
| lahan | id | Nama wajib. Simpan luas dalam m² dan tanggal tanam lokal dalam format YYYY-MM-DD. Jangan menyimpan umur tanaman sebagai angka tetap. |
| panduan | kelas + versi | Salinan teks, referensi, bagian opsional dan daftar gambar lokal sesuai versi. Versi 0 dari APK. Maksimal satu versi aktif per kelas. |
| rangkaian | id, lahan_id opsional | Satu kelompok pemeriksaan. Waktu mulai bersifat opsional. Kolom selesai pada skema lama dapat dibiarkan kosong. Jika lahan dihapus, hubungan lahan menjadi kosong. |
| pemeriksaan | id, rangkaian_id, kelas + versi | Satu foto, skor 0–1 dan identitas model per baris. Nomor urut unik dalam rangkaian. |
| langkah | rangkaian_id + langkah_id | Salinan judul, isi dan urutan langkah saat pemantauan dimulai, beserta waktu pencetangan. |
| catatan | id, rangkaian_id | Petani dapat menulis beberapa catatan pada waktu berbeda. |
| pengingat | id, rangkaian_id | ID lokal dipakai untuk menjadwalkan dan membatalkan notifikasi. |
| cache_cuaca | lokasi_id + jenis | Pisahkan data kondisi kini dan prakiraan agar batas simpannya dapat diterapkan masing-masing. |

Gunakan ID teks unik dari aplikasi kecuali ID profil dan pengingat. Kolom berakhiran `_ms` menyimpan milidetik UTC sejak epoch. Tampilkan jam sesuai zona waktu setempat. Semua jalur foto merupakan jalur relatif di ruang penyimpanan aplikasi. Validasi JSON, nilai tanggal, foto dan satuan luas sebelum penyimpanan.

### Relasi inti

```mermaid
erDiagram
    LAHAN o|--o{ RANGKAIAN : menaungi
    RANGKAIAN ||--|{ PEMERIKSAAN : mencakup
    PANDUAN ||--o{ PEMERIKSAAN : dirujuk
    RANGKAIAN ||--o{ LANGKAH : menyimpan
    RANGKAIAN ||--o{ CATATAN : memiliki
    RANGKAIAN ||--o{ PENGINGAT : menjadwalkan
```

Profil berlaku untuk satu instalasi. Cache cuaca berdiri sendiri agar penghapusan data cuaca tidak mengubah riwayat pemeriksaan.

### Operasi yang perlu dijaga oleh aplikasi

- **Pemasangan awal.** Isi empat panduan awal dan validasi gambar dari aset dalam satu transaksi. Berhentikan aktivasi jika ada kelas kosong. Berkas SQL hanya membentuk struktur dan profil awal. Model, label serta isi panduan tetap perlu disiapkan.
- **Simpan foto pertama.** Salin foto dari kamera atau galeri ke direktori aplikasi. Buat rangkaian dan pemeriksaan pertama dalam satu transaksi. Jika gagal, hapus salinan sementara. Jangan menghapus foto asli di galeri.
- **Mulai pemantauan.** Salin langkah dari versi panduan yang dipilih petani. Gunakan ID langkah yang stabil. Simpan kondisi centang terakhir untuk setiap langkah.
- **Pengingat.** Petani dapat mengubah atau membatalkan pengingat tanpa menghapus pemeriksaan dan catatan. Saat petani mengganti jadwal, batalkan notifikasi lama.
- **Hapus.** Menghapus lahan mempertahankan pemeriksaan. Menghapus rangkaian turut menghapus baris pemeriksaan, catatan, langkah dan pengingatnya. Minta konfirmasi yang menyebut jumlah foto. Setelah transaksi berhasil, batalkan notifikasi dan hapus salinan foto yang tidak lagi digunakan.
- **Cadangan ZIP manual.** Ikuti bagian 5.2. Sertakan data petani, panduan yang dirujuk dan berkas yang diperlukan. Gunakan manifest versi, ukuran dan checksum. Tolak jalur absolut atau jalur keluar folder. Validasi dalam direktori terpisah sebelum mengganti data. Setelah pemulihan, jadwalkan kembali pengingat mendatang jika diizinkan.

## 8. Rancangan Cloud Firestore dan Google Drive

### Koleksi dan hak akses

Empat ID kelas tetap adalah `blas_daun`, `hawar_daun_bakteri`, `bercak_cokelat` dan `daun_sehat`. Gunakan ID ini secara konsisten pada SQLite dan Firestore. Pemetaan ke indeks keluaran model disimpan terpisah dalam aplikasi.

| Jalur dokumen | Isi minimum | Hak akses yang diusulkan |
|---|---|---|
| admins/{uid} | active | Pemeriksaan hak melalui aturan Firestore. Pengelola proyek menetapkan admin. Aplikasi tidak bisa memberikan peran kepada dirinya sendiri. |
| drafts/{kelas} | baseVersion, payload, gambar privat, updatedBy, updatedAt | Hanya admin aktif. Satu draf per kelas untuk lingkup TA. |
| published/{kelas} | kelas, versi, publicationId, publishedAt, payload | Petani hanya membaca empat dokumen aktif. Hanya admin dapat menerbitkan. Jangan sertakan email, ID admin atau token. |
| versions/{publicationId} | salinan konten terbit, kelas, versi, waktu, restoredFrom jika ada | Arsip admin untuk pratinjau dan pemulihan. Buat versi baru setiap kali terbit. |
| activity/{eventId} | uid, tindakan, kelas, waktu, publicationId bila ada | Admin membaca dan menambah log. Jangan izinkan ubah atau hapus log dari aplikasi. |

Aturan akses menolak operasi yang tidak dinyatakan. Periksa akun Firebase dan status admin saat memproses permintaan tulis. Lima ketukan tidak memberikan hak admin. Tolak akses ke draf, arsip, log dan penulisan konten jika akun tidak memiliki dokumen admin aktif. Pengguna aplikasi tidak dapat mengubah status admin sendiri. Uji aturan dengan sesi anonim, akun biasa, admin aktif dan admin nonaktif sebelum menghubungkan data asli.

### Format konten

| Bagian payload | Ketentuan |
|---|---|
| nama, deskripsi | Nama mengikuti pemetaan tetap. Admin menyunting uraian singkat dalam bahasa Indonesia. |
| gejala, penyebab, ciriSehat | Untuk daun sehat gunakan ciri sehat. Untuk penyakit gunakan gejala dan informasi penyebab dengan batasan pada bagian 3.2. |
| langkah | Daftar berurutan berisi id, judul, instruksi dan referensi. ID tidak berubah ketika admin menggeser urutan. |
| pencegahan, pengendalianLanjutan | Saran dan kondisi yang memerlukan konsultasi, dengan rujukan terkait. |
| pengendalianKimia | Opsional untuk kelas penyakit. Tiap anjuran merujuk ke sumber resmi dalam versi yang sama. |
| referensi | Setiap sumber memiliki ID, judul, penulis atau lembaga, tahun bila tersedia, tautan dan jenis sumber. |
| gambar | Maksimal tiga item berurutan. Tiap item berisi fileId, resourceKey bila diperlukan, tipe berkas, keterangan dan checksum. Simpan data gambar di Drive. |

### Urutan sinkronisasi

1. **Admin menyiapkan draf.** Buat ID publikasi unik dan catat versi dasar. Simpan gambar draf baru dalam keadaan privat. Tetap gunakan ID gambar terdahulu jika hanya teks yang berubah.
2. **Aplikasi memeriksa Drive.** Saat admin menerbitkan, periksa akses baca tiap gambar dengan sesi tanpa kredensial admin. Validasi bahwa hasil unduh adalah gambar yang benar. Jangan mengandalkan tautan pratinjau Drive.
3. **Aplikasi menerbitkan melalui Firestore.** Dalam satu transaksi, bandingkan versi dasar dengan versi aktif, cek ID publikasi, lalu tulis konten aktif, arsip dan log. Jika ada perubahan lain, pertahankan draf dan minta admin memuat ulang. Jangan menjalankan unggah atau mengubah izin Drive dalam fungsi transaksi yang dapat diulang.
4. **Jika koneksi terputus.** Periksa arsip berdasarkan ID publikasi sebelum mengulangi operasi. Jika status belum pasti, jangan hapus berkas. Setelah kegagalan dipastikan, kembalikan gambar baru yang tidak terpakai ke status privat. Catat pekerjaan yang belum selesai untuk dicoba lagi.
5. **Perangkat petani.** Ikuti pemicu dan aturan pada bagian 5.1. Siapkan gambar dalam folder versi baru, periksa semua berkas lalu aktifkan panduan lengkap dalam satu transaksi SQLite per kelas. Pertahankan salinan yang masih dirujuk versi lama.
6. **Pemulihan.** Jika versi 4 bermasalah dan admin memilih versi 2, terbitkan salinan versi 2 sebagai versi 5. Perangkat yang menyimpan versi 4 akan mengenali pembaruan. Jangan hapus gambar yang masih dipakai panduan aktif, riwayat lokal atau versi yang dapat dipulihkan.

## 9. Verifikasi dan batas pengujian

**Hasil uji lokal**  
Pada SQLite 3.53.1, seluruh 15 pengujian dengan data sintetis lulus. Pemeriksaan integritas database dan relasi juga dijalankan setelah setiap kasus. Pengujian mencakup penghapusan lahan, batas empat kelas, pemeliharaan progres, pemeriksaan ulang, kegagalan transaksi, status pengingat dan masa simpan cuaca. Paket teknis menyertakan skema, kode uji, dan catatan hasil.

Hasil SQLite tersebut berasal dari pemeriksaan awal skema dan tidak menggantikan UT01–UT03 di Flutter. Pengujian SQLite belum memverifikasi izin Google, unggah dan unduh Drive, Firestore, pemutaran suara, notifikasi Android, inferensi model, atau pemulihan berkas nyata.

Urutan pekerjaan dan kriteria selesai tiap tahap tercantum di bagian 12.

### Hal yang masih perlu divalidasi pada aplikasi

- Uji satu publikasi dua perangkat melalui akun Drive yang mengizinkan akses baca publik. Gunakan gambar contoh yang boleh dibagikan dan verifikasi pengunduhan dalam mode petani tanpa akun.
- Model dan label sudah diperiksa di Python. Pastikan hasil pada Android sesuai dengan bagian 11 dan validasi ambang keputusan sebelum rilis.
- Uji apakah petani dapat menemukan rekomendasi, memulai pemantauan dan menemukan foto pemeriksaan ulang pada timeline. Catat keberhasilan tugas dan kendala sebelum mengukur kemudahan penggunaan dengan SUS.
- Tentukan desain visual, batas ukuran gambar dan kebijakan penyimpanan versi setelah uji awal. Layanan daring belum diaktifkan untuk pengujian.

## 10. Struktur proyek Flutter

**Usulan untuk satu aplikasi Android**  
Kelompokkan kode berdasarkan fitur. Tiap layar memanggil ViewModel untuk menjalankan tindakan pengguna. Repository mengatur kapan harus membaca dari SQLite atau layanan daring. Service menghubungkan aplikasi ke kamera, model dan layanan eksternal. Tambahkan kelas terpisah hanya saat tanggung jawabnya jelas. Riverpod dan GoRouter merupakan usulan untuk pengelolaan status dan navigasi. Desain visual tetap terbuka.

| Direktori | Tanggung jawab |
|---|---|
| `lib/app/` | Memulai aplikasi, memasang dependensi dan memeriksa sesi admin saat berpindah halaman. |
| `lib/core/` | SQLite, akses berkas, pencatatan galat dan komponen umum yang dipakai beberapa fitur. |
| `lib/features/deteksi/` | Kamera, galeri, validasi foto, konversi RGB, pemanggilan model dan pemetaan kelas. |
| `lib/features/panduan/` | Ensiklopedia, rekomendasi, TTS dan pengunduhan versi konten. |
| `lib/features/lahan/` | Pembuatan, pengeditan dan penghapusan lahan. |
| `lib/features/pemantauan/` | Timeline foto dan catatan, pemeriksaan ulang, daftar centang dan pengingat lokal. |
| `lib/features/riwayat/` | Filter pemeriksaan, statistik dan ekspor PDF. |
| `lib/features/cuaca/` | Lokasi opsional, pengambilan data dan masa berlaku cache. |
| `lib/features/profil/` | Profil lokal, pengaturan, ekspor dan impor ZIP manual serta akses admin. |
| `lib/features/admin/` | Autentikasi, dasbor, penyuntingan, publikasi, Drive, versi dan log. |
| `assets/db/`, `assets/model/`, `assets/panduan/` | Skema lokal, model beserta label, panduan dan gambar bawaan yang telah disetujui. |
| `test/` dan `integration_test/` | Uji pemetaan, penyimpanan, perilaku tanpa internet serta integrasi dua perangkat. |

### Jalur eksekusi deteksi

1. ViewModel memeriksa mutu foto dan menunggu konfirmasi pada pratinjau sesuai bagian 3.1. Tolak klik ganda selama pemeriksaan berjalan. Kegagalan cuaca atau sinkronisasi tidak menghambat inferensi.
2. Layanan model memeriksa tensor, urutan label dan identitas model. Jika tidak cocok, jangan menampilkan hasil tebakan atau mencatat pemeriksaan palsu.
3. Olah gambar mengikuti spesifikasi bagian 11. Gunakan pekerjaan asinkron untuk mencegah layar membeku. Gunakan ulang interpreter saat diperlukan dan tutup saat layanan dibuang.
4. Ubah indeks keluaran menjadi ID panduan. Jika hasil meragukan, tawarkan pengambilan ulang. Untuk skor di bawah ambang, hentikan proses tanpa rekomendasi, pencatatan atau perubahan statistik.
5. Jika skor memenuhi ambang, ambil panduan lokal dan tampilkan pratinjau hasil. Sesuai usulan bagian 3.1, tunggu pilihan Simpan hasil untuk menulis skor, foto, identitas model serta versi panduan yang ditampilkan. Jika penyimpanan gagal, pertahankan pratinjau dan berikan pilihan coba lagi.
6. Tampilkan panduan dan pilihan pemantauan. Pemeriksaan ulang yang disimpan masuk ke rangkaian yang sama. Jangan menimpa hasil awal.

## 11. Model yang dipilih dan bukti pengujian

**Keputusan integrasi**  
Gunakan berkas unggahan pengguna yang menghasilkan 902 prediksi benar dari 928 gambar uji. Salinan lain dengan nama dan ukuran sama menghasilkan 797 prediksi benar. Bedakan model dari SHA-256, lalu tetapkan identitas itu sebagai `model_id` pada tabel pemeriksaan.

| Parameter | Nilai terverifikasi |
|---|---|
| Aset | `assets/model/mobilenetv2_rice_leaf.tflite` |
| Ukuran | 2.860.240 byte, sekitar 2,73 MiB |
| SHA-256 | `4063fa01ec9e3c12f27c7dd9ca4cf72bceedfdb78a68316bbdb093e07a648328` |
| Input | float32, bentuk [1, 224, 224, 3], kanal RGB |
| Prapemrosesan | Konversi RGB, ubah ukuran langsung ke 224 × 224, bagi tiap nilai kanal dengan 255,0. Tanpa augmentasi saat inferensi. |
| Keluaran | float32, bentuk [1, 4]. Gunakan nilai terbesar dan indeksnya. Model sudah memuat softmax. |
| Skor | Simpan angka asli 0–1. Bulatkan hanya saat menampilkan persen. |
| Label | Baca `assets/model/labels.txt` menurut urutan baris. Jangan urutkan ulang berdasarkan terjemahan. |

### Hubungan keluaran model dengan panduan

| Indeks | Label asli | ID di Firestore dan SQLite | Nama sesuai rancangan |
|---|---|---|---|
| 0 | brown_spot | bercak_cokelat | Bercak cokelat |
| 1 | leaf_blast | blas_daun | Blas daun |
| 2 | leaf_blight | hawar_daun_bakteri | Hawar Daun |
| 3 | normal | daun_sehat | Daun sehat |

Pertahankan ID internal lama `hawar_daun_bakteri` agar relasi SQLite dan Firestore tetap cocok dengan paket integrasi sebelumnya. Gunakan nama tampilan **Hawar Daun** pada semua keluaran untuk pengguna, termasuk saat membaca versi lama. Label asli `leaf_blight`, indeks 2 dan berkas model tetap sama.

### Hasil uji ulang di CPU

Uji menggunakan LiteRT di Python, data dari `test_928.zip` dan urutan `test_split_manifest.csv`. Seluruh foto berukuran 224 × 224 dengan 232 gambar per kelas. Semua prediksi dihitung tanpa penolakan berdasarkan ambang. Hasil ini belum mengukur performa kamera, waktu inferensi Android, atau akurasi di lapangan.

| Metrik | Uji ulang |
|---|---:|
| Benar / total | 902 / 928 |
| Kesalahan | 26 |
| Akurasi | 97,20% |
| Presisi makro | 97,29% |
| Recall makro | 97,20% |
| F1 makro | 97,21% |

Baris pada matriks berikut menunjukkan kelas aktual. Kolom menunjukkan hasil prediksi.

| Aktual | Bercak cokelat | Blas daun | Hawar daun | Sehat |
|---|---:|---:|---:|---:|
| Bercak cokelat | 218 | 11 | 3 | 0 |
| Blas daun | 2 | 227 | 3 | 0 |
| Hawar daun | 0 | 5 | 227 | 0 |
| Sehat | 0 | 2 | 0 | 230 |

Sebanyak 11 dari 26 kesalahan berupa bercak cokelat yang diprediksi sebagai blas daun. Sertakan contoh kedua kelas ini saat menguji tampilan hasil dan pemetaan rekomendasi.

### Ambang keputusan dan batas klaim

**Kandidat ambang untuk uji Android**

Pada 928 foto validasi, urutkan skor maksimum dari kecil ke besar. Untuk sasaran awal menerima sedikitnya 95% foto validasi, ambil skor ke-47 sebagai ambang. Hasilnya 0,73588014 atau sekitar 73,59%. Sebanyak 882 dari 928 foto validasi memenuhi ambang. Sasaran 95% merupakan usulan untuk mengatur frekuensi foto ulang. Tetapkan ambang sebelum pengujian akhir dan gunakan skor asli tanpa pembulatan. Jangan memilih ambang berdasarkan hasil uji.

**Simulasi berdasarkan skor model asli di CPU**

| Kelompok | Jumlah | Diminta ulang | Lolos |
|---|---:|---:|---:|
| Daun padi uji internal | 928 | 39 | 889 |
| Daun padi eksternal dengan dua kondisi yang dikenal | 80 | 24 | 56 |
| Foto nonpadi | 588 | 181 | 407 |

Sebanyak 407 foto nonpadi masih lolos, termasuk kemungkinan objek dengan skor tinggi. Pada uji tambahan terpisah, foto bunga memperoleh skor blas daun 99,82%. Hindari klaim bahwa aplikasi memverifikasi spesies tanaman. Simulasi ini belum mencakup pemeriksaan mutu, konfirmasi petani atau pengujian aplikasi Android.

**Pelaporan pengujian**

Ukur akurasi empat kelas pada seluruh 928 foto uji sebelum penyaringan, lalu bandingkan dengan hasil awal 97,20%. Laporkan jumlah foto yang diminta ulang secara terpisah. Untuk uji black-box gunakan foto nonpadi, periksa respons aplikasi dan catat semua yang lolos. Bedakan kesesuaian respons terhadap ambang dari kemampuan menolak objek di luar cakupan.

### Pemeriksaan sebelum rilis Android

- Periksa SHA-256 model dan isi label sebelum membangun APK. Simpan kedua berkas sebagai satu pasangan.
- Bandingkan empat skor model di Flutter dengan CSV acuan menggunakan foto yang sama. Mulai dari setidaknya satu foto per kelas, lalu jalankan seluruh rangkaian uji. Jika skor berbeda, cek orientasi, dekode warna, interpolasi gambar dan skala input.
- Uji foto kamera dengan orientasi berbeda serta ukuran selain 224 × 224. Nilai perubahan rasio aspek, karena foto uji awal sudah persegi.
- Uji keadaan tanpa jaringan dan tanpa izin lokasi. Periksa bahwa skor mentah, versi panduan dan ID model tersimpan.
- Ukur waktu muat, prapemrosesan, inferensi dan penyimpanan secara terpisah pada perangkat Android. Jangan mencantumkan waktu CPU pengujian ini sebagai waktu perangkat.

## 12. Roadmap pengembangan

**Target demo pertama**

Di HP Android dalam mode pesawat, petani membuka SIPADI tanpa login, memilih foto dari galeri, melihat prediksi dan rekomendasi, lalu menyimpan hasil. Setelah aplikasi ditutup dan dibuka kembali, foto dan hasil tetap muncul di riwayat.

**Jadwal kerja**

Bulan mengacu pada urutan bulan penelitian di Tabel 1.1 proposal, halaman 7. Pembagian pekerjaan per tahap di bawah ini merupakan usulan pelaksanaan. Gunakan satu aplikasi Flutter, model MobileNetV2 yang sudah ada dan layanan gratis tanpa aktivasi penagihan.

| Tahap | Waktu | Pekerjaan | Tanda selesai |
|---|---|---|---|
| 1. Deteksi offline | Bulan 4 | Siapkan Flutter, SQLite, empat panduan lokal dan model TFLite asli. Mulai dari galeri, lalu tambahkan kamera dan pemeriksaan kualitas foto. | Demo pertama berhasil. Uji satu foto acuan per kelas dan pastikan hasil dengan skor rendah tidak masuk riwayat. |
| 2. Pembaruan panduan | Bulan 4–5 | Coba satu kelas dahulu. Hubungkan login admin, Firestore untuk teks dan Drive untuk gambar. Lanjutkan ke empat kelas, draf, publikasi, log dan pemulihan versi. | Admin menerbitkan satu revisi. HP petani menerima teks dan gambar saat Wi-Fi atau data seluler tersambung kembali. Jika unduhan terputus, versi lama tetap terbaca. |
| 3. Pemantauan petani | Bulan 5 | Hubungkan lahan opsional, riwayat, checklist, catatan, pengingat dan pemeriksaan ulang ke timeline. | Foto awal dan foto ulang muncul dalam satu rangkaian. Revisi panduan dari admin tidak menghapus catatan atau centang lama. |
| 4. Fitur pelengkap | Bulan 5 | Lengkapi ensiklopedia, statistik, TTS, ukuran teks, cuaca, PDF serta ekspor dan impor ZIP manual. | Cadangan dapat dipulihkan setelah konfirmasi. Deteksi tetap berjalan ketika cuaca, lokasi atau suara tidak tersedia. |
| 5. Pengujian dan Bab IV | Bulan 5–6 | Catat hasil teknis, perbaiki kegagalan dan uji ulang. Pada bulan 6, jalankan SUS setelah syarat teknis terpenuhi. | Bukti pengujian, rekap hasil dan kendala siap dibahas di Bab IV. |

**Cara menjalankan pengujian**

- Siapkan bukti sambil membangun fitur. Gunakan lembar uji V-Model yang sudah ada untuk 3 uji unit, 2 uji integrasi dan 10 skenario black-box. Catat hasil aktual dan simpan tangkapan layar atau log terkait.
- Sebelum SUS, tuntaskan uji unit dan integrasi, pastikan 10 dari 10 skenario black-box berhasil, ukur akurasi minimal 90% sebelum dan sesudah integrasi pada 928 foto yang sama, serta rata-rata waktu inferensi Android kurang dari 1 detik pada 30 foto.
- Minta 20–30 petani mencoba alur utama dan mengisi 10 butir SUS. Bandingkan rata-rata dengan acuan 68 poin. Laporkan hasil apa adanya.

**Langkah pertama saat mulai coding**

Jalankan satu foto acuan dari galeri pada HP uji. Cocokkan keempat skor TFLite dan urutan label dengan hasil acuan Python sebelum menghubungkan prediksi ke panduan. Jika hasil berbeda, periksa berkas model, urutan label, ukuran citra dan skala RGB.

**Catatan pelaksanaan**

Mulai dari proyek yang ada jika tersedia dan pertahankan kode yang sudah berfungsi. Gunakan data uji terpisah selama pengembangan. Jangan mengunggah data pribadi atau mengubah izin Drive produksi untuk percobaan. Sebelum pengujian bersama petani, ganti seluruh konten contoh dengan panduan bersumber yang sudah ditinjau.

## Lampiran. Variasi untuk pengembang

Gunakan daftar lama ini sesuai fitur yang berubah atau masalah yang ditemukan. Skenario U01–U35 bukan tambahan pada penyebut BB01–BB10. Cakupan pelaporan utama terbatas pada fungsi yang diuji. Jika kebutuhan penelitian berubah setelah konfirmasi dengan pengguna, dokumentasikan revisi sebelum pengujian.

| ID | Skenario | Hasil yang diharapkan |
|---|---|---|
| U01 | Buka instalasi baru dalam mode pesawat | Petani dapat memeriksa foto dan membaca panduan awal tanpa akun. |
| U02 | Ketuk versi lima kali lalu coba masuk dengan akun tanpa hak admin | Akses pengelolaan dan penulisan konten ditolak. |
| U03 | Simpan draf dengan gambar baru | Perangkat petani masih menampilkan versi lama. Gambar draf tetap privat. |
| U04 | Terbitkan gambar dan teks pada perangkat admin, lalu sinkronkan perangkat petani tanpa akun | Gambar dan teks versi yang sama tampil tanpa admin membuka Drive atau petani masuk Google. |
| U05 | Putuskan jaringan saat unggah, lalu tekan coba lagi | Draf tetap ada, versi lama tetap aktif hingga berhasil, dan hanya satu versi baru terbit. |
| U06 | Tolak izin berbagi gambar atau cabut akses Drive | Admin mendapat penjelasan dan pilihan pemulihan. Aplikasi tidak menerbitkan referensi gambar yang tidak dapat dibaca. |
| U07 | Putuskan jaringan saat petani mengunduh gambar baru | Salinan lengkap terakhir tetap terbuka. Sinkronisasi berikutnya dapat dilanjutkan. |
| U08 | Ubah urutan langkah ketika petani telah mencentang sebagian tindakan | Centang pemantauan lama tidak berpindah. Pemantauan baru memakai urutan terbaru. |
| U09 | Pulihkan versi lama | Teks dan gambar lama dapat dibuka kembali setelah sinkronisasi. Riwayat versi sesudahnya tetap ada. |
| U10 | Tolak lokasi, hilangkan suara lokal atau habiskan kuota cuaca | Petani tetap dapat memeriksa foto dan membaca rekomendasi. |
| U11 | Pulihkan cadangan rusak, lalu uji cadangan valid pada perangkat lain | Upaya pertama tidak merusak data. Upaya kedua mengembalikan riwayat, foto, dan hubungan antarcatatan. |
| U12 | Gunakan foto uji untuk setiap indeks keluaran model | Nama kelas dan konten sesuai berkas label. Prediksi daun sehat menampilkan pemeliharaan. |
| U13 | Pilih berkas rusak atau gambar seragam | Aplikasi meminta foto baru tanpa menambah riwayat atau statistik. |
| U14 | Pilih foto benda, lalu pilih Ganti foto pada pratinjau | Aplikasi tidak menjalankan inferensi dan tidak menyimpan foto itu. |
| U15 | Uji skor tiruan sedikit di bawah, tepat pada, dan sedikit di atas ambang | Skor pertama memicu pesan gambar belum dikenali tanpa rekomendasi, penyimpanan atau perubahan statistik. Dua skor lainnya menampilkan hasil. |
| U16 | Masukkan foto bunga dan konfirmasi sebagai daun padi | Catat skor dan keputusan. Jika foto lolos, laporkan sebagai nonpadi yang keliru diterima. Pastikan petani dapat mengganti foto tanpa menyimpan hasil. |
| U17 | Tolak atau batalkan foto ulang dari pemantauan | Timeline, foto, centang, pengingat dan statistik sebelumnya tetap utuh. |
| U18 | Simpan foto awal, mulai pemantauan, centang satu langkah, tambah catatan, lalu simpan foto pemeriksaan ulang. Buka kembali aplikasi tanpa internet. | Timeline menampilkan foto awal, catatan dan foto berikutnya sesuai urutan waktu. Kedua foto dapat dibuka. Centang tetap tersimpan. Statistik menghitung dua pemeriksaan. |
| U19 | Jadwalkan pengingat pemeriksaan ulang dengan izin notifikasi, lalu uji kembali dengan izin ditolak. | Saat diizinkan, pengingat lokal muncul sesuai jadwal tanpa internet. Jika izin ditolak, aplikasi menjelaskan kendalanya dan petani tetap bisa memeriksa ulang secara manual. |
| U20 | Pilih tiga gambar, coba tambahkan gambar keempat lalu ganti satu gambar. | Aplikasi menolak penambahan keempat sebelum unggah. Setelah penggantian, petani melihat tiga gambar sesuai urutan versi baru. |
| U21 | Terbitkan panduan tanpa pengendalian kimia. Lalu isi bagian itu tanpa rujukan resmi dan coba terbitkan kembali. | Publikasi pertama berhasil tanpa bagian kosong. Publikasi kedua tertahan, draf tetap ada dan petani masih melihat versi pertama. |
| U22 | Lengkapi rujukan resmi, terbitkan, sinkronkan dan buka lagi tanpa jaringan. | Anjuran dan identitas sumber muncul terpisah di panduan. Daftar centang hanya berisi langkah umum. |
| U23 | Periksa hasil indeks 2 dan 3 di hasil deteksi, ensiklopedia, riwayat, TTS dan PDF. | Indeks 2 tampil sebagai Hawar Daun tanpa kesimpulan penyebab bakteri. Indeks 3 menampilkan pemeliharaan tanpa bagian pengendalian kimia. |
| U24 | Buka aplikasi tanpa jaringan. Terbitkan revisi panduan, lalu sambungkan Wi-Fi. Ulangi dengan data seluler pada hari yang sama. | Pada kedua percobaan, aplikasi memeriksa versi otomatis dan mengaktifkan revisi lengkap tanpa ketukan. Deteksi tetap tersedia. |
| U25 | Hubungkan Wi-Fi tanpa akses internet lalu pulihkan akses tanpa mengganti Wi-Fi. | Aplikasi menggunakan panduan lokal, tidak menandai pemeriksaan berhasil saat server belum terjangkau dan mencoba ulang otomatis hingga terhubung. |
| U26 | Tutup aplikasi saat offline, pulihkan koneksi dan buka kembali. Ulangi dengan aplikasi di latar belakang. | Aplikasi memeriksa versi saat aktif kembali. Jika salinan sudah lengkap dan versinya sama, aplikasi tidak mengunduh ulang gambar. |
| U27 | Picu beberapa peristiwa koneksi selama unduhan dan tekan Perbarui Konten. | Hanya satu proses berjalan pada saat yang sama. Tidak ada aktivasi ganda, kehilangan centang atau perubahan isi riwayat lama. |
| U28 | Aktifkan jaringan, lalu ekspor manual ke penyimpanan lokal dalam mode pesawat. | Koneksi hanya memicu pemeriksaan panduan. Ekspor manual menghasilkan satu ZIP tanpa login. Jumlah pemeriksaan dan foto sesuai data asal. |
| U29 | Pilih ZIP valid pada HP berisi riwayat, periksa ringkasan lalu tekan Batal. | Riwayat, foto, pengaturan dan pengingat semula tetap utuh. |
| U30 | Pulihkan ZIP berisi dua pemeriksaan pada HP yang memiliki tiga pemeriksaan berbeda. Konfirmasi penggantian lalu pulihkan ZIP yang sama sekali lagi. | Setiap pemulihan menghasilkan dua pemeriksaan. Tidak ada data ganda. Foto, timeline, centang dan statistik sesuai cadangan. Pengingat lama tidak aktif lagi. |
| U31 | Simulasikan kegagalan penulisan setelah konfirmasi, lalu buka ulang aplikasi. | Data dan foto sebelumnya tetap dapat digunakan. Tidak ada campuran data lama dan baru. Petani dapat mencoba kembali. |
| U32 | Masuk sebagai admin, diamkan lebih dari 30 menit, tutup lalu buka ulang aplikasi. Ketuk versi lima kali saat online. | Aplikasi dibuka dalam mode petani. Setelah lima ketukan dan pemeriksaan hak aktif, dasbor terbuka tanpa login ulang jika sesi masih valid. |
| U33 | Pilih Keluar, tekan tombol kembali, lalu ketuk versi lima kali. | Dasbor tetap tertutup. Aplikasi meminta login baru. Riwayat petani tetap ada. |
| U34 | Nonaktifkan hak admin saat sesi masih berjalan. Uji pembacaan draf dan penulisan konten melalui Firestore, lalu buka kembali dasbor. | Server menolak kedua operasi. Aplikasi menolak akses pengelolaan. Panduan terbit masih dapat dibaca dalam mode petani. |
| U35 | Mulai ekspor dengan data uji, batalkan saat muncul peringatan lalu ulangi dan lanjutkan. Buka ZIP dan impor di perangkat uji. | Peringatan muncul sebelum ZIP dibuat. Pembatalan tidak membuat berkas. ZIP dapat dibaca dan diimpor tanpa kata sandi serta tidak berisi kredensial, token atau draf admin. |

## Rujukan teknis

- [Google Drive API untuk unggah berkas](https://developers.google.com/workspace/drive/api/guides/manage-uploads), [izin aplikasi](https://developers.google.com/workspace/drive/api/guides/api-specific-auth), [hak akses berkas](https://developers.google.com/workspace/drive/api/guides/manage-sharing) dan [kunci sumber daya](https://developers.google.com/workspace/drive/api/guides/resource-keys)
- [Kuota Google Drive API](https://developers.google.com/workspace/drive/api/guides/quotas) dan [ketentuan penggunaan](https://developers.google.com/workspace/drive/api/terms)
- [Paket Firebase](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans) dan [batas Cloud Firestore](https://firebase.google.com/docs/firestore/quotas)
- [Ketentuan WeatherAPI](https://www.weatherapi.com/terms.aspx) dan [paket layanan](https://www.weatherapi.com/pricing.aspx)
- [Flutter TTS](https://pub.dev/packages/flutter_tts) dan [pengaturan suara Android](https://support.google.com/accessibility/android/answer/6006983?hl=id)
- [Transaksi Firestore](https://firebase.google.com/docs/firestore/manage-data/transactions) dan [kondisi akses dokumen](https://firebase.google.com/docs/firestore/security/rules-conditions)
- [Relasi SQLite](https://www.sqlite.org/foreignkeys.html) dan [konfigurasi sqflite](https://pub.dev/documentation/sqflite/latest/sqflite/openDatabase.html)
- [Notebook penelitian, khususnya bagian 5, 9 dan 10](https://colab.research.google.com/drive/1GUEHV6SDlPLSh7Gr8xbsUBs-hOyXwqcf?usp=sharing), [label](https://drive.google.com/file/d/1fHPOD7Lh2bZEGwwpynwRDZ8FGTZTnNzn/view) dan [manifest foto uji](https://drive.google.com/file/d/1Sed5hH3sPgdZwij7PtYuKEWS0DMt9tNs/view)
- [Arsitektur Flutter](https://docs.flutter.dev/app-architecture/guide), [contoh pembagian fitur](https://docs.flutter.dev/app-architecture/case-study) dan [plugin tflite_flutter](https://pub.dev/packages/tflite_flutter)
