# Rencana: desain "Beranda dan mulai" di Flutter

**Tujuan:** bagian "1 · Beranda dan mulai" di `docs/mockup/sipadi-mockup.html` tampil sama di aplikasi: splash, S00, S01, lembar Lainnya, dan S01 offline tanpa data.

**Spesifikasi:** mockup (ukuran diukur langsung dari Chrome) dan `docs/DESAIN_UIUX_SIPADI.md` bagian 3, 4, 6 dan 7.

**Cara kerja:** dikerjakan langsung di sesi ini, tes dulu lalu kode. Tidak ada commit sebelum diminta.

**Status (31 Desember 2026):** selesai dan sudah dicoba di Redmi Note 10S (Android 13), build profile.

## Batasan
- Kode warna hex hanya di `lib/core/tema/warna.dart`.
- Posisi pada layar 360 × 760 harus sama dengan mockup, selisih paling besar 1 dp.
- Teks 200% tidak boleh overflow. Target sentuh minimal 48 dp.
- Bila "Hapus animasi" aktif, splash dilewati dan kilau skeleton berhenti.

## Tugas
1. **Logo dan aset.** Salin `tanda-sipadi.svg`, `tulisan-sipadi.svg`, `logo-sipadi.svg` dan tiga foto splash ke `assets/`. `LogoSipadi(ukuran)` dan `WordmarkSipadi(tinggi)` memakai SVG baru. `tool/buat_drawable_logo.py` membaca SVG itu untuk ikon aplikasi. Splash sistem berlatar polos `#0A2B27`.
2. **Splash.** `lib/features/pembuka/`: `LayarPembuka(aplikasi: Future<Widget>)` memutar adegan 2,1 detik selagi data dibuka, bisa dilewati dengan ketukan, lalu keluar 300 ms dengan malai mengecil ke logo di header.
3. **S00.** Teks baru, gelombang dua lapis, bidang isian putih bergaris.
4. **S01.** Bidang putih bersudut 28 naik ke atas foto (350, atau 270 tanpa cuaca), kartu cuaca tanpa sumber, penanda Offline, kartu "Daftarkan sawah Anda", skeleton berkilau, dan lembar Lainnya.
5. **Navigasi bawah.** Bilah kaca melayang 56 dp, kamera hijau 48 dp sejajar, ikon garis ke terisi, dan pegas saat kamera ditekan. Cadangan putih 94% saat kontras tinggi.
6. **Periksa.** `flutter analyze`, `flutter test`, bandingkan golden dengan mockup, lalu jalankan di HP.

## Masukan yang mudah terlewat
- Data lokal lambat atau gagal dibuka: splash menunggu di bingkai akhir, lalu menampilkan pesan gagal.
- Layar diketuk sebelum data siap: splash keluar begitu data siap.
- HP pendek 360 × 640 dengan keyboard dan teks 200%: bidang nama tetap terlihat.
- Navigasi tiga tombol (area aman 48 dp): bilah tetap di atas tombol sistem.
- Nama lokasi panjang: chip terpotong dengan elipsis dan tidak menimpa gambar cuaca.

## Sengaja tidak dikerjakan
- Skeleton kartu cuaca (datanya baru ada di rencana cuaca) dan `Hero` foto lahan (layar detail lahan belum ada).
- Pembiasan di tepi bilah kaca (perlu fragment shader).
