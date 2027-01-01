# Kebijakan Privasi SIPADI

> Draf untuk aplikasi petani versi 1.0.0. Isi bagian Kontak sebelum diterbitkan. Perbarui naskah ini bila pembaruan panduan dan mode admin sudah aktif.

SIPADI membantu petani mengenali penyakit daun padi dari foto. Aplikasi ini tidak meminta akun dan tidak memuat iklan.

## Data yang disimpan di HP Anda

- Nama panggilan, avatar, dan pengaturan tampilan serta suara.
- Foto daun yang hasilnya Anda simpan, hasil pemeriksaan, dan waktunya.
- Data lahan yang Anda isi: nama, foto, luas, varietas, tanggal tanam dan catatan.
- Data cuaca terakhir dan wilayah yang dipakai.

Foto daun diperiksa di dalam HP. Foto, hasil pemeriksaan dan data lahan tidak dikirim ke server SIPADI.

## Data yang dikirim lewat internet

Cuaca memerlukan internet. Setelah Anda memakai lokasi HP atau memilih wilayah, aplikasi mengirim koordinatnya ke perantara SIPADI di Cloudflare setiap kali cuaca diperbarui, termasuk untuk kartu cuaca di Beranda. Bila Anda mencari nama wilayah, teks itu juga dikirim. Perantara membulatkan koordinat ke sekitar satu kilometer, lalu meneruskannya ke WeatherAPI.com. Nama, foto dan hasil pemeriksaan tidak ikut dikirim.

Seperti layanan internet lainnya, Cloudflare menerima alamat IP HP Anda. Perantara memakainya untuk membatasi jumlah permintaan.

## Izin yang diminta

| Izin | Kegunaan |
|---|---|
| Kamera | Memotret daun atau lahan. Anda juga bisa memakai foto dari galeri. |
| Lokasi perkiraan | Menampilkan cuaca di sekitar Anda. Anda bisa menolaknya dan memilih wilayah sendiri. |
| Internet | Mengambil data cuaca. |

## Membacakan panduan

Tombol "Dengarkan" memakai layanan suara yang terpasang di HP Anda. Pengolahan teks oleh layanan itu mengikuti kebijakan penyedianya.

## Cadangan

Berkas cadangan ZIP hanya dibuat bila Anda memintanya, dan disimpan di tempat yang Anda pilih. Berkas itu **tidak dikunci dengan kata sandi**. Siapa pun yang memilikinya dapat membuka foto dan data di dalamnya.

## Menghapus data

Hasil pemeriksaan dan lahan dapat dihapus satu per satu. Menghapus aplikasi akan menghapus data di dalam aplikasi. Foto di galeri, PDF dan berkas ZIP yang sudah Anda simpan perlu dihapus sendiri.

## Kontak

[Nama dan alamat email pengembang, diisi sebelum diterbitkan]
