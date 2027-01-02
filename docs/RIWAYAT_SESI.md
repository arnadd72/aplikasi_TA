# Riwayat sesi pengembangan SIPADI

Dokumen ini merangkum percakapan pengembangan SIPADI bersama Claude, supaya pekerjaan bisa dilanjutkan tanpa membaca ulang chat. Isinya keputusan, status terakhir dan langkah berikutnya. Detail teknis tiap tugas ada di riwayat git dan di rencana `docs/superpowers/plans/`.

## Dokumen acuan

| Dokumen | Fungsi |
|---|---|
| `docs/PRD_SIPADI_Draf_0.11.md` | PRD yang mengikat. Perilaku aplikasi mengikuti dokumen ini (isi terakhir versi 0.12, nama berkas tetap). |
| `docs/DESAIN_UIUX_SIPADI.md` | Desain UI/UX: token warna, tipografi, gerak, tiap layar. Tampilan mengikuti dokumen ini. |
| `docs/mockup/sipadi-mockup.html` | Mockup HTML yang menjadi acuan visual. |
| `docs/referensi/desain-referensi-1.png` | Gambar referensi pilihan pengguna ("bikin kek gini persis sama"). |
| `docs/superpowers/plans/2026-12-16-fondasi-beranda.md` | Rencana 1 (sudah selesai). |
| `PRODUCT.md` | Ringkasan produk dan pengguna. |

`docs/PRD.md` bukan acuan. Pengguna menegaskan PRD yang dipakai adalah `PRD_SIPADI_Draf_0.11.md`.

## Linimasa

**14 Desember 2026.** Aplikasi lama di `D:\TUGAS AKHIR\aplikasi TA` ditinggalkan. Proyek dibangun ulang dari nol di `D:\TUGAS AKHIR\padi app` (paket `padi_scan`, org `id.ac.telkomuniversity`, Android saja). Kode dan aset lama tidak boleh disalin kecuali diminta.

**15 Desember 2026.** Arah desain dipilih dari gambar referensi milik pengguna. Tiga arah buatan Claude ditolak. Desain lengkap ditulis di `DESAIN_UIUX_SIPADI.md` beserta mockup. Selisih antara referensi dan PRD diputuskan di tabel §2 dokumen desain.

**16 Desember 2026.**

- Logo baru (bulir padi emas di dalam bingkai pindai mint) dan animasi splash 1 detik selesai didesain.
- Implementasi dibagi menjadi tujuh rencana. Rencana 1 (fondasi dan Beranda) dikerjakan langsung oleh Claude dalam tujuh tugas, masing-masing dengan tes yang ditulis lebih dulu.
- Review akhir oleh reviewer independen menemukan 0 masalah kritis dan 4 masalah penting. Dua temuan kecil juga dinaikkan menjadi penting. Keenamnya diperbaiki dengan tes.
- Branch di-merge ke `main`, lalu di-force push ke `github.com/arnadd72/aplikasi_TA`. Isi lama repo itu diganti seluruhnya atas permintaan pengguna.

**28 Desember 2026. Revisi mockup, belum di-commit, menunggu pengguna menyatakan "fix".**

- Logo baru (malai 12 bulir dengan dua daun pita, mengikuti gambar referensi `D:\TUGAS AKHIR\ref logo padi.jpeg`), tulisan logo baru, dan splash 2,1 detik dengan foto sawah.
- Semua pemuatan data memakai skeleton. Animasi tambahan disetujui (dokumen desain §7.8); stagger hanya di splash.
- Kalimat sambutan menjadi "Daun sehat, panen selamat." Batas foto memakai gelombang di S00 dan sudut membulat di layar lain.
- Navigasi bawah menjadi bilah kaca cair melayang setinggi 56 dp. Tombol kamera 48 dp, ikon kamera biasa, sejajar di dalam bilah. Strip foto sawah di belakang navbar pada layar lain sempat dicoba lalu dibuang atas permintaan pengguna.
- Tulisan "WeatherAPI.com" dihapus dari layar cuaca dan tinggal di Profil, Tentang aplikasi. Paket gratisnya mewajibkan atribusi. PRD disesuaikan.
- Kode Flutter belum mengikuti semua perubahan di atas. Setelah mockup fix, urutannya: Figma (di bawah wireframe, berkas SIPADI - Wireframe), lalu implementasi Flutter.

**31 Desember 2026. Desain "Beranda dan mulai" masuk ke Flutter dan Figma.**

- Pengguna meminta bagian 1 mockup (Splash, S00, S01, lembar Lainnya, S01 offline) diterapkan di Flutter, dijalankan di HP, lalu dibuat di Figma di bawah wireframe.
- Sudah dicoba di Redmi Note 10S (Android 13, build profile): splash, Beranda, lembar Lainnya, pindah tab, kamera, tombol Kembali, dan ikon aplikasi. Chip Offline baru diuji lewat tes otomatis.
- Dua masalah hanya muncul di HP dan sudah diperbaiki: sebagian ikon hilang karena font variabel rusak saat dipangkas (kini memakai `IkonSipadi.ttf`), dan awal splash terlewat (kini menunggu frame pertama).
- Lima layar sudah ada di berkas Figma SIPADI - Wireframe sebagai lapisan yang bisa diedit (node 24:2, 24:89, 24:177, 24:386, 24:613). Kuota MCP paket Starter habis sebelum layar dipindah, jadi posisinya masih di kanan wireframe (x 1294, y 0). Tujuannya x 0, y 3132.

## Status saat ini (31 Desember 2026)

- **Git:**
  - `main` sama dengan `origin/main` di GitHub (31 Desember 2026).
  - Semua commit atas nama `arnadd72`, tanpa trailer Claude.
  - Isi lama GitHub (commit `708348b`) disimpan di ref lokal `refs/cadangan/aplikasi-ta-lama`.
- **Tes:** 77 tes lulus dan `flutter analyze` bersih. APK profile berhasil dibangun dan dipasang di HP.
- **Sudah jadi:**
  - Tema dan token desain, font Plus Jakarta Sans, ikon Material Symbols.
  - Format tanggal, luas, cuaca dan sapaan.
  - Basis data SQLite dengan tabel profil.
  - Layar Sambutan (nama panggilan opsional, bisa dilewati).
  - Kerangka navigasi bawah lima slot dengan tombol kamera di tengah.
  - Beranda sesuai referensi: header foto sawah, kartu cuaca, menu utama, daftar lahan.
  - Nama aplikasi SIPADI, ikon adaptif, dan splash 2,1 detik di Flutter.
  - Layar pesan bila data lokal gagal dibuka.
- **Masih tiruan (stub):**
  - Data cuaca selalu "tanpa lokasi"; diisi di rencana 6.
  - Daftar lahan selalu kosong; diisi di rencana 3.
  - Tab Lahan, Riwayat, Profil dan layar lain masih "Bagian ini sedang dibuat."
- **Belum diuji:** HP RAM 2 GB, Android 16, dan navigasi tiga tombol di perangkat asli.

## Sesi 31 Desember 2026, lanjutan: desain periksa, hasil, info penyakit dan Profil

**Status:** sudah di-commit dan di-push ke `main`.

- **Mockup:** S02–S08, S15, S16, S20 dan S21 dirancang ulang. S02 dan S04 mengikuti contoh layar dari pengguna. Isi panduan memakai Tabel 2.2 proposal, dan judul sumber karangan sudah dihapus.
- **Info penyakit tanpa memeriksa daun:** pengguna meminta panduan dari admin bisa dibaca tanpa memotret daun. Jalurnya menu Penyakit di Beranda. Pengerjaannya dipindah dari rencana 5 ke rencana 2.
- **Aplikasi:** avatar baru yang tajam, dan avatar beserta nama bisa diketuk untuk membuka Profil. Sudah dipasang dan dicoba di HP. Isi layar Profil di aplikasi masih "Bagian ini sedang dibuat."
- **Audit tampilan (diperbaiki):** judul "Menu utama" kini dikenali pembaca layar sebagai judul, dan kartu cuaca sebagai tombol.
- **Audit tampilan (belum diperbaiki):**
  - Ikon menu Lahan dan Penyakit serta ikon hujan dan angin buram.
  - Kartu lahan terlihat bisa diketuk tetapi belum membuka apa pun (rencana 3).
  - Garis tepi tombol dan kolom isian terlalu tipis kontrasnya, sekitar 1,4:1 dari anjuran 3:1.
  - Teks "Perlu internet dan lokasi" di kartu cuaca berkontras 4,46:1, sedikit di bawah 4,5:1.
  - Teks navigasi bawah berhenti membesar pada skala 1,3.
- **Sisa di mockup:** daun gambar CSS masih dipakai di Riwayat, Detail lahan dan admin. Contoh pemeriksaan 15 Desember di sana masih tertulis Blas daun, sedangkan S05 memakai Bercak cokelat.

## Sesi 31 Desember 2026, malam: deteksi penyakit (rencana 2)

**Status:** ada di cabang lokal `deteksi-penyakit`, belum digabung ke `main` dan belum di-push. Kedelapan tugas selesai.

- **Model di HP:** 928 foto uji dijalankan di Redmi Note 10S (Android 13, build profile). Hasilnya 900 benar (97,0%), rata-rata 136 ms per foto. Di laptop juga 900 benar. Kelas hasil HP sama dengan acuan pada 926 dari 928 foto, dan selisih skor terbesar 0,1674.
- **Yang sudah jadi di aplikasi:** kamera, galeri, panduan foto, pratinjau dengan penilaian mutu foto, hasil pemeriksaan (penyakit, daun sehat, belum dikenali, gagal), simpan hasil, serta Info penyakit dan detailnya. Semuanya berjalan tanpa internet.
- **Yang masih halaman "sedang dibuat" saat itu:** Lahan, Riwayat, Profil, Cuaca dan Tentang aplikasi. Hasil yang disimpan belum bisa dilihat lagi sampai Riwayat dibuat.
- **Ikon Beranda** diganti ilustrasi 3D Fluent yang tajam.
- **Tes:** 197 tes lulus, satu dilewati (uji 928 foto, perlu variabel `SIPADI_FOTO_UJI`). `flutter analyze` bersih.
- **APK:** sekitar 63,5 MB (build profile, arm64). Semua pustaka arm64 di dalamnya sudah selaras halaman memori 16 KB.
- **Alur dicoba di HP (Redmi Note 10S, mode pesawat, 1 Januari 2027):** satu foto per kondisi dari galeri dikenali benar, dan hasil yang disimpan tetap ada setelah aplikasi ditutup paksa. Kamera, "Foto ulang", Kembali di tengah pemeriksaan, izin kamera ditolak, dan "Buka pengaturan" juga berjalan. Data uji sudah dihapus dari HP.
- **Keterbatasan model:** model hanya mengenal empat kondisi daun, jadi foto bukan daun bisa lolos. Foto kardus ditolak ("belum dapat dikenali"), tetapi foto layar bukti pembayaran dinilai Blas daun dengan skor 79%. Pengingat "Pemeriksaan hanya untuk daun padi" di layar hasil karena itu penting, dan hal ini layak ditulis di bab keterbatasan laporan.
- **Belum diuji di HP:** memotret daun padi sungguhan dengan kamera, lampu, dan aplikasi yang dimatikan Android saat galeri terbuka.
- **Masih sementara:** batas foto gelap, terang dan buram. Perlu foto lapangan untuk menetapkannya.
- **Sebelum dipakai petani:** keempat panduan sebaiknya dibaca penyuluh (PPL atau POPT).

## Sesi 1 Januari 2027: halaman Profil (S20)

**Status:** ada di cabang lokal `layar-profil`, lanjutan dari `deteksi-penyakit`. Belum digabung ke `main` dan belum di-push.

- **Berfungsi:** kepala foto dengan avatar, "Ubah nama" lewat lembar di atas papan ketik, dan ukuran teks Normal (1,0), Besar (1,2) atau Terbesar (1,4) untuk seluruh aplikasi. Skala itu dikalikan skala HP dan dibatasi 2,0. Keduanya tersimpan di SQLite.
- **Enam avatar petani:** gambar buatan sendiri dengan satu gaya. Dipilih dengan mengetuk avatar di Profil, dan tampil juga di Beranda. Sumber SVG ada di `docs/mockup/aset/avatar/`.
- **Basis data naik ke skema 4:** kolom `ukuran_teks` (skema 3) dan `avatar` (skema 4) di tabel `profil`. Pembaruan dari skema 2 ke 3 sudah dicoba di HP; nama dan panduan tetap ada. Pembaruan 3 ke 4 baru lewat tes otomatis.
- **Baris yang membuka halaman "sedang dibuat":** Perbarui konten, Cadangkan data, Pulihkan data dan Tentang aplikasi.
- **Bagian "Suara" belum ditampilkan** karena TTS belum dibuat.
- **Tes:** 227 tes lulus, satu dilewati. `flutter analyze` bersih.
- **Dicek di HP:** tampilan Profil sesuai mockup. Nama yang tampil dua kali saat halaman digulir sudah diperbaiki sesudahnya.
- **Dicek di HP (1 Januari 2027):** ganti nama, ukuran teks Terbesar, pilih avatar, dan nama yang tidak lagi tampil dobel. Setelan tetap ada setelah aplikasi ditutup paksa. Pembaruan basis data dari skema 3 ke 5 juga berjalan di HP.
- **Figma belum diperbarui:** kuota MCP paket Starter (20 panggilan per bulan) habis. Berkas siap kirim ada di `D:\TUGAS AKHIR\desain_figma`: 19 layar periksa, info penyakit dan Profil, serta 3 layar Beranda yang ikonnya sudah baru.

## Sesi 1 Januari 2027: halaman Riwayat (S12)

Cabang lokal `layar-riwayat`, bertumpu di atas `layar-profil`. Belum digabung ke `main` dan belum di-push.

- **Berfungsi:** daftar hasil per hari dari yang terbaru, saringan Tanggal dan Kondisi, keadaan kosong dengan tombol "Periksa daun", keadaan gagal dengan "Coba lagi", serta skeleton.
- **Detail hasil lama** memakai versi panduan saat hasil disimpan, bukan panduan terbaru (PRD bagian panduan). Foto membesar dari baris ke kepala layar.
- **Hapus** ada di detail, dengan konfirmasi. Salinan foto di aplikasi ikut terhapus; foto di galeri tidak disentuh.
- **Setelah "Simpan hasil"**, pesan "Hasil tersimpan" sekarang punya tombol "Lihat" ke Riwayat.
- **Belum ada saat itu:** pencarian dan saringan Lahan (menyusul di cabang `layar-lahan`) serta ekspor PDF.
- **Tes:** 251 tes lulus, satu dilewati. `flutter analyze` bersih. Skema basis data tidak berubah.
- **Dicek di HP (1 Januari 2027):** daftar, pencarian, saringan lahan, hasil kosong, membuka hasil lama, ganti lahan, dan hapus hasil. Saringan Tanggal dan Kondisi belum dicoba di HP, baru lewat tes otomatis.

## Sesi 1 Januari 2027: halaman Lahan (S17 sampai S19)

Cabang lokal `layar-lahan`, bertumpu di atas `layar-riwayat`. Belum digabung ke `main` dan belum di-push.

- **Lahan:** daftar kartu, detail, form tambah dan ubah, serta hapus dengan konfirmasi. Hanya nama yang wajib. Foto bisa dari kamera atau galeri.
- **Beranda:** kartu lahan membuka detail, dan "Tambah lahan" langsung membuka form.
- **Pemeriksaan:** di pratinjau foto, petani bisa memilih lahan (opsional). Pilihan itu diingat selama aplikasi terbuka.
- **Riwayat:** nama lahan di baris, saringan Lahan, pencarian, dan mengaitkan atau mengganti lahan dari detail hasil.
- **Menghapus lahan tidak menghapus pemeriksaannya.** Hasilnya menjadi "Tanpa lahan".
- **Basis data naik ke skema 5:** tabel `lahan` baru. Pembaruan 4 ke 5 baru lewat tes otomatis.
- **Bahasa:** teks bawaan Flutter, misalnya kalender, sekarang berbahasa Indonesia (`flutter_localizations`).
- **Belum ada:** lokasi lahan (menunggu Cuaca) dan ekspor PDF.
- **Batas yang diketahui:** bila Android mematikan aplikasi saat petani memotret dari form lahan, foto itu dibuka di layar Periksa saat aplikasi dibuka lagi.
- **Tes:** 293 tes lulus, satu dilewati. `flutter analyze` bersih. Jalankan `beranda_golden_test.dart` utuh dalam satu proses, karena gambar "lahan kosong" bisa bergeser satu piksel bila urutan tesnya berubah.
- **Dicek di HP (1 Januari 2027):** pembaruan basis data ke skema 5 dengan profil dan empat panduan tetap ada, halaman Lahan kosong, form tambah dan ubah lahan, dialog "Buang isian ini?", daftar, detail, kartu lahan di Beranda, memilih lahan sebelum memeriksa daun, daftar pemeriksaan di detail lahan, dan hapus lahan (riwayatnya tetap ada). Semuanya sesuai.
- **Temuan yang belum diperbaiki:** pemilih foto Android meninggalkan salinan foto di folder cache aplikasi. Salinan itu tidak ikut terhapus saat hasil atau lahan dihapus, padahal dialognya menyebut salinan foto dihapus dari aplikasi.
- Data uji sudah dihapus dari HP. Nama, ukuran teks dan avatar dikembalikan seperti semula.

## Sesi 1 Januari 2027: menuju rilis

Keempat cabang di atas sudah digabung ke `main` dan di-push (`2e3786f`) atas permintaan pengguna. Pekerjaan berikutnya ada di cabang `menuju-rilis`. Cabang itu di-push sampai `1212a39` atas permintaan pengguna; commit sesudahnya masih lokal.

- **Permintaan pengguna:** aplikasi dibuat sampai siap dipasang petani. Firebase memakai proyek baru, cuaca diatur sampai benar-benar jalan, lalu seluruh desain dikirim ke Figma paling akhir.
- **Mockup:** gambar daun buatan AI di halaman admin diganti foto daun asli.
- **Cuaca (S14):** layar, kartu Beranda, pilih wilayah, dan simpanan offline. Perantara Cloudflare ada di `server/cuaca/`, tetapi belum dipasang. Selama itu cuaca tampil "belum tersedia". Basis data naik ke skema 6 (`cache_cuaca` dan `pengaturan`).
- **Suara:** tombol "Dengarkan" di hasil dan info penyakit, serta kecepatan bicara di Profil.
- **Cadangkan dan pulihkan (S21, S22):** ZIP berisi data, foto dan panduan. Isi berkas diperiksa dulu, dan data lama tetap utuh bila pemulihan gagal.
- **Tentang (S23):** versi, sumber, dan lisensi. Lima ketukan pada versi membuka Mode admin.
- **Riwayat:** ekspor PDF mengikuti saringan yang sedang aktif.
- **Diperbaiki setelah uji di HP:** hasil yang pernah dihapus lalu dipulihkan dari cadangan kini tampil lagi di Riwayat.
- **Salinan foto di cache** yang dulu tertinggal sekarang dibersihkan.
- **Persiapan rilis:** kunci rilis dibaca dari `android/key.properties`, yang tidak ikut git. Tanpa berkas itu APK tidak bertanda tangan; kunci debug tidak lagi dipakai untuk rilis. Cadangan otomatis Google dimatikan. Langkahnya ada di `docs/RILIS.md`, dan draf privasi di `docs/KEBIJAKAN_PRIVASI.md`.
- **Foto panduan:** paling banyak tiga per penyakit, sesuai permintaan pengguna. Tiap foto bertanda Gejala atau Penanganan.
- **Pembaruan panduan:** aplikasi memeriksa versi baru saat dibuka dan saat internet kembali, serta lewat "Perbarui konten" di Profil. Panduan lama tetap dipakai sampai teks dan semua gambarnya lengkap.
- **Mode admin (A01 sampai A05):** masuk, dasbor, editor, pratinjau dan publikasi, riwayat dan pemulihan. Kodenya selesai dan diuji dengan server tiruan. Server sungguhan belum ada.
- **Perantara** kini juga meneruskan gambar panduan dari Google Drive, supaya kunci Drive tidak ada di aplikasi.
- **Firebase** dipasang tanpa `google-services.json`. Nilainya dibaca dari `konfigurasi.json` saat membangun. Kotlin naik ke 2.3.0 karena pustaka Firebase memerlukannya.
- **Tes:** 423 tes lulus, satu dilewati. Tes perantara: 10 lulus.
- **Dicek di HP dengan build rilis:** Beranda, Riwayat, kamera, model (foto bukan daun ditolak), suara, dan halaman Cuaca sebelum wilayah dipilih. Cadangan, pemulihan, PDF, Tentang dan Lisensi dicek dengan build profile.
- **Build rilis dengan Firebase** dipasang di HP dan berjalan: Beranda, Profil, Tentang, dan info penyakit. Mode admin menampilkan "belum tersedia" karena alamat server belum ada.
- **Figma:** kuota MCP paket gratis masih habis per 1 Januari 2027. Seluruh layar sudah disiapkan dalam empat berkas di `D:\TUGAS AKHIR\desain_figma`, tinggal dikirim.
- **Belum dicek:** masuk admin, aturan Firestore, unggah Drive dan pembaruan panduan dengan server sungguhan, cuaca sungguhan, GPS, daun asli lewat kamera pada build rilis, dan HP dengan RAM 2 GB.

## Sesi 2 Januari 2027: server hidup, desain di Figma, pengujian menyeluruh

- **Server sungguhan hidup:** Firestore di Jakarta dengan aturan akses, perantara Cloudflare untuk cuaca dan gambar panduan, serta kunci Drive di sisi perantara. Nilainya ada di `konfigurasi.json` yang diabaikan git.
- **Pengujian menyeluruh** sebelum rilis tercatat di `docs/PENGUJIAN.md`: 431 tes otomatis lulus, 44 dari 47 langkah di HP berhasil. Versi Word dengan tangkapan layar ada di `D:\TUGAS AKHIR\dokumentasi_uji`.
- **Diperbaiki selama pengujian:** papan ketik yang muncul lagi, nama varietas yang terpotong, dan nama cuaca berbahasa Inggris. Varietas dan umur tanaman kini tampil di hasil pemeriksaan. Admin diperingatkan saat meninggalkan dasbor tanpa keluar.
- **Figma:** ke-37 layar sudah masuk sebagai satu papan "SIPADI - Desain Lengkap (37 layar)" (node `31:2`) di bawah wireframe, pada berkas yang ditunjuk pengguna. Tebal huruf masih perlu dikembalikan dengan `desain_figma/perbaiki_tebal_huruf.js` saat kuota MCP tersedia.
- **Mode admin dengan akun uji:** masuk, simpan draf, terbit teks (Daun sehat versi 1) dan sampainya perubahan ke tampilan petani berhasil. Terbit dengan foto (versi 2), pulihkan versi, terbit ulang bersih (versi 4) dan keluar admin juga berhasil. Izin Google masih mode uji: akun pengunggah harus terdaftar sebagai penguji; "Publish app" menunggu alamat beranda dan kebijakan privasi di halaman Branding.
- **Belum diuji:** aturan Firestore untuk akun yang masuk tetapi bukan admin, pemasangan di HP lain, dan APK dengan kunci rilis.

## Langkah berikutnya

**Per 2 Januari 2027, menunggu pengguna:** mengganti sandi admin, mencoba masuk admin dan menerbitkan satu foto, membuat kunci rilis menurut `docs/RILIS.md` bagian 1 beserta OAuth client untuk SHA-1-nya, mengisi kontak di `docs/KEBIJAKAN_PRIVASI.md`, dan meminta penyuluh membaca keempat panduan. Daftar di bawah ini berasal dari sesi sebelumnya; Firebase, cuaca dan kunci Drive sudah selesai.

**Menunggu pengguna:**
- `firebase login --reauth`, untuk mode admin dan pembaruan panduan;
- kunci WeatherAPI dan login Cloudflare, untuk cuaca dan gambar panduan;
- pengaturan OAuth dan kunci Google Drive, untuk unggah foto admin;
- pembuatan kunci rilis menurut `docs/RILIS.md`.

**Sesudah itu:** pasang server menurut `docs/RILIS.md` bagian 2, isi `konfigurasi.json`, uji dengan dua HP, lalu kirim desain lengkap ke Figma.

**Urutan lama, untuk arsip:**

1. **Rencana 2: deteksi penyakit dan info penyakit.** Selesai di cabang `deteksi-penyakit`; gabung ke `main` bila pengguna setuju.
2. **Rencana 4–7** (lahan sudah selesai), masing-masing perlu rencana tersendiri:
   - ekspor PDF riwayat;
   - suara (TTS) dan sinkronisasi panduan;
   - cuaca (WeatherAPI);
   - cadangan data dan admin (halaman Profil sudah ada di cabang `layar-profil`).
3. **Uji di perangkat.** Bila Android SDK meminta lisensi, jalankan `flutter doctor --android-licenses` secara interaktif.

## Hal terbuka

- **Folder `D:\TUGAS AKHIR\aplikasi TA` belum diputuskan:** dihapus atau disimpan. Folder itu masih punya perubahan yang belum di-commit dan tidak pernah sampai ke GitHub: README.md, AndroidManifest.xml dan assets/models/model_manifest.json.
- **Ikon menu di `assets/gambar/ref`** perlu digambar ulang dalam resolusi tinggi.
- **Perubahan PRD 0.11 → 0.12** (pembagian lima tahap di bagian 12) ikut masuk ke commit `940fea3` "feat: basis data lokal dan profil petani". Kemungkinan itu suntingan pengguna sendiri yang terbawa. Riwayat commit tidak diubah.
- **Temuan kecil dari review yang ditunda:**
  - Nama "Petani" berkedip sebentar sebelum nama asli muncul.
  - `ProfilSqlite.simpan` diam saja kalau baris profil hilang.
  - Foto header agak buram di HP 2x.
  - Kartu cuaca sekitar 6% lebih abu dari mockup.
  - Sapaan dan "Hari ke-N" tidak diperbarui saat aplikasi dilanjutkan.
  - `formatLuas(9999.6)` menghasilkan "10.000 m²", bukan "1 ha".
  - Belum ada tes Kembali dari Beranda, Riwayat dan Profil.
  - Golden test dirender dengan font Windows, sehingga akan gagal di CI Linux.

## Aturan kerja yang disepakati

- **Perilaku dan tampilan:** perilaku mengikuti PRD, tampilan mengikuti dokumen desain dan referensi.
- **Git:**
  - Commit hanya atas nama `arnadd72`.
  - Jangan menambahkan Co-Authored-By atau atribusi Claude. Pengguna tidak ingin Claude tercatat sebagai contributor.
  - Push, force push dan penghapusan folder selalu dikonfirmasi dulu.
- **Kredensial:** tidak ada kredensial yang ditulis langsung di kode.
- **Gaya chat:** singkat, berbahasa Indonesia. Dokumen dan kode ditulis dengan kalimat lengkap.

**2 Januari 2027. Proyek Firebase jadi.**

- **Proyek:** `aplikasi-ta-74a54`, dibuat pengguna di akun Gmail pribadi karena jatah proyek di akun sebelumnya habis. Aplikasi Android `id.ac.telkomuniversity.padi_scan` sudah terdaftar.
- **Database:** Firestore di Jakarta (`asia-southeast2`), perlindungan hapus aktif, aturan akses terpasang. Lokasi dikunci di `firebase.json` karena bawaan Firebase CLI adalah Amerika.
- **Uji tanpa akun:** keempat panduan boleh dibaca satu per satu. Daftar panduan, draf, arsip, aktivitas, data admin, penulisan dan penghapusan ditolak. Aturan untuk admin yang sudah masuk belum diuji.
- **`konfigurasi.json`:** terisi di laptop, kecuali alamat cuaca.
- **Berikutnya:** aktifkan Email/Password, buat akun admin dan dokumen `admins/UID`, pasang perantara cuaca, atur Google Drive, buat kunci rilis, lalu uji dengan HP.

**2 Januari 2027. Server cuaca jalan.**

- **Perantara:** terpasang di Cloudflare pada `https://sipadi-cuaca.sipadi-padi.workers.dev`. Data cuaca dan pencarian wilayah diuji dengan jawaban asli WeatherAPI. Alamat ini ikut terpasang di aplikasi, jadi nama `sipadi-padi` jangan diganti setelah aplikasi dibagikan.
- **Perbaikan:** WeatherAPI memakai 12 kode baru untuk kabut asap dan debu yang tampil dalam bahasa Inggris. Sekarang tampil sebagai Udara kabur, Kabut asap, Berdebu atau Badai debu.
- **Uji:** 424 tes lulus, 1 dilewati, analisis bersih.
- **Catatan:** jangan menjalankan beberapa `flutter test` sekaligus di Windows, karena prosesnya berebut berkas cache dan `sqlite3.dll` lalu macet atau crash. Pakai satu proses: `flutter test -j 6`.
- **Sandi dan kunci:** dicatat pengguna di `rahasia.txt`, yang diabaikan git.
- **Peringatan admin:** kembali dari dasbor tanpa keluar memunculkan dialog "Anda masih masuk sebagai admin" dengan pilihan Tetap masuk dan Keluar, atas permintaan pengguna.
