# Desain UI/UX SIPADI

**Versi desain 1.2 · 28 Desember 2026 · Android (Flutter) · Baru fondasi dan Beranda yang diimplementasikan**

Versi 1.2 memakai foto sawah asli di splash, mengganti logo, mengganti tombol kamera hitam menjadi hijau, memakai skeleton untuk semua pemuatan data, mengganti kalimat sambutan, dan menetapkan animasi tambahan di bagian 7.8.

Versi 1.1 mengikuti PRD 0.13. Fitur tambahan menjadi tiga, yaitu lahan, cuaca dan suara (TTS). Layar pemantauan (S10, S11) dan statistik (S13) dihapus. Nomor layar lain tidak diubah.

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
| Kartu cuaca berisi suhu, kelembapan, curah hujan dan angin | Ditambah baris "Diperbarui 08.30". Sumber dicantumkan di Profil. Prakiraan 3 hari ada di layar Cuaca | PRD P10: sumber, lokasi, waktu dan prakiraan tiga hari |
| Menu Utama berisi lima ikon | Empat ikon: Lahan, Penyakit, Cuaca, Lainnya | PRD 0.13 hanya memuat tiga fitur tambahan |
| Kartu lahan menampilkan tanggal | Kartu lahan menampilkan umur tanaman: "Hari ke-45" | PRD P02 menghitung umur tanaman dari tanggal tanam |
| Kamera dengan bingkai pindai dan garis bercahaya | Bingkai sudut statis tanpa garis pindai. Tombol rana di tengah, galeri di kiri, panduan foto di kanan | Aplikasi memeriksa satu foto, bukan memindai langsung. Garis pindai memberi kesan palsu |
| Tombol "Periksa Daun" langsung di layar kamera | Pratinjau dengan "Foto ulang" dan "Periksa daun ini" | PRD 3.1: konfirmasi sebelum inferensi |
| Hasil dibuka dengan foto sawah | Hasil dibuka dengan foto daun yang diperiksa | Petani perlu memastikan foto yang dinilai. Foto sawah tidak memberi informasi |
| Tile Skor model, Varietas, Luas lahan | Tile Skor model, Lahan, Umur tanaman. Jika belum ada lahan, tile kedua berisi "Pilih lahan" | Varietas dan luas hanya tersedia jika lahan sudah terhubung |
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
| primary | `warna.primer` | `#2E7D32` | Tombol utama, tombol kamera, navigasi aktif, tautan |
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
| inverseSurface | `warna.tintaPekat` | `#1B211D` | Snackbar, chip mode admin |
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
- Pengaturan ukuran teks di aplikasi menawarkan tiga skala: Normal (1,0), Besar (1,2) dan Terbesar (1,4). Skala ini dikalikan dengan skala sistem dan dibatasi paling tinggi 2,0.

### 3.3. Bentuk, spasi dan elevasi

**Radius**

| Token | Nilai | Dipakai untuk |
|---|---|---|
| `radius.kecil` | 8 dp | Chip, thumbnail kecil di daftar |
| `radius.sedang` | 12 dp | Thumbnail lahan, bidang input, tile |
| `radius.kartu` | 16 dp | Kartu |
| `radius.lembar` | 28 dp | Sudut atas bottom sheet dan sudut atas bidang putih di bawah header foto |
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
- Tombol kamera memakai bayangan `0 3 8 rgba(27,33,29,0.28)`, tanpa cincin.
- Navigasi bawah melayang: berjarak 12 dp dari tepi kiri, kanan dan bawah (ditambah area aman), sudut penuh, bayangan `0 8 22 rgba(27,33,29,0.18)`. Bahannya kaca cair: putih 38 sampai 62 persen, isi di belakang diburamkan tipis dan saturasinya dinaikkan, tepinya membiaskan, dengan garis kilap putih di dalam. Di Flutter: `BackdropFilter` untuk buram, sedangkan pembiasan di tepi hanya ada di mockup (perlu fragment shader dan belum dikerjakan). Cadangan saat kontras tinggi aktif: putih 94 persen tanpa buram. Bilah aksi bawah memakai garis atas `garis` tanpa bayangan.

### 3.4. Ikon, ilustrasi dan foto

- **Ikon antarmuka:** Material Symbols Rounded, bobot 400, ukuran 24 dp, gaya garis. Ikon navigasi yang aktif memakai versi terisi. Disimpan sebagai font lokal `assets/fonts/IkonSipadi.ttf` agar berjalan offline. Isinya hanya ikon yang dipakai dan sumbu FILL; tambah ikon lewat `tool/buat_font_ikon.py`. Jangan memakai paket `material_symbols_icons` langsung: font variabelnya rusak saat dipangkas `flutter build` profile atau release, sehingga sebagian ikon hilang di HP.
- **Logo SIPADI (revisi kelima, 28 Des 2026):**
  - **Bentuk:** malai padi yang melengkung ke kiri dengan dua belas bulir runcing berjarak dari tangkai. Tangkainya menyatu ke daun pita bercelah, dan dua daun pita dua warna mengapit di kiri. Tidak ada bingkai pindai di sudut.
  - **Dasar:** gaya mengikuti gambar referensi pengguna (`ref logo padi.jpeg`). Yang diubah: gunung dan titik pada daun dihapus, daun diperkecil, dan malai diperbesar supaya padi menjadi pusat perhatian. Semua bentuk digambar ulang, tidak ada bagian yang disalin dari berkas referensi.
  - **Warna:** bulir `#FFC52A` di pucuk sampai `#E87F0C` di bawah, daun `#4BE07C` sampai `#0A4F4C`, kotak ikon `#F4F9F1` bersudut 26/96.
  - **Tulisan logo:** "sipadi" huruf kecil, digambar khusus (bukan font) dengan garis setebal 122/1000 dan ujung bulat. Perut huruf p, a dan d memakai lingkaran yang sama, dan titik kedua huruf i berupa bulir padi. Ada dua versi: `tulisan-sipadi.svg` (huruf `primer` #2E7D32, bulir #F9A21A) untuk latar terang dan `tulisan-sipadi-putih.svg` (huruf putih, bulir #FFC83A) untuk latar gelap. Tinggi berkas: 34 dp di header Beranda, 50 dp di S00, 56 dp di S23. Nama aplikasi di dalam kalimat tetap ditulis SIPADI.
  - **Berkas:** `logo-sipadi.svg` (dengan kotak, untuk ikon aplikasi dan S23) dan `tanda-sipadi.svg` (tanpa kotak, 38 dp di header Beranda dan 58 dp di S00), keduanya di `docs/mockup/aset/logo/`. Aplikasi sudah memakai logo ini sejak 31 Desember 2026 (salinannya di `assets/logo/`).
  - **Ikon aplikasi (adaptive icon):** malai dan daun menjadi lapisan depan, warna `#F4F9F1` menjadi lapisan belakang. Ikon monokrom Android 13 memakai siluet malai yang sama.
- **Ikon menu dan avatar (revisi 31 Des 2026):** potongan gambar referensi diganti karena buram di layar HP. Semua ikon berwarna memakai ilustrasi 3D Microsoft Fluent, sama dengan ikon Cuaca.
  - Menu: lingkaran 46 dp berisi ilustrasi 32 dp. "Lahan" memakai `padi` dan "Penyakit" memakai `daun` di atas `wadahPrimer`; "Cuaca" memakai `cerah_berawan` di atas `wadahLangit`; "Lainnya" memakai ikon Material `more_horiz` di atas krem `#F6F5EE`.
  - Avatar: petani bercaping kerucut di lingkaran ungu muda, 44 dp di header dan 96 dp di Profil. Sejak 31 Desember 2026 memakai gambar vektor buatan sendiri (`aset/avatar/`, di aplikasi `assets/gambar/avatar/` 384 px), bukan potongan referensi. Avatar beserta sapaan bisa diketuk untuk membuka Profil, dengan area sentuh minimal 48 dp.
  - Tile cuaca: `payung` dan `angin` 22 dp.
- **Ikon cuaca dan ilustrasi lain:** Microsoft Fluent Emoji 3D (MIT, `docs/mockup/aset/fluent/`). Kartu cuaca memakai awan-matahari 76 dp; gambar ini memang sama dengan referensi. Set ini juga dipakai di layar Cuaca, butir pemeliharaan (tunas, tetes air) dan keadaan kosong. Aturannya: ikon selalu ditemani label teks dan disimpan sebagai PNG paling besar 128 px.
- **Lordicon:** tidak dipakai untuk saat ini. Alasannya:
  - File ikon hanya bisa diambil setelah login.
  - Lisensi gratisnya mewajibkan atribusi dan melarang modifikasi.
  - Ikonnya berupa animasi Lottie, padahal Lottie dilarang di bagian 7 demi HP kelas bawah.
  Bila tetap diinginkan, Lordicon paling cocok untuk satu atau dua momen sekali-putar, misalnya "Hasil tersimpan". Itu pun butuh keputusan untuk melonggarkan larangan Lottie.
- **Foto beranda (Unsplash):** semua foto disimpan di `docs/mockup/aset/foto/`, dan sumbernya dicatat di bagian 10.
  - **Header:** pemandangan sawah berundak dengan pohon kelapa, gubuk dan gunung di Penebel, Bali (`header-sawah.webp`). Di aplikasi: WebP 1080 × 720, paling besar 120 KB.
  - Tampilan bersih seperti referensi: di atas foto ada lapisan putih 78% → 45% → 0% dari atas ke bawah, sehingga logo, sapaan dan status bar tetap memakai teks gelap.
  - **Batas foto dan bidang putih:** di Beranda dan Cuaca, bidang putih naik dengan sudut atas `radius.lembar` (28 dp) menutupi bagian bawah foto, bukan garis lurus. S00 Sambutan memakai gelombang dua lapis seperti pematang sawah: lapisan `#DCEFD2` di atas lapisan putih, tinggi 40 dp. Gelombang hanya dipakai di S00.
- Bila foto gagal dimuat, header memakai gradasi `langitAtas` → `langitBawah`.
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
| **Tombol kamera** | Lingkaran 48 dp berwarna `primer`. Ikon `photo_camera` putih terisi 24 dp. Berada di tengah navigasi bawah, sejajar dengan ikon lain di dalam bilah. Hijau dipilih karena tetap terlihat di bawah matahari. Label TalkBack: "Periksa daun" |
| **Rana kamera** | Lingkaran putih 72 dp dengan cincin putih 4 dp |
| **Kartu lahan** | Thumbnail 104 × 80 dp (`radius.sedang`), nama lahan (`judulKartu`), chip varietas (hijau), chip luas (biru), "Hari ke-45" (`isiKecil`) |
| **Kartu cuaca** | Putih 94% di atas foto. Baris lokasi berupa chip dengan ikon pin, suhu `angkaBesar`, tanggal, chip kondisi dan kelembapan, ilustrasi 64 dp di kanan, serta atribusi `mikro` di bawah. Di bawahnya ada dua tile (Curah hujan, Angin) dengan angka 26 sp tebal |
| **Chip** | Tinggi 28 dp, `radius.kecil`, label `teks.chip`. Hanya untuk informasi, tidak bisa diketuk. Chip yang bisa diketuk adalah FilterChip M3 setinggi 40 dp dengan area sentuh 48 dp |
| **Chip kondisi** | Wadah dan teks sesuai warna kondisi, dengan titik 8 dp di depan nama kondisi |
| **Tile angka** | Warna `kartuTegas`, `radius.sedang`, ikon 3D 24 dp dan label `chip` di atas, angka 26–34 sp di bawah. Tiga tile per baris. Jika teks diperbesar, tile berpindah ke satu kolom |
| **Langkah bernomor** | Nomor dalam lingkaran 28 dp `wadahPrimer`, judul langkah `judulKartu`, isi `isi`, lalu tautan "Sumber: [judul singkat]" |
| **Banner status** | Bidang penuh lebar dengan ikon, satu kalimat dan satu aksi. Jenis: offline (`kartuTegas`), peringatan mutu (amber), sinkronisasi tertunda (biru). Tidak memakai garis tebal di satu sisi |
| **Bottom sheet** | Sudut atas 28 dp dengan pegangan. Dipakai untuk panduan foto, sumber, pilih lahan dan filter. Bisa ditutup dengan geser, tombol "Tutup" dan tombol Kembali |
| **Dialog** | Hanya untuk keputusan atas data: hapus, ganti data saat pulihkan, peringatan privasi ZIP dan keluar dari admin. Tombol berbahaya diberi teks yang menyebut akibatnya ("Ganti dan Pulihkan") |
| **Snackbar** | Untuk hasil singkat ("Hasil tersimpan", "Panduan diperbarui"). Bisa membawa aksi ("Lihat") |
| **Bidang input** | Label menetap di atas bidang, isi 17 sp, galat tepat di bawah bidang, dan bidang opsional ditandai "(opsional)" |
| **Keadaan kosong** | Ilustrasi 3D 64 dp, satu judul, satu kalimat dan satu tombol |
| **Skeleton** | Satu-satunya tampilan saat memuat data. Rinciannya di bagian 7.4 |
| **Bilah atas** | Layar turunan memakai tombol kembali bulat putih 40 dp (area sentuh 48 dp) di atas foto, atau bilah atas M3 kecil di layar tanpa foto |
| **Navigasi bawah** | Bilah kaca cair (liquid glass) melayang berisi lima slot: Beranda, Lahan, [kamera], Riwayat, Profil. Label selalu tampil, tinggi 56 dp, sudut penuh. Isi layar tembus di belakangnya, jadi daftar yang bisa digulir diberi ruang bawah 100 dp |

---

## 5. Peta layar dan navigasi

```
Splash (warna polos dari sistem, lalu animasi 2,1 detik)
Mode petani (aplikasi langsung dibuka di sini)
├─ S00 Sambutan (hanya instalasi pertama, bisa dilewati)
├─ Navigasi bawah
│  ├─ S01 Beranda
│  │   ├─ S14 Cuaca (kartu cuaca, atau menu Lainnya)
│  │   └─ S15 Info penyakit → S16 Detail penyakit → lembar Sumber
│  ├─ S17 Lahan → S18 Detail lahan, S19 Form lahan
│  ├─ [Kamera] S02 Kamera → lembar S03 Panduan foto
│  │            → S04 Pratinjau → S05 Hasil
│  │                              (Daun sehat / Belum dikenali / Gagal)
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
- Dari tombol kamera, petani mencapai hasil dalam tiga ketukan: rana, "Periksa daun ini", hasil tampil.

---

## 6. Rincian layar

Data pada mockup adalah data contoh: Sawah Lor, Sawah Kidul, skor 92% dan seterusnya. Data itu bukan hasil uji.

### Splash (layar pembuka)
- **Gagasan:** fajar menyingsing di sawah terasering. Malai padi tumbuh, tulisan "sipadi" naik, lalu dua bulir jatuh dari malai dan menjadi titik kedua huruf i.
- **Latar:** foto asli sawah terasering dan gunung di Bengkulu Utara (sumber di bagian 10), dipisah menjadi tiga lapis agar bisa bergerak: langit, sawah dan kabut. Langit asli diganti langit fajar dan warnanya diolah supaya tulisan putih terbaca.
- **Malai:** gambar vektor yang sama dengan logo, tanpa kotak dan dengan hijau yang lebih cerah agar terlihat di langit gelap. Tiga daun, tangkai dan dua belas bulir digambar terpisah agar bisa bergerak sendiri. Lebar sekitar 145 dp.
- **Tulisan logo:** putih, lebar 138 dp (sebelumnya 214 dp). Ikon status bar berwarna putih.
- **Berat:** tiga berkas WebP, total sekitar 220 KB (`docs/mockup/aset/splash/`).
- **Animasi:** total 2,1 detik, berjalan sekali, tanpa suara.

  | Waktu | Gerakan | Kurva |
  |---|---|---|
  | 0–1500 ms | Warna polos #0A2B27 memudar menjadi suasana fajar | ease-out |
  | 0–2100 ms | Sawah mendekat pelan (skala 1,09 → 1), langit bergeser 14 dp, kabut hanyut ke samping | ease-out eksponensial |
  | 420–1060 ms | Tangkai tumbuh dari bawah ke ujung | standard |
  | 240–1140 ms | Tiga daun membuka dari pangkal, selang 90 ms | ease-out eksponensial |
  | 640–1685 ms | Dua belas bulir muncul dari bawah ke ujung, selang 44 ms | ease-out eksponensial |
  | 1000–1825 ms | Enam huruf naik dari balik garis dasar, selang 45 ms | ease-out eksponensial |
  | 1100–2100 ms dan sesudahnya | Malai berayun kecil (paling jauh 1,5°) lalu tenang | ease-in-out |
  | 1480–2080 ms | Dua bulir jatuh dan berhenti sebagai titik huruf i, selang 120 ms, tanpa memantul | jatuh ease-in, geser ease-out |

- **Implementasi (selesai 31 Des 2026, `lib/features/pembuka/`):** splash bawaan Android hanya bisa menampilkan ikon, warna latar dan gambar branding, jadi adegan ini tidak muat di sana. Splash sistem berlatar polos #0A2B27 dengan ikon transparan, sama dengan bingkai pertama animasi. Setelah Flutter siap, satu layar pembuka Flutter melanjutkan animasinya. Tiga lapis foto digerakkan dengan `Transform`, sedangkan malai dan tulisan digambar dengan satu `CustomPainter`. Tidak perlu paket tambahan, video atau Lottie. Adegan baru mulai setelah frame pertama Flutter tampil, supaya awalnya tidak terlewat di HP yang lambat.
- **Waktu tunggu:** layar ini menambah paling lama 2,1 detik saat aplikasi dibuka dari keadaan tertutup. Aplikasi memuat data dan model selama animasi berjalan. Ketukan di mana saja langsung melewatinya. Layar ini tidak muncul saat pengguna kembali dari aplikasi lain.
- **HP lemah:** uji di HP RAM 2 GB. Bila ada bingkai yang tersendat, gerakan kabut dihapus lebih dulu, lalu gerakan mendekat pada foto. Animasi malai dan tulisan dipertahankan.
- **Kurangi gerakan:** bila animasi dimatikan di pengaturan HP, layar pembuka dilewati dan aplikasi langsung masuk ke layar pertama.
- **Mockup:** animasi berjalan saat layarnya terlihat dan berulang bila diketuk. Pengulangan ini hanya ada di mockup.
- Setelah selesai, aplikasi membuka S00 bila baru diinstal, atau S01 bila sudah pernah dibuka, dengan animasi keluar 300 ms: sawah memudar, dan malai mengecil ke posisi logo di header.

### S00 Sambutan (instalasi pertama)
- Isi: header foto sawah, logo SIPADI, judul "Daun sehat, panen selamat.", kalimat "Foto daun padi Anda, lihat dugaan penyakit dan cara menanganinya. Bisa tanpa sinyal.", bidang "Nama panggilan (opsional)", tombol utama "Mulai", dan tombol teks "Lewati".
- Izin lokasi dan lahan tidak ditanyakan di sini. Izin lokasi diminta saat cuaca dibuka; lahan ditawarkan lewat keadaan kosong di beranda (PRD P01).

### S01 Beranda
Urutan dari atas:
Posisi berikut diukur dari gambar referensi. Layar referensi lebarnya 366 px, hampir sama dengan layar acuan 360 × 760 dp, sehingga angkanya bisa dipakai langsung. Semua posisi tetap; tidak ada elemen yang keluar dari wadahnya atau menumpuk elemen lain.

| Elemen | Posisi atas (dp) | Ukuran | Catatan |
|---|---|---|---|
| Header foto | 0 | tinggi 380 | Bidang putih bersudut 28 naik ke atas foto mulai 350 |
| Logo SIPADI | 24 | tanda 38, tulisan setinggi 34 | Di tengah |
| Avatar dan sapaan | 72 | avatar 44, tinggi baris 48 | Kiri. Penanda "Offline" di kanan bila perlu |
| Kartu cuaca | 126 | margin 16, tinggi 122, sudut 14 | Putih 86%, bayangan tipis |
| Dua tile cuaca | 258 | masing-masing 160 × 86, jarak 8 | Berada penuh di dalam header, 6 dp di atas bidang putih |
| Judul "Menu utama" | 376 | 20 sp tebal | — |
| Ikon menu | 415 | lingkaran 46, label 13,5 sp | Empat kolom sama lebar |
| Kartu lahan 1 dan 2 | 506 dan 618 | tinggi 100, jarak 12, foto 136 × 76 | Kartu kedua sebagian tertutup navigasi, seperti referensi |
| Navigasi bawah | 684 | tinggi 56, melayang 12 dp di atas area gestur | Tombol kamera hijau 48 sejajar di dalam bilah |

1. **Kartu cuaca:**
   - Chip lokasi abu-abu tanpa garis.
   - "27°C" 31 sp tebal, garis tegak, lalu tanggal.
   - Chip "Berawan" dan "Kelembapan 78%" abu-abu.
   - Ilustrasi awan-matahari 76 dp di kanan.
   - Tanpa tulisan sumber di kartu. WeatherAPI.com dicantumkan di daftar sumber pada Profil, karena paket gratisnya mewajibkan nama atau logo.
   - Kartu diketuk membuka S14.
   - Tanpa lokasi atau offline: kartu berisi "Lihat cuaca di sawah Anda" dengan tombol "Pilih wilayah". Tile cuaca disembunyikan, dan bidang putih mulai di 270 dp.
   - Data kedaluwarsa: kartu diganti satu baris "Cuaca belum tersedia".
2. **Dua tile cuaca:** label dengan ikon kecil di atas, lalu angka 25 sp tebal di bawah.
3. **Menu utama:** Lahan, Penyakit, Cuaca dan Lainnya.
   - Lahan membuka S17, Penyakit S15 dan Cuaca S14.
   - Lainnya membuka lembar bawah berisi Panduan foto (S03) dan Tentang aplikasi (S23).
4. **Kartu lahan** langsung di bawah menu, tanpa judul, sama seperti referensi. Isinya foto, nama, chip varietas dan luas, serta umur tanaman (PRD P02). Jika belum ada lahan: kartu "Daftarkan sawah Anda" dan tombol "Tambah lahan".
5. **Navigasi bawah** dengan tombol kamera.

### S02 Kamera
Direvisi 31 Desember 2026 mengikuti contoh layar dari pengguna.
- Pratinjau kamera layar penuh. Bingkai sudut hijau di tengah dengan rasio 3:4.
- Baris atas: tombol Kembali bulat 48 dp, chip putih lahan "Sawah Lor · IR64" (opsional), dan tombol lampu kilat.
- Pil gelap di atas bingkai: "Arahkan satu daun ke dalam bingkai".
- Baris bawah: Galeri, rana 76 dp, dan Panduan.
- **Izin kamera ditolak:** "Kamera belum diizinkan" dengan tombol utama "Pilih dari galeri" dan tombol teks "Buka pengaturan" (PRD 5.3).

### S03 Panduan foto (bottom sheet)
Tiga kartu bernomor: pilih satu daun, pastikan bagian bercak terlihat, lalu tahan HP sampai foto tajam dan hindari bayangan. Ditutup dengan tombol "Mengerti".

### S04 Pratinjau dan konfirmasi
Direvisi 31 Desember 2026 mengikuti contoh layar dari pengguna.
- Halaman putih dengan bilah atas "Periksa foto daun". Foto berada di dalam kartu, dengan satu baris mutu di bawahnya.
- **Baris mutu:** "Cahaya cukup · Foto tidak buram". Aplikasi tidak menulis "bercak terlihat jelas" karena hal itu tidak bisa dipastikan. Bila ada masalah, baris berubah menjadi peringatan, misalnya "Foto agak gelap. Cari tempat lebih terang." Peringatan tidak memblokir (PRD 3.1).
- Baris "Simpan ke lahan (opsional)" dengan aksi "Ganti".
- Kartu "Sebelum diperiksa, pastikan:" yang memuat "Pastikan satu daun padi terlihat jelas dan memenuhi bingkai."
- **Tombol bawah:** "Foto ulang" dan "Periksa daun ini".
- **Saat memeriksa:** foto pindah ke tempatnya di layar hasil, dan bagian di bawahnya tampil sebagai skeleton S05. Satu tombol nonaktif "Memeriksa daun…" mencegah ketukan ganda. Kembali membatalkan pemeriksaan. Tidak ada progres buatan.
- **Foto rusak atau kosong:** "Foto tidak terbaca atau kosong. Ambil foto lain." tanpa tombol periksa.

### S05 Hasil (penyakit dikenali)
- **Kepala:** foto daun yang diperiksa setinggi 290 dp, dengan tombol Kembali dan "Perbesar foto". Bidang putih bersudut 28 naik menutupinya mulai 252 dp, seperti di Beranda.
- Chip "Dugaan penyakit", nama kondisi 26 sp, lalu lahan dan waktu.
- **Tiga tile:** Skor, Varietas, dan Umur. Varietas dan Umur hanya tampil bila lahan dipilih. Di bawahnya: "Skor menunjukkan keyakinan model terhadap foto ini, bukan tingkat keparahan."
- **Peringatan tetap:** "Ini dugaan dari foto, bukan diagnosis pasti. Pemeriksaan hanya untuk daun padi."
- **Penanganan:** tombol "Dengarkan" di kanan judul, lalu langkah bernomor dengan sumbernya.
- **Bagian yang bisa dibuka-tutup:** Pencegahan, Gejala, Kemungkinan penyebab, dan Kapan minta bantuan penyuluh. Pengendalian kimia hanya tampil bila admin mengisinya, terpisah dan dengan sumber resmi.
- **Digulir:** nama kondisi pindah ke bilah atas.
- **Bilah aksi:** "Foto ulang" dan "Simpan hasil". Sesudah disimpan, muncul snackbar "Hasil tersimpan" dan bilah menjadi "Periksa lagi" dan "Selesai".
- **Simpan gagal:** hasil tetap tampil, disertai "Belum tersimpan" dan aksi "Coba lagi".

### S06 Hasil daun sehat
- Struktur sama dengan S05, dengan chip hijau "Tidak tampak gejala" dan nama "Daun sehat".
- Bagian Penanganan diganti "Pemeliharaan". Penyebab dan pengendalian kimia disembunyikan (PRD 3.2).

### S07 Belum dapat dikenali (skor di bawah ambang)
- Judul "Gambar belum dapat dikenali", isi "Coba foto ulang satu daun padi dengan lebih jelas.", tiga tips singkat, dan satu tombol "Foto ulang".
- Tidak menampilkan skor, rekomendasi, maupun tombol simpan. Tidak menyatakan "bukan daun padi" (PRD 3.1).

### S08 Model gagal berjalan
- Judul "Pemeriksaan gagal dijalankan", isi "Foto Anda masih ada. Coba lagi, atau ganti dengan foto lain."
- Tombol "Ganti foto" dan "Coba lagi". Pesan ini dibedakan dari skor rendah (PRD 5.3).

### S12 Riwayat
- **Bilah atas:** judul "Riwayat", ikon cari dan ikon ekspor PDF. PDF berisi hasil yang sedang tampil, termasuk saringan dan pencariannya.
- **Baris FilterChip:** Tanggal, Kondisi, Lahan. Masing-masing membuka bottom sheet pilihan.
- **Daftar** dikelompokkan per tanggal ("Hari ini", "Kemarin", "12 Des 2026"). Isi butir: thumbnail 64 dp, chip kondisi, nama lahan dan jam, skor di kanan.
- **Keadaan kosong:** "Belum ada pemeriksaan tersimpan" dengan tombol utama "Periksa daun".
- **Hasil saring kosong:** "Tidak ada hasil untuk saringan ini" dengan tombol teks "Hapus saringan".
- **Saringan aktif:** chip berwarna hijau dengan ikon silang; mengetuknya menghapus saringan. Pilihan Tanggal: Hari ini, 7 hari terakhir, 30 hari terakhir.
- **Detail hasil lama:** susunan S05 tanpa tombol simpan, dengan panduan versi saat hasil disimpan. Tombol Hapus di kanan atas meminta konfirmasi.
- **Pencarian** mencocokkan nama lahan, kondisi dan tanggal. Tombol Kembali menutupnya.
- **Lahan:** nama lahan di baris dan saringan Lahan hanya tampil bila sudah ada lahan. Di detail, tombol "Kaitkan ke lahan" atau "Ganti lahan" ada di bawah waktu pemeriksaan.

### S14 Cuaca
- **Kondisi kini:** suhu besar, kondisi, kelembapan, curah hujan dan angin.
- **Prakiraan 3 hari:** tiga baris berisi hari, ilustrasi, suhu maksimum dan minimum, serta peluang hujan.
- **Lokasi:** "Kec. Sukamaju · dari GPS" disertai tombol "Ganti wilayah".
- **Waktu data:** "Diperbarui 08.30". Sumber data dicantumkan di Profil.
- **Keadaan:** lokasi ditolak (pilih wilayah manual), offline (data berlaku dengan jam), dan kuota habis ("Cuaca belum tersedia. Pemeriksaan daun tetap bisa dipakai.").

### S15 Info penyakit
- Dibuka dari menu Penyakit di Beranda, tanpa pemeriksaan dan tanpa internet (PRD P04). Isinya panduan yang sama dengan yang diterbitkan admin.
- Kalimat pembuka: "Kenali cirinya dan baca cara menanganinya. Tidak perlu memotret daun."
- Kisi 2 × 2 berisi empat kartu: foto referensi pertama, nama kondisi dan satu ciri pembeda. Menjadi satu kolom pada teks besar.
- Di bawah kisi: "Panduan diperbarui 10 Des 2026".

### S16 Detail penyakit
- Susunan sama dengan S05, tanpa skor dan tombol simpan: foto referensi (paling banyak 3), nama kondisi, tanggal panduan, Gejala, Penanganan, Pencegahan, Kemungkinan penyebab, dan Kapan minta bantuan penyuluh.
- Hawar Daun selalu disertai catatan "Nama ini menjelaskan gejalanya. Penyebab pastinya perlu diperiksa di sawah."
- **Sumber:** setiap anjuran membawa nama sumbernya. Ketukan membuka lembar berisi judul, penulis atau lembaga dan tahun, dengan tombol "Buka tautan" yang nonaktif saat offline dan berketerangan "Perlu internet untuk membuka tautan".

### S17 Lahan
- Daftar kartu lahan dengan tombol FAB biasa "Tambah lahan" di kanan bawah. Layar ini memakai bilah atas, dan navigasi bawah tetap tampil.
- Keadaan kosong: "Belum ada lahan" dengan satu tombol "Tambah lahan". Tombol FAB baru tampil setelah ada lahan.

### S18 Detail lahan
- Foto atau ilustrasi lahan, nama, chip varietas dan luas, "Ditanam 1 Nov 2026 · Hari ke-45", dan catatan.
- Daftar pemeriksaan tersimpan di lahan ini.
- Menu: Ubah, Hapus. Dialog hapus: "Riwayat pemeriksaan tetap disimpan."

### S19 Form lahan
- "Nama lahan" wajib.
- Opsional: Foto, Lokasi ("Pakai lokasi sekarang"), Luas (angka dengan satuan m² atau ha, disimpan dalam m²), Varietas (saran IR64, Ciherang, Inpari 32 dan isian bebas), Tanggal tanam (date picker) dan Catatan.
- Tombol utama "Simpan lahan" menempel di bawah dan tetap terjangkau saat keyboard muncul.
- Menutup form yang sudah diisi meminta konfirmasi: "Buang isian ini?".
- **Menyusul:** Lokasi lahan. Halaman Cuaca sudah ada, tetapi lahan belum bisa menyimpan lokasi.

### S20 Profil dan pengaturan
Direvisi 31 Desember 2026.
- **Kepala:** foto sawah, avatar 96 dp yang menumpang di tepi bidang putih, nama panggilan, "Tersimpan di HP ini saja, tanpa akun", dan tombol "Ubah nama" yang membuka lembar di atas keyboard.
- Dibuka dari tab Profil atau dengan mengetuk avatar di Beranda. Saat digulir, avatar mengecil ke bilah atas.
- **Pilih avatar:** mengetuk avatar membuka lembar berisi enam avatar petani: bercaping, bercaping dan berkerudung, bertopi, berikat kepala, berpeci, dan berkerudung. Sekali ketuk langsung tersimpan. Bawaannya petani bercaping.
- **Tampilan:** Ukuran teks Normal, Besar, atau Terbesar, dengan kalimat contoh.
- **Suara:** Kecepatan bicara dan "Coba suara". Jika suara lokal belum tersedia: "Suara bahasa Indonesia belum terpasang. Teks tetap bisa dibaca."
- **Panduan penyakit:** "Perbarui konten" dengan waktu terakhir berhasil, atau "1 panduan menunggu unduhan".
- **Data Anda:** "Cadangkan data" dengan tanggal dan ukuran terakhir, serta "Pulihkan data".
- **Tentang:** Tentang aplikasi.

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
- Bidang: Email, Kata sandi (dengan tombol tampil/sembunyi), tautan "Lupa kata sandi?", tombol utama "Masuk".
- **Keadaan:**
  - Sedang masuk: tombol nonaktif bertuliskan "Masuk…".
  - Email atau sandi salah: galat di bawah bidang sandi.
  - Lupa kata sandi: jawabannya selalu sama, supaya orang lain tidak tahu email mana yang terdaftar.
  - Akun tanpa hak admin: kartu galat "Akun ini tidak memiliki akses admin." dengan tombol "Masuk dengan akun lain".
  - Server tidak terjangkau: "Belum bisa memeriksa akses" dengan tombol "Coba lagi".
  - Aplikasi dipasang tanpa alamat server: "Mode admin belum tersedia".
- **Hak diperiksa ke server** saat layar dibuka dan setiap kali aplikasi dibuka lagi dari latar belakang. Bila hak dicabut, semua layar admin langsung ditutup. Bila server tidak terjangkau, suntingan disembunyikan dulu dan muncul lagi setelah hak berhasil diperiksa.

### A02 Dasbor admin
- Empat baris kondisi. Isi tiap baris: thumbnail gambar pertama, nama, status ("Terbit v3 · 10 Des 2026", "Panduan bawaan", atau chip "Draf belum terbit"), lalu panah.
- **Kartu aktivitas terakhir:** 3 entri dan tautan "Riwayat versi" ke A05.
- **Menu akun:** email admin, isian Nama yang tertulis di riwayat, dan "Keluar". Pengingat "Pilih Keluar di menu akun sebelum meminjamkan HP" tampil di bawah dasbor.
- **Meninggalkan dasbor:** panah kembali dan tombol Kembali memunculkan dialog "Anda masih masuk sebagai admin" dengan pilihan "Tetap masuk" dan "Keluar". Menutup dialog saja tidak meninggalkan dasbor. Aplikasi yang langsung ditutup tidak memunculkan dialog ini, dan sesinya tetap bertahan.

### A03 Editor panduan
- Nama kondisi tetap, tidak bisa diubah. Petani tetap melihat versi terbit sampai draf diterbitkan.
- Bagian yang bisa dibuka-tutup: Gambar, Deskripsi, Gejala atau Ciri sehat, Langkah penanganan, Pencegahan, Pengendalian kimia (opsional), Kemungkinan penyebab, Kapan minta bantuan penyuluh, dan Sumber. Daun sehat tidak punya bagian kimia dan penyebab.
- **Langkah penanganan:** daftar yang bisa diurutkan dengan pegangan geser. Ketukan membuka lembar berisi anjuran, penjelasan, pilihan sumber, serta tombol "Naikkan" dan "Turunkan" agar ramah TalkBack.
- **Gambar:** paling banyak tiga, masing-masing bertanda Gejala atau Penanganan. Slot kosong bertanda "Tambah". Ketukan pada foto membuka pilihan: ganti gambar, ganti jenis, pindah kiri atau kanan, hapus. Foto dikecilkan dan data kameranya dibuang sebelum disimpan. Foto draf hanya ada di HP yang memilihnya dan baru diunggah saat menerbitkan.
- **Validasi:** bagian yang kurang ditandai merah di judulnya beserta sebabnya, misalnya "Langkah penanganan · sumber kurang". Ringkasan di atas menyebut jumlah dan nama bagiannya.
- **Draf tertinggal:** bila versi baru terbit setelah draf dibuat, pita peringatan muncul di atas.
- **Bilah bawah:** "Simpan draf" (tombol kedua) dan "Pratinjau" (tombol utama). Menutup editor dengan perubahan yang belum disimpan memunculkan dialog "Buang perubahan?".

### A04 Pratinjau dan publikasi
- Tampilan sama dengan S16 yang dilihat petani, di dalam bingkai berlabel "Pratinjau untuk petani". Kalimat untuk kartu di S15 tampil di atasnya.
- Ringkasan perubahan: "Diubah: Deskripsi, 1 gambar baru, Langkah 2." Bila tidak ada yang berubah, "Publikasikan" nonaktif.
- **Tombol:** "Kembali mengedit" dan "Publikasikan".
- **Proses publikasi:** langkah tertulis "Mengunggah gambar 1/2", "Memeriksa akses gambar", "Menerbitkan versi 4".
- **Gagal:** pesan sesuai penyebab dengan tombol "Coba lagi". Gambar yang sudah terunggah tidak diunggah ulang. Bila admin lain lebih dulu menerbitkan, draf tetap tersimpan dan harus dibuka ulang dari dasbor.
- **Berhasil:** "Versi 4 terbit · 15 Des 2026, 08.40".

### A05 Riwayat versi dan aktivitas
- **Tab "Versi":** daftar versi per kondisi. Versi yang dilihat petani bertanda "Aktif" dan hanya bisa dibuka pratinjaunya. Versi lain punya aksi "Pulihkan", yang membuka A04 berjudul "Pulihkan versi 1" dengan tombol "Terbitkan versi 5". Pulihkan selalu membuat versi baru dan keterangannya tertulis di bawah daftar.
- **Tab "Aktivitas":** log hanya-baca berisi waktu, admin, tindakan, kondisi dan versi.

---

## 7. Animasi

Prinsip: gerak menjelaskan keadaan dan kesinambungan, bukan hiasan. Hanya ada satu momen khas. Semua animasi harus lancar di HP RAM 2 GB.

### 7.1. Token gerak

| Token | Durasi | Kurva Flutter | Dipakai untuk |
|---|---|---|---|
| `gerak.sentuh` | 100 ms | `Curves.easeOut` | Tekan tombol |
| `gerak.pendek` | 200 ms | `Easing.standard` | Ganti keadaan, chip, crossfade angka |
| `gerak.sedang` | 300 ms | `Easing.emphasizedDecelerate` | Masuk kartu, buka bagian, sheet naik |
| `gerak.panjang` | 400 ms | `Easing.emphasizedDecelerate` | Foto ke hasil (momen khas) |
| `gerak.keluar` | 150 ms | `Easing.emphasizedAccelerate` | Semua animasi keluar, kecuali splash (300 ms) dan elemen yang kembali ke tempat asalnya (200–300 ms). Keluar selalu lebih cepat dari masuk |
| `gerak.pegas` | mengikuti jari | `SpringDescription.withDampingRatio`, rasio 1 | Tekan tombol kamera dan rana, lepas geseran. Tidak pernah memantul |

### 7.2. Momen khas: foto menjadi hasil

1. **Pratinjau → memeriksa.** Foto berpindah dengan `Hero` dari pratinjau layar penuh ke kepala hasil setinggi 300 dp selama 400 ms. Bersamaan dengan itu, kartu hasil naik 32 dp dan memudar masuk selama 300 ms dengan jeda 100 ms, masih berupa skeleton.
2. **Memeriksa → hasil.** Skeleton berganti menjadi isi dengan crossfade 200 ms begitu model selesai. Bila model selesai sebelum foto tiba di tempatnya, skeleton tidak ditampilkan. Chip kondisi mengisi warnanya selama 200 ms.
3. Bagian lain langsung tampil tanpa animasi berurutan.

### 7.3. Gerak lain

| Peristiwa | Perilaku |
|---|---|
| Pindah tab navigasi bawah | Fade-through 200 ms, tanpa geser |
| Buka layar turunan | Transisi halaman Android bawaan Flutter dengan predictive back aktif (`PredictiveBackPageTransitionsBuilder`). Nama builder dicek ulang di versi Flutter proyek |
| Rana kamera | Kilat putih opasitas 0 → 0,6 → 0 selama 120 ms, ditambah getar ringan (`HapticFeedback.lightImpact`) |
| Simpan hasil berhasil | Tombol berubah menjadi "Tersimpan", lihat bagian 7.8 |
| Bottom sheet, dialog, snackbar | Masuk bawaan Material 3, keluar 150 ms. Sheet yang digeser memakai pegas, lihat bagian 7.8 |
| Perbarui cuaca atau panduan | Angka berganti dengan crossfade 200 ms. Tidak ada pemutar layar penuh |
| Bagian buka-tutup | `AnimatedSize` 300 ms dan ikon panah berputar 180° |
| Data belum siap | Skeleton, lihat bagian 7.4 |
| TTS sedang berbicara | Tombol "Dengarkan" berubah menjadi "Hentikan" dengan ikon berhenti, lihat bagian 7.8. Tidak ada animasi gelombang berulang |

### 7.4. Memuat data: skeleton

Semua pemuatan data memakai skeleton. Tidak ada lingkaran berputar atau layar kosong saat menunggu.

- **Bentuk:** balok `#E1E7E2` bersudut 6 dp yang letak dan ukurannya sama dengan isi aslinya, sehingga tidak ada yang bergeser saat data tiba.
- **Gerak:** satu kilau tipis menyapu dari kiri ke kanan setiap 1,4 detik. Kilau berupa satu gradasi putih transparan yang digeser, bukan shader.
- **Kapan muncul:** bila data belum siap setelah 300 ms, lalu berganti menjadi isi dengan crossfade 200 ms. Tidak ada durasi minimum. Data dari SQLite biasanya siap lebih cepat, jadi skeleton paling sering terlihat di cuaca, panduan dan mode admin. Skeleton hasil pemeriksaan (S04) tampil segera setelah foto berpindah.
- **Yang langsung tampil:** judul, menu, navigasi bawah, saringan, nama petani dan foto sawah, karena semuanya sudah ada di aplikasi.

| Layar | Bagian yang memakai skeleton |
|---|---|
| S01 Beranda | Kartu cuaca, dua tile cuaca, kartu lahan |
| S04 Memeriksa | Kartu hasil dan semua bagian di bawahnya |
| S12 Riwayat | Judul tanggal dan baris pemeriksaan |
| S14 Cuaca | Kartu cuaca dan baris prakiraan |
| S15 dan S16 Info penyakit | Kartu dan isi panduan, hanya bila sedang diperbarui |
| S17 dan S18 Lahan | Kartu lahan dan ringkasannya |
| A02 dan A05 Admin | Daftar panduan, versi dan aktivitas |

**Pengecualian:** pekerjaan yang tidak punya bentuk isi tidak memakai skeleton. Masuk admin, membuat ZIP, memulihkan data dan mengekspor PDF memakai tombol nonaktif dengan teks kerja, misalnya "Membuat cadangan…". Publikasi panduan (A04) tetap memakai daftar langkah.

### 7.5. Batasan untuk HP kelas bawah

- Tanpa `BackdropFilter`, Lottie, Rive atau shader, kecuali satu `BackdropFilter` di navigasi bawah (disetujui 28 Desember 2026). Lapisan foto yang bergerak hanya ada di splash.
- Animasi berulang hanya satu, yaitu kilau skeleton. Kilau berhenti saat data tiba atau saat layar tidak terlihat.
- Bungkus bagian yang beranimasi dengan `RepaintBoundary`.
- Hanya animasikan opasitas dan transformasi, kecuali `AnimatedSize` pada bagian buka-tutup, `AnimatedList` pada daftar, dan tombol yang melebar menjadi form.
- Dekode gambar sesuai ukuran tampil (`cacheWidth`/`ResizeImage`). Foto header memakai WebP.
- Pratinjau kamera memakai resolusi `ResolutionPreset.high`, bukan `max`.

### 7.6. Kurangi gerakan

Jika `MediaQuery.disableAnimations` bernilai benar (pengaturan "Hapus animasi" Android):
- Semua perpindahan, pegas dan skala menjadi seketika. `Hero` dimatikan dengan `HeroMode(enabled: false)`.
- Crossfade dipertahankan 100 ms agar perubahan keadaan tetap terlihat.
- Skeleton tampil tanpa kilau. Pembaca layar mendengar "Memeriksa daun…" atau "Memuat…".
- Getar tetap berjalan karena itu umpan balik, bukan gerak.

### 7.7. Yang dilarang

- Garis laser atau pindai bergerak di layar kamera atau saat memeriksa, karena terkesan sebagai progres palsu.
- Lingkaran berputar untuk memuat data, dan persen progres buatan.
- Durasi loading minimum.
- Konfeti, efek memantul, dan animasi kenyal.
- Kartu muncul berurutan di setiap layar. Kemunculan berurutan di animasi splash adalah satu-satunya pengecualian.
- Animasi pembuka lain di luar splash 2,1 detik di bagian 6, misalnya layar intro, durasi minimum tambahan, atau Lottie. Splash itu harus bisa dilewati dengan satu ketukan.

### 7.8. Animasi tambahan (disetujui 28 Desember 2026)

Contoh yang bisa dicoba ada di mockup, bagian "8 · Gerak". Yang sudah ada di Flutter (31 Desember 2026): keluar dari splash, stagger splash, ikon navigasi yang terisi, pegas tombol kamera, dan kilau skeleton kartu lahan. Sisanya menyusul bersama layarnya.

| Animasi | Diterapkan di | Cara kerja | Widget |
|---|---|---|---|
| **Reduce motion** | Seluruh aplikasi | Mengikuti pengaturan "Hapus animasi" di HP, sesuai bagian 7.6. Dikerjakan paling awal karena semua animasi lain bergantung padanya | `MediaQuery.disableAnimations` |
| **Shared element** | Pratinjau → Hasil; foto Riwayat → detail hasil; foto lahan di Beranda atau Lahan → Detail lahan; gambar Info penyakit → Detail penyakit | Foto yang sama membesar ke layar berikutnya selama 400 ms, lalu kembali ke tempatnya selama 300 ms | `Hero`, dengan tag yang menyertakan layar asal supaya lahan yang tampil di Beranda dan Lahan tidak bentrok |
| **Exit animation** | Splash → layar pertama; hapus lahan atau riwayat; tutup sheet, dialog dan snackbar | Kartu yang dihapus memudar dan bergeser 24 dp selama 150 ms. Splash keluar selama 300 ms | `AnimatedList`, `AnimatedSwitcher` |
| **Layout animation** | Buka-tutup bagian di Hasil dan Detail penyakit; tambah, hapus atau urungkan hapus lahan; saringan Riwayat; urutkan langkah di editor admin | Kartu lain bergeser mengisi ruang selama 300 ms, tidak melompat | `AnimatedSize`, `AnimatedList`, `ReorderableListView` |
| **Spring** | Tombol kamera dan rana saat ditekan (skala 0,88); bottom sheet saat dilepas dari geseran; kartu yang digeser di editor admin | Mengikuti kecepatan jari. Sheet menutup bila digeser lebih dari 40% tingginya atau dilepas dengan cepat | `SpringSimulation` |
| **Morph** | "Dengarkan" ↔ "Hentikan"; "Simpan hasil" → "Tersimpan" dengan centang; ikon navigasi garis ↔ terisi; tombol "Tambah lahan" → form lahan | Isi berganti di tempat selama 200–250 ms. Tombol "Tambah lahan" melebar menjadi form selama 300 ms dan menutup selama 200 ms | `AnimatedSwitcher`, `AnimatedContainer`, transisi halaman sendiri |

**Yang sengaja tidak dipakai**
- Stagger di luar splash, termasuk di layar Hasil. Daftar dan hasil yang sering dibuka terasa lambat bila muncul berurutan.
- Pegas yang memantul, karena terkesan main-main di aplikasi yang memberi dugaan penyakit.
- Shared element untuk kartu tanpa foto, karena perubahan ukuran teksnya terlihat pecah.

Semuanya memakai widget bawaan Flutter, tanpa paket tambahan.

---

## 8. Aturan konsistensi

**Bahasa dan teks**
- Pakai kata yang sama untuk hal yang sama:

  | Pakai | Jangan pakai |
  |---|---|
  | periksa | deteksi, scan |
  | hasil | prediksi, output |
  | Skor model | akurasi, persen kepastian |
  | Lahan | kebun, petak |
  | Panduan | konten |

  Kata "konten" hanya dipakai di layar admin.
- Nama kondisi selalu persis: **Bercak cokelat, Blas daun, Hawar Daun, Daun sehat**.
- Tombol berbentuk kata kerja + benda: "Simpan hasil", "Tambah lahan", "Foto ulang". Jangan "OK" atau "Ya" saja.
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

- Target sentuh minimal 48 × 48 dp dengan jarak minimal 8 dp. Rana kamera 72 dp dan tombol kamera navigasi 48 dp.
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
| Material Symbols Rounded | Sudah ada: `assets/fonts/IkonSipadi.ttf` | Apache 2.0, lisensi di `assets/fonts/IkonSipadi-LICENSE.txt` |
| Fluent Emoji 3D (20 berkas) | Sudah ada di `docs/mockup/aset/fluent/` | MIT. Perkecil ke 128 px sebelum masuk APK |
| Foto beranda (header, lahan, thumbnail) | Sudah ada untuk mockup di `docs/mockup/aset/foto/` | Unsplash dan Wikimedia Commons; sumber di bawah tabel ini. Sebelum masuk APK, unduh ulang dalam ukuran 1080 px |
| Logo SIPADI | Sudah ada di `docs/mockup/aset/logo/`: `logo-sipadi.svg`, `tanda-sipadi.svg`, `tulisan-sipadi.svg`, `tulisan-sipadi-putih.svg` | Perlu diekspor ke adaptive icon Android (lapisan depan, lapisan belakang dan monokrom) |
| Splash | Sudah ada di `docs/mockup/aset/splash/`: `langit.webp`, `sawah.webp`, `kabut.webp` | Sudah disalin ke `assets/gambar/splash/` |
| Gambar referensi 4 kondisi | Satu per kondisi di `docs/mockup/aset/foto/` | Foto blas hanya 163 × 252 piksel, perlu diganti dengan foto berlisensi yang lebih besar |
| Konten panduan awal | Disusun dari Tabel 2.2 proposal | Sebaiknya dibaca penyuluh sebelum dipakai petani |

**Sumber foto dan ikon.** Atribusi ini ditampilkan di S23 Tentang aplikasi. Unsplash License tidak mewajibkan atribusi, tetapi nama fotografer tetap dicantumkan sebagai sopan santun. Fluent Emoji (MIT) wajib menyertakan teks lisensinya.

| Berkas | Sumber | Pembuat | Lisensi |
|---|---|---|---|
| `splash/langit.webp`, `splash/sawah.webp` | commons.wikimedia.org, "File:Pemandangan terasering di bawah gunung pagi hari.jpg" (Bengkulu Utara) | RahmadHimawan Photography | CC BY-SA 4.0. Wajib menyebut nama, lisensi dan bahwa foto diubah. Foto hasil olahan juga berlisensi CC BY-SA 4.0 |
| `header-sawah.webp` | unsplash.com/photos/y8AMHJMRdBA (Penebel, Tabanan, Bali) | Polina Kocheva | Unsplash License |
| `lahan-sawah-lor.webp` | unsplash.com/photos/k5xKNM10CKE | Winston Chen | Unsplash License |
| `lahan-sawah-kidul.webp` | unsplash.com/photos/gjXJO-hb2U0 | Deepavali Gaind | Unsplash License |
| `aset/fluent/*.png` | Microsoft Fluent Emoji 3D | Microsoft | MIT |
| `daun-bercak.webp` | commons.wikimedia.org, "File:Bipolaris oryzae.jpg" | GarryMann | Domain publik |
| `daun-blas.webp` | commons.wikimedia.org, "File:Rice blast.jpg" | USDA | Domain publik |
| `daun-hawar.webp` | commons.wikimedia.org, "File:Bacterial blight of rice.jpeg" | Donald Groth, LSU AgCenter, Bugwood.org | CC BY 3.0 US. Wajib menyebut nama dan bahwa foto dipotong |
| `daun-sehat.webp` | commons.wikimedia.org, "File:Oryza sativa at Kadavoor.jpg" | © 2009 Jee & Rani Nature Photography | CC BY-SA 4.0. Wajib menyebut nama dan bahwa foto dipotong |
| `aset/avatar/*.svg` (enam avatar petani) | Gambar sendiri | Pemilik proyek | Bebas dipakai |

Referensi dari Dribbble tidak bisa diambil karena situs itu menolak akses otomatis. Flutter Library juga tidak punya template pertanian atau cuaca; satu-satunya yang relevan adalah komponen BottomNavBar gratis.

---

## 11. Hal yang masih terbuka

1. Tema gelap: ditunda. Perlu dikonfirmasi apakah boleh di luar cakupan TA.
2. Foto beranda: untuk sementara memakai foto Unsplash (bagian 10). Bila nanti ada foto sawah sendiri, foto itu lebih baik dipakai.
3. Nama builder transisi halaman Flutter perlu dicek pada versi Flutter 3.41.
4. Mockup HTML belum diuji pada skala teks 200%. Uji di Flutter nanti mengikuti bagian 9.
5. Uji kemudahan dengan petani (PRD 9) dapat mengubah urutan beranda. Desain ini titik awal, bukan hasil uji.
