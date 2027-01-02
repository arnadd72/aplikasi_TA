# Perantara cuaca dan gambar panduan

Aplikasi SIPADI tidak memuat kunci WeatherAPI maupun kunci Google Drive. Aplikasi bertanya ke perantara ini, lalu perantara bertanya ke WeatherAPI atau Google Drive. Semuanya bisa memakai paket gratis.

## Memasang

1. Buat akun di https://www.weatherapi.com lalu salin kuncinya (API Key).
2. Buat akun di https://dash.cloudflare.com.
3. Jalankan dari folder ini:

   ```
   npx wrangler login
   npx wrangler secret put WEATHERAPI_KEY
   npx wrangler deploy
   ```

   Tempel kunci WeatherAPI saat perintah kedua memintanya. Jangan menulisnya di berkas.

   Untuk gambar panduan dari admin, tambahkan `npx wrangler secret put DRIVE_KEY`. Isinya kunci API Google Cloud yang dibatasi hanya untuk Google Drive API. Cuaca tetap berjalan tanpa kunci ini.
4. Perintah terakhir menampilkan alamat seperti `https://sipadi-cuaca.NAMA.workers.dev`. Tulis alamat itu sebagai `SIPADI_CUACA` di `konfigurasi.json`, lalu bangun aplikasinya:

   ```
   flutter build apk --release --dart-define-from-file=konfigurasi.json
   ```

Tanpa alamat itu aplikasi tetap berjalan, tetapi cuaca selalu tampil "belum tersedia".

## Alamat yang dilayani

| Alamat | Isi |
|---|---|
| `/cuaca?lat=-7.46&lon=109.29` | Kondisi kini dan prakiraan tiga hari. Disimpan 10 menit di Cloudflare. |
| `/wilayah?cari=sokaraja` | Nama tempat di Indonesia yang cocok. |
| `/gambar/ID_BERKAS?kunci=KUNCI` | Gambar panduan terbit dari Google Drive, paling besar 5 MB. Disimpan satu hari di Cloudflare. `kunci` hanya perlu bila berkasnya punya resource key. |
| `/` dan `/privasi` | Beranda dan kebijakan privasi untuk layar izin Google. Teks privasinya sama dengan `docs/KEBIJAKAN_PRIVASI.md`. |

## Menguji

```
node --test server/cuaca/worker.test.mjs
```
