# Desain UI/UX SIPADI

**Versi desain 1.0 · 15 Desember 2026 · Android (Flutter) · Belum diimplementasikan**

Dokumen ini menetapkan tema, komponen, alur layar, animasi dan aturan konsistensi SIPADI. Perilaku aplikasi mengikuti `docs/PRD_SIPADI_Draf_0.11.md`. Tampilan mengikuti referensi milik pengguna di `docs/referensi/desain-referensi-1.png`. Fakta produk ada di `PRODUCT.md`. Mockup semua layar ada di `docs/mockup/sipadi-mockup.html`; buka di browser dengan koneksi internet karena font dan ikon UI dimuat dari Google Fonts.

Dokumen ini mengisi bagian "Desain UI/UX: Ditunda" pada PRD bagian 1. Jika keduanya bertentangan, perilaku mengikuti PRD dan tampilan mengikuti dokumen ini.

---

## 1. Arah desain

**Gagasan utama.** Sawah dan langit di atas, alat kerja yang bersih di bawah. Setiap layar utama dibuka dengan foto: langit dan sawah di beranda, daun yang diperiksa di kamera dan hasil. Di bawah foto, kartu putih berisi informasi yang bisa langsung dipakai. Kesannya cerah, akrab dan bisa dipercaya. Desain ini sengaja menolak gaya aplikasi lama yang serba putih hangat dan hijau tua.

**Gerakan khas.** Foto daun yang dipilih petani tidak pernah hilang dari layar. Foto berpindah dari kamera ke pratinjau lalu menjadi kepala halaman hasil, dan kartu hasil naik menutupi tepi bawahnya. Petani selalu melihat foto mana yang sedang dibicarakan aplikasi.

**Mode permukaan.** Operate: petani datang untuk menyelesaikan tugas. Pola Android yang sudah dikenal didahulukan. Gaya hanya masuk lewat warna, tipografi, ikon 3D, foto dan gerakan khas di atas.

**Suasana pemakaian.** Petani berdiri di pematang sawah pada siang hari, layar terkena matahari, satu tangan memegang HP dan tangan lain memegang daun. Karena itu tema terang menjadi tema utama, teks bertinta gelap dengan kontras tinggi, dan tombol penting berada di separuh bawah layar.

---

## 2. Penyesuaian referensi terhadap PRD

Referensi diikuti untuk tata letak, warna, bentuk kartu, ikon 3D dan navigasi. Bagian berikut diubah karena PRD mewajibkan perilaku lain.

| Di referensi | Di SIPADI | Alasan |
|---|---|---|
| Sapaan "Selamat pagi, Pak Budi" dengan avatar 3D | Sapaan sesuai jam dengan nama panggilan. Bawaannya "Petani", dan avatar memakai ikon 3D petani | PRD P01 dan tabel `profil`: nama panggilan opsional, nama awal "Petani" |
| Ikon cari dan lonceng di kanan atas | Penanda status sinkronisasi atau offline, hanya muncul bila relevan. Fitur cari dipindah ke Riwayat | PRD tidak memiliki kotak masuk notifikasi. Pengingat memakai notifikasi Android. Pencarian ada di P07 |
| Kartu cuaca berisi suhu, kelembapan, curah hujan dan angin | Ditambah baris "Diperbarui 08.30 · WeatherAPI.com". Prakiraan 3 hari ada di layar Cuaca | PRD P10: sumber, lokasi, waktu dan prakiraan tiga hari |
| Menu Utama: Lahan, Penyakit, Pantau, Statistik, Lainnya | Info penyakit, Pemantauan, Statistik, Cuaca | Lahan dan Profil sudah ada di navigasi bawah, jadi tidak diulang |
| Kartu lahan menampilkan tanggal | Kartu lahan menampilkan umur tanaman: "Hari ke-45" | PRD P02 menghitung umur tanaman dari tanggal tanam |
| Kamera dengan bingkai pindai dan garis bercahaya | Bingkai sudut statis tanpa garis pindai. Tombol rana di tengah, galeri di kiri, panduan foto di kanan | Aplikasi memeriksa satu foto, bukan memindai langsung. Garis pindai memberi kesan palsu |
| Tombol "Periksa Daun" langsung di layar kamera | Pratinjau dengan "Ganti foto" dan "Ya, periksa daun padi ini" | PRD 3.1: konfirmasi sebelum inferensi |
| Hasil dibuka dengan foto sawah | Hasil dibuka dengan foto daun yang diperiksa | Petani perlu memastikan foto yang dinilai. Foto sawah tidak memberi informasi |
| Tile Skor model, Varietas, Luas lahan | Tile Skor model, Lahan, Umur tanaman. Jika belum ada lahan, tile kedua berisi "Pilih lahan" | Varietas dan luas hanya tersedia jika lahan sudah terhubung |
| Kotak centang langsung di hasil | Hasil menampilkan langkah bernomor. Kotak centang hanya ada di Pemantauan | PRD 4.1: daftar centang dibuat saat "Mulai pemantauan" |
| Hasil tanpa tombol simpan | Bilah bawah berisi "Foto ulang" dan "Simpan hasil" | PRD 3.1: hasil disimpan hanya atas pilihan petani |
| Judul dengan huruf kapital tiap kata ("Hasil Pemeriksaan") | Huruf kapital hanya di awal kalimat ("Hasil pemeriksaan") | Menyamakan dengan teks tombol di PRD ("Simpan hasil", "Foto ulang") |
| Kartu kaca dengan efek blur | Kartu putih 94% tanpa blur | HP kelas bawah. Efek blur (`BackdropFilter`) berat di GPU lemah |

---

## 3. Tema

### 3.1. Warna

Strategi warna: hijau padi sebagai aksen utama di atas dasar putih dan abu kehijauan. Biru langit hadir lewat foto dan kartu cuaca. Warna kondisi hanya dipakai untuk kondisi daun. Semua pasangan teks di bawah sudah diuji dan kontrasnya minimal 4,5:1.

**Peran warna Material 3 (tema terang)**

| Peran | Token | Hex | Dipakai untuk |
|---|---|---|---|
| primary | `warna.primer` | `#2E7D32` | Tombol utama, navigasi aktif, tautan, kotak centang aktif |
| onPrimary | `warna.diAtasPrimer` | `#FFFFFF` | Teks di atas primer (5,13:1) |
| primaryContainer | `warna.wadahPrimer` | `#E3F1DF` | Chip lahan, latar ikon aktif |
| onPrimaryContainer | `warna.diAtasWadahPrimer` | `#1E5A23` | Teks chip hijau (7,05:1) |
| secondaryContainer | `warna.wadahLangit` | `#E7EEFA` | Chip luas lahan, info cuaca |
| onSecondaryContainer | `warna.diAtasWadahLangit` | `#2C5BA8` | Teks chip biru (5,68:1) |
| surface | `warna.permukaan` | `#FFFFFF` | Latar layar di bawah header foto |
| surfaceContainerLow | `warna.kartu` | `#F2F5F2` | Kartu di atas latar putih |
| surfaceContainerHighest | `warna.kartuTegas` | `#E8EDE9` | Tile skor, bidang input |
| background (luar) | `warna.latar` | `#EEF3EF` | Latar layar tanpa foto (admin, formulir) |
| onSurface | `warna.tinta` | `#1B211D` | Teks utama (16,38:1 di putih) |
| onSurfaceVariant | `warna.tintaLembut` | `#56625A` | Teks pendukung (6,38:1 di putih, 5,81:1 di kartu) |
| outlineVariant | `warna.garis` | `#D5DDD7` | Pemisah dan tepi kartu di atas foto |
| inverseSurface | `warna.tintaPekat` | `#1B211D` | Tombol kamera, snackbar |
| error | `warna.galat` | `#B3261E` | Pesan galat (6,54:1) |
| langitAtas, langitBawah | `warna.langit*` | `#BFDDF5` → `#EAF3FB` | Gradasi cadangan bila foto header gagal dimuat |
| bingkaiKamera | `warna.bingkai` | `#5BE584` | Hanya bingkai sudut di kamera, di atas foto. Tidak dipakai untuk teks |

**Warna kondisi daun.** Setiap warna selalu disertai nama kondisi dan ikon, tidak pernah berdiri sendiri.

| Kondisi | Teks / garis | Wadah | Kontras | Ikon |
|---|---|---|---|---|
| Bercak cokelat | `#7A4A1F` | `#F5EADF` | 6,27:1 | `daun.png` + titik |
| Blas daun | `#A83A2A` | `#FBE6E1` | 5,30:1 | `daun.png` + belah ketupat |
| Hawar Daun | `#8A6200` | `#FCF1D2` | 4,87:1 | `daun.png` + garis tepi |
| Daun sehat | `#1E5A23` | `#E3F1DF` | 7,05:1 | `herba.png` |
| Belum dikenali | `#4A5866` | `#ECF0F3` | 6,37:1 | `kaca_pembesar.png` |
| Peringatan mutu foto | `#8C5A00` | `#FFF4D6` | 5,36:1 | Material `wb_sunny` / `blur_on` |

**Tema gelap.** Ditunda untuk versi TA. Alasannya, layar gelap sulit dibaca di bawah terik matahari. Token tetap memakai peran Material agar tema gelap bisa ditambahkan tanpa mengubah komponen. Dynamic Color (Material You) tidak dipakai karena warna kondisi harus tetap.

### 3.2. Tipografi

Font: **Plus Jakarta Sans** (lisensi OFL), disimpan sebagai aset lokal dengan bobot 400, 500, 600, 700 dan 800. Font ini dipilih karena dirancang di Indonesia, nyaman untuk teks bahasa Indonesia, dan bentuknya paling dekat dengan huruf geometris membulat di referensi. Cadangannya Roboto. Semua ukuran memakai sp agar mengikuti pengaturan huruf sistem. Angka memakai `FontFeature.tabularFigures()`.

Ukuran isi 17 sp, sedikit di atas standar 16 sp, karena sebagian pengguna petani senior.

| Peran M3 | Token | Ukuran / tinggi baris | Bobot | Dipakai untuk |
|---|---|---|---|---|
| displaySmall | `teks.angkaBesar` | 34 / 40 | 800 | Suhu, skor model di tile hasil |
| headlineSmall | `teks.judulLayar` | 24 / 32 | 800 | Judul layar dan nama kondisi di hasil |
| titleLarge | `teks.judulBagian` | 20 / 28 | 700 | Judul bagian ("Menu utama", "Penanganan") |
| titleMedium | `teks.judulKartu` | 17 / 24 | 700 | Nama lahan, nama langkah |
| bodyLarge | `teks.isi` | 17 / 26 | 400 | Teks panduan dan paragraf |
| bodyMedium | `teks.isiKecil` | 15 / 22 | 400 | Keterangan kartu, metadata penting |
| labelLarge | `teks.tombol` | 16 / 24 | 700 | Label tombol |
| labelMedium | `teks.chip` | 13 / 18 | 600 | Chip, label navigasi bawah, label tile |
| labelSmall | `teks.mikro` | 12 / 16 | 500 | Atribusi WeatherAPI dan sumber. Tidak dipakai untuk informasi utama |

Aturan:
- Paling banyak tiga ukuran teks dalam satu kartu.
- Rata kiri, kecuali angka di tile dan label navigasi.
- Huruf kapital hanya di awal kalimat dan pada nama diri (SIPADI, IR64, Hawar Daun).
- Pengaturan ukuran teks di aplikasi menawarkan tiga skala: Normal (1,0), Besar (1,2) dan Sangat besar (1,4). Skala ini dikalikan dengan skala sistem dan dibatasi paling tinggi 2,0.

### 3.3. Bentuk, spasi dan elevasi

**Radius**

| Token | Nilai | Dipakai untuk |
|---|---|---|
| `radius.kecil` | 8 dp | Chip, thumbnail kecil di daftar |
| `radius.sedang` | 12 dp | Thumbnail lahan, bidang input, tile |
| `radius.kartu` | 16 dp | Kartu |
| `radius.lembar` | 28 dp | Sudut atas bottom sheet, sudut bawah header foto beranda |
| `radius.penuh` | 999 | Tombol, tombol kamera, ikon bulat |

**Spasi.** Kelipatan 4 dp: 4, 8, 12, 16, 20, 24, 32, 40.
- Margin layar: 16 dp.
- Jarak antarkartu dalam satu daftar: 12 dp.
- Jarak antarbagian: 24 dp.
- Jarak judul bagian ke isinya: 12 dp, dan di atas judul bagian selalu 24 dp atau lebih.
- Padding dalam kartu: 16 dp, atau 12 dp untuk kartu daftar yang memuat thumbnail.

**Elevasi**
- Kartu di atas latar putih memakai warna `kartu` tanpa bayangan, seperti di referensi.
- Kartu yang melayang di atas foto memakai putih 94% dengan bayangan lembut `0 4 16 rgba(27,33,29,0.10)`.
- Tombol kamera memakai bayangan `0 6 16 rgba(27,33,29,0.25)`.
- Bilah navigasi bawah dan bilah aksi bawah memakai garis atas `garis` tanpa bayangan.

### 3.4. Ikon, ilustrasi dan foto

- **Ikon antarmuka:** Material Symbols Rounded, bobot 400, ukuran 24 dp, gaya garis. Ikon navigasi yang aktif memakai versi terisi. Disimpan sebagai font lokal agar berjalan offline.
- **Logo SIPADI (revisi kedua, 16 Des 2026):**
  - **Bentuk:** bulir padi emas dengan satu daun hijau muda, di dalam bingkai pindai berwarna mint `#B4F2C4`. Latarnya kotak bersudut 26/96 dengan gradasi `#36A852` → `#1D7434` → `#11502A` dan kilau putih tipis di kiri atas.
  - **Warna bulir:** gradasi `#FFEB9C` → `#F5C842` → `#D89A1E`. Posisi tujuh bulir dihitung di sepanjang kurva batang agar rapi dan simetris.
  - **Makna:** padi dan kamera pemeriksa dalam satu tanda. Logo tetap terbaca sampai ukuran 20 px.
  - **Wordmark:** "SI**PADI**" Plus Jakarta Sans 800, "SI" berwarna tinta dan "PADI" berwarna `primer`.
  - **Berkas:** `docs/mockup/aset/logo/logo-sipadi.svg`. Alternatif yang ditolak: `opsi2-bulir-emas.svg`, yang tidak menyiratkan fungsi memeriksa, dan `opsi1-daun-pindai-v2.svg`, yang kurang terasa "padi".
  - **Ikon aplikasi (adaptive icon):** bulir dan bingkai menjadi lapisan depan, gradasi hijau menjadi lapisan belakang. Ikon monokrom Android 13 memakai siluet bulir dan bingkai.
- **Ikon menu dan avatar (revisi 16 Des 2026, sama persis dengan referensi):** ikon menu beranda dan avatar petani dipotong langsung dari gambar referensi pengguna (`docs/referensi/desain-referensi-1.png`), karena ikon itu tidak ada di library mana pun. Berkasnya ada di `docs/mockup/aset/ref/`:
  - Menu: `menu-lahan` (ikat padi), `menu-penyakit` (daun), `menu-pantau` (papan klip ungu), `menu-statistik` (tiga batang). Masing-masing lingkaran 46 dp dengan latar pucat bawaan gambar. "Lainnya" adalah lingkaran krem `#F6F5EE` berisi ikon Material `more_horiz`.
  - Avatar: petani bercaping kerucut di lingkaran ungu muda (`avatar.png`), 44 dp di header dan 52 dp di Profil.
  - Tile cuaca: `tile-hujan` (payung) dan `tile-angin` (daun) 22 dp.
  - **Penting untuk aplikasi:** potongan ini hanya berukuran sekitar 46 px asli, sehingga akan buram di layar HP (46 dp × 3 = 138 px). Sebelum implementasi, ikon harus dibuat ulang dalam resolusi tinggi dengan gaya yang sama, atau diekspor ulang dari sumber asli gambar referensi.
- **Ikon cuaca dan ilustrasi lain:** Microsoft Fluent Emoji 3D (MIT, `docs/mockup/aset/fluent/`). Kartu cuaca memakai awan-matahari 76 dp; gambar ini memang sama dengan referensi. Set ini juga dipakai di layar Cuaca, butir checklist (tunas, tetes air) dan keadaan kosong. Aturannya: ikon selalu ditemani label teks dan disimpan sebagai PNG paling besar 128 px.
- **Lordicon:** tidak dipakai untuk saat ini. Alasannya:
  - File ikon hanya bisa diambil setelah login.
  - Lisensi gratisnya mewajibkan atribusi dan melarang modifikasi.
  - Ikonnya berupa animasi Lottie, padahal Lottie dilarang di bagian 7 demi HP kelas bawah.
  Bila tetap diinginkan, Lordicon paling cocok untuk satu atau dua momen sekali-putar, misalnya "Hasil tersimpan". Itu pun butuh keputusan untuk melonggarkan larangan Lottie.
- **Foto beranda (Unsplash):** semua foto disimpan di `docs/mockup/aset/foto/`, dan sumbernya dicatat di bagian 10.
  - **Header:** pemandangan sawah berundak dengan pohon kelapa, gubuk dan gunung di Penebel, Bali (`header-sawah.webp`). Di aplikasi: WebP 1080 × 720, paling besar 120 KB.
  - Tampilan bersih seperti referensi: di atas foto ada lapisan putih 78% → 45% → 0% dari atas ke bawah, sehingga logo, sapaan dan status bar tetap memakai teks gelap.
  - Bila foto gagal dimuat, header memakai gradasi `langitAtas` → `langitBawah`.
- **Thumbnail pemantauan berjalan:** memakai foto daun yang dipotret petani sendiri. Di mockup diwakili foto daun blas berlisensi domain publik.
- **Foto lahan:** opsional (PRD P02). Di mockup diwakili foto Unsplash (`lahan-sawah-lor.webp` untuk padi rapat dan `lahan-sawah-kidul.webp` untuk bibit muda di sawah tergenang). Lahan tanpa foto menampilkan ilustrasi `padi.png` di atas wadah hijau.
- **Foto daun petani:** selalu ditampilkan utuh pada pratinjau dan hasil. Di daftar riwayat dipotong persegi 64 dp. Petani bisa mengetuk foto untuk melihat ukuran penuh.
- **Gambar referensi panduan:** paling banyak 3 per kondisi. Ditampilkan sebagai galeri geser dengan rasio 4:3.

---

## 4. Komponen

Setiap komponen di bawah dipakai di semua layar dengan bentuk yang sama. Membuat variasi baru di satu layar dilarang.

| Komponen | Aturan |
|---|---|
| **Tombol utama** (FilledButton) | Pil, tinggi 56 dp, warna `primer`, label `teks.tombol`. Paling banyak satu per layar |
| **Tombol di atas foto** | Pil putih 94% dengan teks `tinta`, tinggi 56 dp. Hanya di layar kamera dan pratinjau |
| **Tombol kedua** (OutlinedButton) | Pil, tinggi 56 dp, garis `garis` 1,5 dp, teks `tinta` |
| **Tombol teks** (TextButton) | Teks `primer`, area sentuh 48 dp. Untuk "Lihat semua", "Lihat sumber" dan "Ubah" |
| **Tombol kamera** | Lingkaran 64 dp berwarna `tintaPekat` dengan ikon `photo_camera` putih. Berada di tengah navigasi bawah, menonjol 20 dp ke atas. Label TalkBack: "Periksa daun" |
| **Rana kamera** | Lingkaran putih 72 dp dengan cincin putih 4 dp |
| **Kartu lahan** | Thumbnail 104 × 80 dp (`radius.sedang`), nama lahan (`judulKartu`), chip varietas (hijau), chip luas (biru), "Hari ke-45" (`isiKecil`) |
| **Kartu cuaca** | Putih 94% di atas foto. Baris lokasi berupa chip dengan ikon pin, suhu `angkaBesar`, tanggal, chip kondisi dan kelembapan, ilustrasi 64 dp di kanan, serta atribusi `mikro` di bawah. Di bawahnya ada dua tile (Curah hujan, Angin) dengan angka 26 sp tebal |
| **Chip** | Tinggi 28 dp, `radius.kecil`, label `teks.chip`. Hanya untuk informasi, tidak bisa diketuk. Chip yang bisa diketuk adalah FilterChip M3 setinggi 40 dp dengan area sentuh 48 dp |
| **Chip kondisi** | Wadah dan teks sesuai warna kondisi, dengan titik 8 dp di depan nama kondisi |
| **Tile angka** | Warna `kartuTegas`, `radius.sedang`, ikon 3D 24 dp dan label `chip` di atas, angka 26–34 sp di bawah. Tiga tile per baris. Jika teks diperbesar, tile berpindah ke satu kolom |
| **Langkah bernomor** | Nomor dalam lingkaran 28 dp `wadahPrimer`, judul langkah `judulKartu`, isi `isi`, lalu tautan "Sumber: [judul singkat]" |
| **Butir centang** (pemantauan) | Kartu `kartu`, judul langkah di kiri, kotak centang 24 dp di kanan dengan area sentuh 48 dp, seperti referensi. Saat dicentang, kotak terisi `primer` dan baris "Dikerjakan 16 Des" muncul. Judul tidak dicoret agar tetap terbaca |
| **Banner status** | Bidang penuh lebar dengan ikon, satu kalimat dan satu aksi. Jenis: offline (`kartuTegas`), peringatan mutu (amber), sinkronisasi tertunda (biru). Tidak memakai garis tebal di satu sisi |
| **Bottom sheet** | Sudut atas 28 dp dengan pegangan. Dipakai untuk panduan foto, sumber, pilih lahan dan filter. Bisa ditutup dengan geser, tombol "Tutup" dan tombol Kembali |
| **Dialog** | Hanya untuk keputusan atas data: hapus, ganti data saat pulihkan, peringatan privasi ZIP dan keluar dari admin. Tombol berbahaya diberi teks yang menyebut akibatnya ("Ganti dan Pulihkan") |
| **Snackbar** | Untuk hasil singkat ("Hasil tersimpan", "Panduan diperbarui"). Bisa membawa aksi ("Lihat") |
| **Bidang input** | Label menetap di atas bidang, isi 17 sp, galat tepat di bawah bidang, dan bidang opsional ditandai "(opsional)" |
| **Keadaan kosong** | Ilustrasi 3D 64 dp, satu judul, satu kalimat dan satu tombol |
| **Skeleton** | Hanya untuk daftar yang belum siap setelah 300 ms. Mengikuti bentuk kartu akhir |
| **Bilah atas** | Layar turunan memakai tombol kembali bulat putih 40 dp (area sentuh 48 dp) di atas foto, atau bilah atas M3 kecil di layar tanpa foto |
| **Navigasi bawah** | Lima slot: Beranda, Lahan, [kamera], Riwayat, Profil. Label selalu tampil, tinggi 72 dp |

---

## 5. Peta layar dan navigasi

```
Splash sistem Android (selama aplikasi dimuat)
Mode petani (aplikasi langsung dibuka di sini)
├─ S00 Sambutan (hanya instalasi pertama, bisa dilewati)
├─ Navigasi bawah
│  ├─ S01 Beranda
│  │   ├─ S14 Cuaca (kartu cuaca, atau menu Lainnya)
│  │   ├─ S15 Info penyakit → S16 Detail penyakit → lembar Sumber
│  │   ├─ S11 Daftar pemantauan → S10 Detail pemantauan
│  │   └─ S13 Statistik
│  ├─ S17 Lahan → S18 Detail lahan, S19 Form lahan
│  ├─ [Kamera] S02 Kamera → lembar S03 Panduan foto
│  │            → S04 Pratinjau → S05 Hasil
│  │                              (Daun sehat / Belum dikenali / Gagal)
│  │                              → S10 Pemantauan
│  ├─ S12 Riwayat → S05 Hasil tersimpan
│  └─ S20 Profil & pengaturan
│        ├─ Ukuran teks, suara, Perbarui konten
│        ├─ S21 Cadangkan data, S22 Pulihkan data
│        └─ S23 Tentang aplikasi (nomor versi diketuk 5 kali)
└─ Mode admin
   ├─ A01 Masuk admin
   ├─ A02 Dasbor admin
   ├─ A03 Editor panduan → A04 Pratinjau & publikasi
   └─ A05 Riwayat versi & aktivitas
```

Aturan navigasi:
- Tombol Kembali Android dan predictive back selalu berfungsi.
- Kembali dari S05 Hasil yang belum disimpan menampilkan dialog "Buang hasil ini?".
- Setelah Keluar dari admin, tumpukan halaman admin dihapus dan Kembali tidak bisa membuka dasbor (PRD 2, BB06).
- Navigasi bawah hanya tampil di lima layar akar.
- Dari tombol kamera, petani mencapai hasil dalam tiga ketukan: rana, "Ya, periksa daun padi ini", hasil tampil.

---

## 6. Rincian layar

Data pada mockup adalah data contoh: Sawah Lor, Sawah Kidul, skor 92% dan seterusnya. Data itu bukan hasil uji.

### Splash (layar pembuka sistem)
- Memakai SplashScreen bawaan Android 12 ke atas, diatur langsung di folder `android/` tanpa paket tambahan. Android 8–11 (minSdk 26) memakai `launch_background.xml` berisi logo diam di latar putih.
- Isi: latar putih, logo SIPADI (daun dalam bingkai pindai) di tengah, dan wordmark "SI**PADI**" sebagai gambar branding di bawah. Aturan Android: ikon 240 dp dengan area aman berbentuk lingkaran 160 dp, jadi kotak logo harus muat di dalam lingkaran itu.
- **Animasi logo saat aplikasi dibuka (atas permintaan pengguna):** total 1000 ms, berjalan sekali.

  | Waktu | Gerakan | Kurva |
  |---|---|---|
  | 0–260 ms | Kotak hijau muncul dari skala 82% ke 100% sambil memudar masuk | emphasizedDecelerate |
  | 120–420 ms | Empat sudut bingkai merapat 7 dp dari luar | emphasizedDecelerate |
  | 260–560 ms | Batang padi tergambar dari bawah ke atas | standard |
  | 420–680 ms | Daun membuka dari pangkalnya (skala 30% → 100%) | emphasizedDecelerate |
  | 525–885 ms | Delapan bulir muncul berurutan, selang 45 ms | emphasizedDecelerate |
  | 700–1000 ms | Satu garis mint menyapu dari atas ke bawah bingkai, lalu hilang | emphasizedAccelerate |
  | 600–900 ms | Wordmark "SIPADI" di bawah naik 6 dp sambil memudar masuk | standard |

- **Implementasi:** animasi dibuat sebagai `AnimatedVectorDrawable` dan dipasang lewat `windowSplashScreenAnimatedIcon` dengan `windowSplashScreenAnimationDuration` 1000 di `values-v31/styles.xml`. Paket `flutter_native_splash` hanya mendukung ikon diam, jadi berkas animasi ini dipasang manual di folder `android/`. Android 11 ke bawah menampilkan logo diam.
  - **Catatan implementasi (16 Des 2026):** semua drawable logo dibuat oleh `tool/buat_drawable_logo.py` dari data `logo-sipadi.svg`. Wordmark "SIPADI" dipasang sebagai `windowSplashScreenBrandingImage`. Gambar branding Android 12 tidak bisa dianimasikan, jadi gerakan wordmark (600–900 ms) tidak ada di aplikasi: wordmark langsung tampil. Setiap bulir muncul selama 160 ms agar bulir terakhir selesai tepat di 1000 ms.
- **Tetap ringan:** animasi berjalan di sistem sebelum Flutter siap, jadi tidak menambah waktu tunggu. Tidak ada timer tambahan, tidak ada layar splash kedua di Flutter, dan tidak memakai Lottie. Bila aplikasi sudah siap sebelum 1000 ms, splash boleh langsung berganti.
- **Kurangi gerakan:** bila skala animasi di pengaturan pengembang atau aksesibilitas dimatikan, sistem langsung menampilkan logo akhir tanpa animasi.
- **Mockup:** layar Splash memutar animasi yang sama dan punya tombol "Putar ulang animasi".
- Setelah splash selesai, aplikasi membuka S00 bila baru diinstal, atau S01 bila sudah pernah dibuka. Pergantiannya berupa crossfade bawaan sistem.

### S00 Sambutan (instalasi pertama)
- Isi: header foto sawah, logo SIPADI, satu kalimat "Periksa daun padi langsung dari HP, tetap bisa tanpa internet.", bidang "Nama panggilan (opsional)", tombol utama "Mulai", dan tombol teks "Lewati".
- Izin lokasi dan lahan tidak ditanyakan di sini. Izin lokasi diminta saat cuaca dibuka; lahan ditawarkan lewat keadaan kosong di beranda (PRD P01).

### S01 Beranda
Urutan dari atas:
Posisi berikut diukur dari gambar referensi. Layar referensi lebarnya 366 px, hampir sama dengan layar acuan 360 × 760 dp, sehingga angkanya bisa dipakai langsung. Semua posisi tetap; tidak ada elemen yang keluar dari wadahnya atau menumpuk elemen lain.

| Elemen | Posisi atas (dp) | Ukuran | Catatan |
|---|---|---|---|
| Header foto | 0 | tinggi 360 (47%, di bawah setengah layar) | Tepi bawah lurus tanpa sudut membulat, seperti referensi |
| Logo SIPADI | 24 | ikon 30, teks 22 sp | Di tengah |
| Avatar dan sapaan | 72 | avatar 44, tinggi baris 46 | Kiri. Penanda "Offline" di kanan bila perlu |
| Kartu cuaca | 126 | margin 16, tinggi 122, sudut 14 | Putih 86%, bayangan tipis |
| Dua tile cuaca | 258 | masing-masing 160 × 86, jarak 8 | Berada penuh di dalam header, 16 dp dari tepi bawahnya |
| Judul "Menu utama" | 376 | 20 sp tebal | — |
| Ikon menu | 410 | lingkaran 46, label 13,5 sp | Lima kolom sama lebar |
| Kartu lahan 1 dan 2 | 490 dan 602 | tinggi 100, jarak 12, foto 136 × 76 | Kartu kedua sebagian tertutup navigasi, seperti referensi |
| Navigasi bawah | 674 | tinggi 86 | Tombol kamera hitam 64 menonjol ke atas |

1. **Kartu cuaca:**
   - Chip lokasi abu-abu tanpa garis.
   - "27°C" 31 sp tebal, garis tegak, lalu tanggal.
   - Chip "Berawan" dan "Kelembapan 78%" abu-abu.
   - Ilustrasi awan-matahari 76 dp di kanan.
   - "WeatherAPI.com" 10 sp di pojok kanan atas. Teks ini wajib menurut PRD; di referensi tidak ada.
   - Kartu diketuk membuka S14.
   - Tanpa lokasi atau offline: kartu berisi "Lihat cuaca di sawah Anda" dengan tombol "Pilih wilayah". Tile cuaca disembunyikan, dan header dipendekkan menjadi 280 dp.
   - Data kedaluwarsa: kartu diganti satu baris "Cuaca belum tersedia".
2. **Dua tile cuaca:** label dengan ikon kecil di atas, lalu angka 25 sp tebal di bawah.
3. **Menu utama:** Lahan, Penyakit, Pantau, Statistik dan Lainnya.
   - Lahan membuka S17, Penyakit S15, Pantau S11 dan Statistik S13.
   - Lainnya membuka lembar bawah berisi Cuaca (S14), Panduan foto (S03) dan Tentang aplikasi (S23).
4. **Kartu lahan** langsung di bawah menu, tanpa judul, sama seperti referensi. Isinya foto, nama, chip varietas dan luas, serta umur tanaman (PRD P02). Jika belum ada lahan: kartu "Daftarkan sawah Anda" dan tombol "Tambah lahan".
5. **Pemantauan berjalan** (hanya bila ada, di bawah kartu lahan): kartu dengan thumbnail daun, chip kondisi, nama lahan, "2 dari 4 langkah dikerjakan" dan "Periksa ulang: Kamis 07.00". Ini bukan persentase progres, yang dilarang PRD.
6. **Navigasi bawah** dengan tombol kamera.

### S02 Kamera
- Pratinjau kamera layar penuh.
- Bingkai sudut hijau `bingkai` di tengah dengan rasio 3:4.
- Tombol kembali di kiri atas. Pilih lahan di kanan atas berupa chip putih "Lahan: Sawah Lor ▾", opsional.
- Kartu putih melayang di atas rana: "Pastikan satu daun padi terlihat jelas dan memenuhi bingkai."
- Baris bawah: Galeri di kiri (ikon dan label), rana di tengah, "Panduan" di kanan.
- **Izin kamera ditolak:** layar berganti menjadi keadaan kosong "Izin kamera ditolak" dengan tombol utama "Pilih dari galeri" dan tombol teks "Buka pengaturan" (PRD 5.3).

### S03 Panduan foto (bottom sheet)
Tiga butir dengan ilustrasi:
1. "Pilih satu daun."
2. "Pastikan bagian bercak terlihat."
3. "Tahan HP sampai foto tajam, hindari bayangan."

Ditutup dengan tombol "Mengerti".

### S04 Pratinjau dan konfirmasi
- Foto layar penuh.
- **Banner mutu** di atas, bila ada masalah: "Foto agak gelap. Cari tempat lebih terang." disertai aksi "Ambil ulang". Banner hanya memperingatkan, tidak memblokir (PRD 3.1).
- **Kartu melayang:** thumbnail lahan (jika dipilih), nama lahan, dan teks "Pastikan satu daun padi terlihat jelas dan memenuhi bingkai."
- **Dua tombol bawah:**
  - "Ganti foto" (tombol putih bergaris).
  - "Ya, periksa daun padi ini" (tombol utama hijau).
- **Saat memeriksa:**
  - Label tombol berubah menjadi "Memeriksa daun…" dengan spinner kecil.
  - Kedua tombol nonaktif untuk mencegah ketukan ganda.
  - Bingkai sudut berdenyut pelan.
  - Foto tetap di tempat, dan tidak ada progres buatan.
- **Foto rusak atau kosong:** dialog "Foto tidak terbaca atau kosong. Ambil foto lain." dengan tombol "Ambil foto lain".

### S05 Hasil (penyakit dikenali)
- **Kepala:** foto daun yang diperiksa, tinggi 300 dp, dengan tombol kembali dan "Perbesar foto".
- **Kartu hasil** naik menutupi 24 dp bagian bawah foto:
  - Chip kondisi.
  - Nama kondisi "Blas daun" (`judulLayar`).
  - Chip lahan dan waktu "15 Des 2026, 08.00".
- **Peringatan tetap** dalam satu baris `isiKecil` dengan ikon info: "Ini dugaan dari foto, bukan diagnosis pasti. Pemeriksaan hanya untuk daun padi."
- **Hasil pemeriksaan:** tiga tile, yaitu Skor model 92%, Lahan Sawah Lor (IR64), dan Umur tanaman Hari ke-45. Di bawah tile tertulis "Skor menunjukkan keyakinan model terhadap foto ini, bukan tingkat keparahan."
- **Penanganan:**
  - Judul bagian dengan tombol "Dengarkan" (ikon speaker dan label) di kanan.
  - Langkah bernomor dengan tautan sumber.
- **Bagian yang bisa dibuka-tutup:**
  - Gejala.
  - Kemungkinan penyebab. Khusus Hawar Daun ditambah catatan "Penyebab perlu dipastikan di lapangan".
  - Pencegahan.
  - Kapan minta bantuan penyuluh.
  - Pengendalian kimia, hanya bila admin mengisinya. Ditampilkan terpisah dengan sumber resmi, dan tidak masuk daftar centang.
- **Galeri** contoh gambar kondisi, paling banyak 3.
- **"Panduan versi 3 · diperbarui 10 Des 2026"** dalam `mikro`.
- **Bilah aksi bawah (sebelum disimpan):** "Foto ulang" (tombol kedua) dan "Simpan hasil" (tombol utama).
- **Bilah aksi bawah (sesudah disimpan):** snackbar "Hasil tersimpan" muncul, lalu bilah berganti menjadi "Mulai pemantauan" (tombol utama) dan "Selesai" (tombol teks).
- **Simpan gagal:** pratinjau tetap tampil dan snackbar "Gagal menyimpan. Coba lagi." disertai aksi "Coba lagi".

### S06 Hasil daun sehat
- Struktur sama dengan S05, dengan chip hijau "Daun sehat".
- Bagian Penanganan diganti "Pemeliharaan", yang memuat ciri daun sehat, pemeliharaan dan pencegahan.
- Bagian penyebab dan pengendalian kimia disembunyikan (PRD 3.2).

### S07 Belum dapat dikenali (skor di bawah ambang)
- Foto tetap di atas. Kartu menggunakan warna "Belum dikenali" dengan ilustrasi kaca pembesar.
- Judul: "Gambar belum dapat dikenali".
- Isi: "Coba foto ulang satu daun padi dengan lebih jelas."
- Tiga tips singkat.
- Satu tombol utama: "Foto ulang".
- Tidak menampilkan skor besar, rekomendasi, maupun tombol simpan.
- Tidak menyatakan "bukan daun padi" (PRD 3.1).

### S08 Model gagal berjalan
- Kartu galat: "Pemeriksaan gagal dijalankan. Coba lagi."
- Tombol utama "Coba lagi" dan tombol kedua "Ganti foto".
- Pesan ini dibedakan dari skor rendah (PRD 5.3).

### S10 Detail pemantauan
- **Kepala ringkas:** thumbnail foto awal, chip kondisi, nama lahan, "Dimulai 15 Des".
- **Pengingat:** kartu dengan ikon kalender, "Periksa ulang Kamis, 18 Des 07.00" dan tombol teks "Ubah". Jika izin notifikasi ditolak, tampil banner "Notifikasi tidak diizinkan. Anda tetap bisa memeriksa ulang manual." dengan aksi "Izinkan".
- **Langkah penanganan:** butir centang persis seperti referensi.
- **Timeline:** garis vertikal di kiri dengan entri berurutan waktu.
  - Pemeriksaan: thumbnail 64 dp, kondisi, skor dan waktu.
  - Catatan: teks dalam tanda kutip.
  - Semua foto bisa dibuka.
- **Bilah bawah:** "Periksa ulang" (tombol utama) dan "Tulis catatan" (tombol kedua).
- **Menu ⋮:** Hapus rangkaian. Dialog konfirmasinya menyebut jumlah foto: "Hapus rangkaian ini beserta 3 foto?"

### S11 Daftar pemantauan
- Kartu per rangkaian yang aktif, diurutkan dari pengingat terdekat.
- Keadaan kosong: "Belum ada pemantauan. Mulai dari hasil yang sudah disimpan."

### S12 Riwayat
- **Bilah atas:** judul "Riwayat", ikon cari dan menu "Ekspor PDF".
- **Baris FilterChip:** Tanggal, Kondisi, Lahan. Masing-masing membuka bottom sheet pilihan.
- **Daftar** dikelompokkan per tanggal ("Hari ini", "Kemarin", "12 Des 2026"). Isi butir: thumbnail 64 dp, chip kondisi, nama lahan dan jam, skor di kanan.
- **Keadaan kosong:** "Belum ada pemeriksaan tersimpan" dengan tombol utama "Periksa daun".
- **Hasil saring kosong:** "Tidak ada hasil untuk saringan ini" dengan tombol teks "Hapus saringan".

### S13 Statistik
- **Saringan:** periode (7 hari, 30 hari, semua) dan lahan.
- **Angka utama:** "24 pemeriksaan tersimpan".
- **Distribusi kondisi:** bilah horizontal untuk empat kondisi dengan nama dan jumlah tertulis, misalnya "Blas daun · 9".
- **Daftar per lahan.**
- **Catatan tetap:** "Angka ini menghitung pemeriksaan yang disimpan, bukan luas sawah yang terserang." (PRD P08).

### S14 Cuaca
- **Kondisi kini:** suhu besar, kondisi, kelembapan, curah hujan dan angin.
- **Prakiraan 3 hari:** tiga baris berisi hari, ilustrasi, suhu maksimum dan minimum, serta peluang hujan.
- **Lokasi:** "Kec. Sukamaju · dari GPS" disertai tombol "Ganti wilayah".
- **Atribusi:** "Data cuaca dari WeatherAPI.com · diperbarui 08.30".
- **Keadaan:** lokasi ditolak (pilih wilayah manual), offline (data berlaku dengan jam), dan kuota habis ("Cuaca belum tersedia. Pemeriksaan daun tetap bisa dipakai.").

### S15 Info penyakit
- Kisi 2 × 2 berisi empat kartu: foto referensi pertama, nama kondisi dan satu ciri pembeda. Contoh: "Bercak lonjong dengan tepi cokelat".
- Di atas kisi ada baris "Panduan diperbarui 10 Des 2026".

### S16 Detail penyakit
- Galeri gambar referensi (paling banyak 3) dengan indikator titik.
- Nama kondisi dan tombol "Dengarkan".
- Bagian: deskripsi, gejala, penyebab, penanganan, pencegahan, dan pengendalian kimia (hanya bila diisi).
- **Sumber:** daftar berisi judul, penulis atau lembaga dan tahun, dengan tombol "Buka tautan" yang nonaktif saat offline dan berketerangan "Perlu internet untuk membuka tautan". Identitas sumber tetap terbaca saat offline.

### S17 Lahan
- Daftar kartu lahan dengan tombol FAB biasa "Tambah lahan" di kanan bawah. Layar ini memakai bilah atas, bukan navigasi kamera menonjol.
- Keadaan kosong: "Belum ada lahan."

### S18 Detail lahan
- Foto atau ilustrasi lahan, nama, chip varietas dan luas, "Ditanam 1 Nov 2026 · Hari ke-45", dan catatan.
- Daftar rangkaian pemeriksaan di lahan ini.
- Menu: Ubah, Hapus. Dialog hapus: "Riwayat pemeriksaan tetap disimpan."

### S19 Form lahan
- "Nama lahan" wajib.
- Opsional: Foto, Lokasi ("Pakai lokasi sekarang"), Luas (angka dengan satuan m² atau ha, disimpan dalam m²), Varietas (saran IR64, Ciherang, Inpari 32 dan isian bebas), Tanggal tanam (date picker) dan Catatan.
- Tombol utama "Simpan lahan" menempel di bawah dan tetap terjangkau saat keyboard muncul.

### S20 Profil dan pengaturan
- **Kartu profil:** avatar, nama panggilan, tombol "Ubah".
- **Grup "Tampilan":** Ukuran teks (tiga pilihan dengan pratinjau kalimat contoh).
- **Grup "Suara":** Kecepatan bicara dan tombol "Coba suara". Jika suara lokal belum tersedia: "Suara bahasa Indonesia belum terpasang. Teks tetap bisa dibaca."
- **Grup "Panduan":**
  - "Perbarui konten" disertai status "Terakhir berhasil: 15 Des 08.10".
  - Jika ada pembaruan tertunda: "1 panduan menunggu unduhan".
- **Grup "Data":**
  - "Cadangkan data" dengan keterangan "Terakhir: 10 Des 2026 · 4,2 MB".
  - "Pulihkan data".
- **Grup "Tentang":** Tentang aplikasi.

### S21 Cadangkan data
- Dialog privasi dengan teks PRD 5.2 apa adanya. Tombol: "Batal" dan "Lanjutkan".
- Lalu pemilih lokasi berkas sistem.
- Selesai: kartu ringkasan berisi waktu, ukuran dan jumlah pemeriksaan, plus saran menyimpan salinan di luar HP.

### S22 Pulihkan data
Urutan:
1. Petani memilih berkas.
2. Layar memeriksa cadangan, dengan langkah tertulis.
3. Ringkasan perbandingan: "Cadangan 10 Des 2026: 2 lahan, 12 pemeriksaan, 12 foto" berhadapan dengan "HP ini sekarang: 14 pemeriksaan".
4. Dialog dengan teks PRD apa adanya. Tombol: "Batal" dan "Ganti dan Pulihkan". Tombol kedua berwarna `galat`.

Jika berhasil, tampil ringkasan. Jika gagal: "Data lama tetap aman."

### S23 Tentang aplikasi
- Logo, "SIPADI versi 1.0.0 (model 4063fa01)", judul TA, dan atribusi (Fluent Emoji MIT, WeatherAPI.com, font OFL).
- Nomor versi bisa diketuk:
  - Tidak ada umpan balik sampai ketukan ketiga.
  - Ketukan ke-3 dan ke-4 menampilkan snackbar "2 ketukan lagi" (pola Android).
  - Ketukan ke-5 membuka A01 atau A02.

### A01 Masuk admin
- Latar `latar`, kartu putih.
- Bilah atas: chip "Mode admin" berwarna `tintaPekat` dengan teks putih. Chip ini menjadi penanda tetap di semua layar admin.
- Bidang: Email, Kata sandi (dengan tombol tampil/sembunyi), tautan "Lupa kata sandi", tombol utama "Masuk".
- **Keadaan:**
  - Sedang masuk: spinner pada tombol.
  - Email atau sandi salah: galat di bawah bidang sandi.
  - Akun tanpa hak admin: kartu galat "Akun ini tidak memiliki akses admin."
  - Server tidak terjangkau: "Belum bisa memeriksa akses. Coba lagi." dengan tombol "Coba lagi".

### A02 Dasbor admin
- Empat baris kondisi. Isi tiap baris: thumbnail gambar pertama, nama, status ("Terbit v3 · 10 Des" atau chip "Draf belum terbit"), lalu panah.
- **Kartu aktivitas terakhir:** 3 entri dan tautan "Lihat semua".
- **Menu akun:** email admin, "Ubah profil", "Keluar". Diikuti pengingat "Pilih Keluar sebelum meminjamkan HP".

### A03 Editor panduan
- Nama kondisi tetap, tidak bisa diubah.
- Bagian yang bisa dibuka-tutup: Deskripsi, Gejala atau Ciri sehat, Kemungkinan penyebab, Langkah penanganan, Pencegahan, Pengendalian lanjutan, Pengendalian kimia (opsional), Gambar (3 slot) dan Sumber.
- **Langkah penanganan:** daftar yang bisa diurutkan dengan pegangan geser. Setiap langkah memuat judul, isi dan pilihan sumber. Ada tombol "Tambah langkah". Urutan juga bisa diubah dengan tombol naik/turun agar ramah TalkBack.
- **Gambar:** tiga slot. Slot kosong bertanda "+ Tambah gambar". Jika tiga slot sudah penuh, mengetuk tambah membuka pilihan "Ganti gambar yang mana?".
- **Validasi:** bagian yang kurang ditandai merah di judulnya, disertai ringkasan "2 bagian perlu dilengkapi" di atas.
- **Bilah bawah:** "Simpan draf" (tombol kedua) dan "Pratinjau" (tombol utama).

### A04 Pratinjau dan publikasi
- Tampilan persis seperti S16 yang dilihat petani, di dalam bingkai berlabel "Pratinjau untuk petani".
- Ringkasan perubahan: "Diubah: Deskripsi, 1 gambar, Langkah 2."
- **Tombol:** "Kembali mengedit" dan "Publikasikan".
- **Proses publikasi:** langkah tertulis "Mengunggah gambar 1/2 → Memeriksa akses → Menerbitkan".
- **Gagal:** pesan sesuai penyebab dengan tombol "Coba lagi". Draf tetap tersimpan.
- **Berhasil:** "Versi 4 terbit · 15 Des 08.40".

### A05 Riwayat versi dan aktivitas
- **Tab "Versi":** daftar versi per kondisi. Tiap butir punya aksi "Pratinjau" dan "Pulihkan". Pulihkan selalu membuat versi baru dan disertai dialog penjelasannya.
- **Tab "Aktivitas":** log hanya-baca berisi waktu, admin, tindakan, kondisi dan versi.

---

## 7. Animasi

Prinsip: gerak menjelaskan keadaan dan kesinambungan, bukan hiasan. Hanya ada satu momen khas. Semua animasi harus lancar di HP RAM 2 GB.

### 7.1. Token gerak

| Token | Durasi | Kurva Flutter | Dipakai untuk |
|---|---|---|---|
| `gerak.sentuh` | 100 ms | `Curves.easeOut` | Tekan tombol, centang |
| `gerak.pendek` | 200 ms | `Easing.standard` | Ganti keadaan, chip, crossfade angka |
| `gerak.sedang` | 300 ms | `Easing.emphasizedDecelerate` | Masuk kartu, buka bagian, sheet naik |
| `gerak.panjang` | 400 ms | `Easing.emphasizedDecelerate` | Foto ke hasil (momen khas) |
| `gerak.keluar` | 150 ms | `Easing.emphasizedAccelerate` | Semua animasi keluar. Keluar selalu lebih cepat dari masuk |

### 7.2. Momen khas: foto menjadi hasil

1. **Pratinjau → memeriksa.** Bingkai sudut berdenyut (opasitas 0,6 ↔ 1, 1,2 detik, linear) hanya selama inferensi berjalan. Label tombol berganti dengan crossfade 200 ms.
2. **Memeriksa → hasil.** Foto berpindah dengan `Hero` dari pratinjau layar penuh ke kepala hasil setinggi 300 dp selama 400 ms. Bersamaan dengan itu, kartu hasil naik 32 dp dan memudar masuk selama 300 ms dengan jeda 100 ms. Chip kondisi mengisi warnanya selama 200 ms setelah kartu tiba.
3. Bagian lain langsung tampil tanpa animasi berurutan.

### 7.3. Gerak lain

| Peristiwa | Perilaku |
|---|---|
| Pindah tab navigasi bawah | Fade-through 200 ms, tanpa geser |
| Buka layar turunan | Transisi halaman Android bawaan Flutter dengan predictive back aktif (`PredictiveBackPageTransitionsBuilder`). Nama builder dicek ulang di versi Flutter proyek |
| Rana kamera | Kilat putih opasitas 0 → 0,6 → 0 selama 120 ms, ditambah getar ringan (`HapticFeedback.lightImpact`) |
| Centang langkah | Kotak terisi dengan skala 0,9 → 1 selama 100 ms, ditambah getar ringan. Baris "Dikerjakan" memudar masuk 200 ms |
| Simpan hasil berhasil | Snackbar naik, lalu bilah aksi bertukar dengan crossfade 200 ms |
| Bottom sheet, dialog, snackbar | Bawaan Material 3 |
| Perbarui cuaca atau panduan | Angka berganti dengan crossfade 200 ms. Tidak ada pemutar layar penuh |
| Bagian buka-tutup | `AnimatedSize` 300 ms dan ikon panah berputar 180° |
| Daftar dimuat lama (> 300 ms) | Skeleton dengan denyut opasitas 1,2 detik. Berhenti begitu data tersedia |
| TTS sedang berbicara | Tombol "Dengarkan" berganti menjadi "Hentikan" dengan ikon gelombang statis. Tidak ada animasi gelombang berulang |

### 7.4. Batasan untuk HP kelas bawah

- Tanpa `BackdropFilter`, Lottie, Rive, paralaks atau shader.
- Animasi berulang hanya dua: denyut bingkai saat memeriksa dan skeleton. Keduanya berhenti saat selesai atau saat layar tidak terlihat.
- Bungkus bagian yang beranimasi dengan `RepaintBoundary`.
- Hanya animasikan opasitas dan transformasi, kecuali `AnimatedSize` pada bagian buka-tutup.
- Dekode gambar sesuai ukuran tampil (`cacheWidth`/`ResizeImage`). Foto header memakai WebP.
- Pratinjau kamera memakai resolusi `ResolutionPreset.high`, bukan `max`.

### 7.5. Kurangi gerakan

Jika `MediaQuery.disableAnimations` bernilai benar (pengaturan "Hapus animasi" Android):
- Semua perpindahan dan skala menjadi seketika.
- Crossfade dipertahankan 100 ms agar perubahan keadaan tetap terlihat.
- Denyut bingkai dan skeleton menjadi statis dengan teks "Memeriksa daun…" atau "Memuat…".
- Getar tetap berjalan karena itu umpan balik, bukan gerak.

### 7.6. Yang dilarang

- Garis laser atau pindai bergerak di layar kamera atau saat memeriksa, karena terkesan sebagai progres palsu. Pengecualiannya hanya satu sapuan garis pada animasi logo splash.
- Persen progres buatan.
- Durasi loading minimum.
- Konfeti, efek memantul, dan animasi kenyal.
- Kartu muncul berurutan di setiap layar. Kemunculan bulir berurutan di animasi logo splash adalah satu-satunya pengecualian.
- Animasi pembuka yang menahan petani lebih lama, misalnya layar intro, timer, atau Lottie. Animasi ikon splash bawaan sistem selama 1 detik (bagian 6, Splash) diizinkan.

---

## 8. Aturan konsistensi

**Bahasa dan teks**
- Pakai kata yang sama untuk hal yang sama:

  | Pakai | Jangan pakai |
  |---|---|
  | periksa | deteksi, scan |
  | hasil | prediksi, output |
  | Skor model | akurasi, persen kepastian |
  | Pemantauan | tracking |
  | Periksa ulang | — |
  | Lahan | kebun, petak |
  | Panduan | konten |

  Kata "konten" hanya dipakai di layar admin.
- Nama kondisi selalu persis: **Bercak cokelat, Blas daun, Hawar Daun, Daun sehat**.
- Tombol berbentuk kata kerja + benda: "Simpan hasil", "Tambah lahan", "Foto ulang". Jangan "OK" atau "Ya" saja, kecuali "Ya, periksa daun padi ini" yang berasal dari PRD.
- Pesan galat terdiri dari dua bagian: masalahnya, lalu jalan keluarnya. Contoh: "Foto tidak terbaca. Ambil foto lain."
- Sapa petani dengan netral. Hindari "Pak" atau "Bu" yang mengandaikan jenis kelamin.

**Format**
- Tanggal: "15 Des 2026". Di daftar riwayat ditambah "Hari ini" dan "Kemarin".
- Jam: "08.00" (titik, 24 jam, zona waktu HP).
- Skor dibulatkan saat tampil tanpa desimal ("92%"). Angka mentah tetap disimpan (PRD 11).
- Luas: "3.000 m²" di bawah 1 ha, "1,2 ha" mulai 1 ha. Pemisah ribuan titik, desimal koma.
- Suhu "27°C", curah hujan "5,1 mm", angin "8 km/j".

**Tata letak**
- Satu tombol utama per layar.
- Tombol utama berada di bawah, dalam jangkauan ibu jari.
- Header foto hanya di empat layar: Beranda, Kamera, Pratinjau dan Hasil. Layar lain memakai latar putih atau `latar` dengan bilah atas.
- Kartu tidak boleh berada di dalam kartu.
- Setiap layar yang memuat data punya empat keadaan yang dirancang: ada isi, kosong, memuat, dan gagal atau offline.
- Admin memakai komponen yang sama dengan petani, dengan dua pembeda: chip "Mode admin" di bilah atas dan latar `latar`.

**Ikon**
- Ikon Material untuk aksi, ilustrasi 3D untuk identitas, dan keduanya tidak dicampur di satu elemen. Pengecualian: tile hasil memakai ilustrasi 3D kecil, seperti di referensi.

---

## 9. Aksesibilitas

- Target sentuh minimal 48 × 48 dp dengan jarak minimal 8 dp. Rana kamera 72 dp dan tombol kamera navigasi 64 dp.
- Kontras sesuai tabel 3.1. Teks di atas foto selalu berada di dalam kartu putih 94% atau di atas lapisan gelap 40%, tidak langsung di atas foto.
- Diuji pada skala teks 200% dan lebar layar 360 dp:
  - Tile berubah menjadi satu kolom.
  - Bilah aksi bawah yang berisi dua tombol menjadi bertumpuk.
  - Chip boleh turun baris.
- **Label TalkBack:**
  - Foto hasil dibacakan sebagai "Foto daun yang diperiksa, 15 Des 2026 08.00".
  - Tile skor dibacakan sebagai "Skor model 92 persen".
  - Ilustrasi 3D yang hanya hiasan diabaikan (`excludeSemantics`).
- Hasil diumumkan ke pembaca layar saat tampil: "Hasil: Blas daun, skor model 92 persen."
- TTS bisa dihentikan kapan saja dan berhenti otomatis saat petani pindah layar.
- Warna tidak pernah menjadi satu-satunya penanda. Kondisi selalu bertulis nama, dan bidang wajib bertulis "wajib" atau tanpa penanda "(opsional)".

---

## 10. Aset yang perlu disiapkan

| Aset | Status | Catatan |
|---|---|---|
| Plus Jakarta Sans (5 bobot) | Unduh dari Google Fonts | Lisensi OFL. Simpan di `assets/fonts/` |
| Material Symbols Rounded | Unduh font varian | Apache 2.0 |
| Fluent Emoji 3D (20 berkas) | Sudah ada di `docs/mockup/aset/fluent/` | MIT. Perkecil ke 128 px sebelum masuk APK |
| Foto beranda (header, lahan, thumbnail) | Sudah ada untuk mockup di `docs/mockup/aset/foto/` | Unsplash dan Wikimedia Commons; sumber di bawah tabel ini. Sebelum masuk APK, unduh ulang dalam ukuran 1080 px |
| Logo SIPADI | Sudah ada: `docs/mockup/aset/logo/logo-sipadi.svg` | Perlu diekspor ke adaptive icon Android (lapisan depan, lapisan belakang dan monokrom) dan ke `AnimatedVectorDrawable` untuk splash |
| Gambar referensi 4 kondisi | **Belum ada** | Dari admin atau sumber resmi, paling banyak 3 per kondisi |
| Konten panduan awal | **Belum ada** | Teks pada mockup hanya contoh dan bukan anjuran agronomis |

**Sumber foto dan ikon.** Atribusi ini ditampilkan di S23 Tentang aplikasi. Unsplash License tidak mewajibkan atribusi, tetapi nama fotografer tetap dicantumkan sebagai sopan santun. Fluent Emoji (MIT) wajib menyertakan teks lisensinya.

| Berkas | Sumber | Pembuat | Lisensi |
|---|---|---|---|
| `header-sawah.webp` | unsplash.com/photos/y8AMHJMRdBA (Penebel, Tabanan, Bali) | Polina Kocheva | Unsplash License |
| `lahan-sawah-lor.webp` | unsplash.com/photos/k5xKNM10CKE | Winston Chen | Unsplash License |
| `lahan-sawah-kidul.webp` | unsplash.com/photos/gjXJO-hb2U0 | Deepavali Gaind | Unsplash License |
| `pantau-blas.webp` | Wikimedia Commons, "Rice blast Magnaporthe grisea" | tidak tercantum | Domain publik |
| `aset/fluent/*.png` | Microsoft Fluent Emoji 3D | Microsoft | MIT |
| `aset/ref/*.png` | Potongan dari gambar referensi pengguna | Pengguna | Hanya untuk mockup; untuk aplikasi perlu versi resolusi tinggi |

Referensi dari Dribbble tidak bisa diambil karena situs itu menolak akses otomatis. Flutter Library juga tidak punya template pertanian atau cuaca; satu-satunya yang relevan adalah komponen BottomNavBar gratis.

---

## 11. Hal yang masih terbuka

1. Tema gelap: ditunda. Perlu dikonfirmasi apakah boleh di luar cakupan TA.
2. Foto beranda: untuk sementara memakai foto Unsplash (bagian 10). Bila nanti ada foto sawah sendiri, foto itu lebih baik dipakai.
3. Nama builder transisi halaman Flutter perlu dicek pada versi Flutter 3.41.
4. Mockup HTML belum diuji pada skala teks 200%. Uji di Flutter nanti mengikuti bagian 9.
5. Uji kemudahan dengan petani (PRD 9) dapat mengubah urutan beranda. Desain ini titik awal, bukan hasil uji.
