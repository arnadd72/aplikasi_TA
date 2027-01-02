# Kebijakan Privasi SIPADI

Berlaku sejak 2 Januari 2027, untuk aplikasi SIPADI versi 1.0.0.

SIPADI membantu petani mengenali penyakit daun padi dari foto. Aplikasi ini tidak meminta akun dan tidak memuat iklan.

## Data yang disimpan di HP Anda

- Nama panggilan, avatar, dan pengaturan tampilan serta suara.
- Foto daun yang hasilnya Anda simpan, hasil pemeriksaan, dan waktunya.
- Data lahan yang Anda isi: nama, foto, luas, varietas, tanggal tanam dan catatan.
- Data cuaca terakhir dan wilayah yang dipakai.

Foto daun diperiksa di dalam HP. Foto, hasil pemeriksaan dan data lahan tidak dikirim ke server SIPADI.

## Data yang dikirim lewat internet

**Pembaruan panduan.** Saat ada internet, aplikasi memeriksa panduan penyakit terbaru di Cloud Firestore milik Google dan mengunduh gambarnya lewat perantara SIPADI di Cloudflare. Aplikasi hanya mengambil panduan. Petani tidak perlu akun, dan data petani tidak dikirim.

**Cuaca.** Cuaca memerlukan internet. Setelah Anda memakai lokasi HP atau memilih wilayah, aplikasi mengirim koordinatnya ke perantara SIPADI di Cloudflare setiap kali cuaca diperbarui, termasuk untuk kartu cuaca di Beranda. Bila Anda mencari nama wilayah, teks itu juga dikirim. Perantara membulatkan koordinat ke sekitar satu kilometer, lalu meneruskannya ke WeatherAPI.com. Nama, foto dan hasil pemeriksaan tidak ikut dikirim.

Seperti layanan internet lainnya, Google dan Cloudflare menerima alamat IP HP Anda. Perantara memakainya untuk membatasi jumlah permintaan.

## Izin yang diminta

| Izin | Kegunaan |
|---|---|
| Kamera | Memotret daun atau lahan. Anda juga bisa memakai foto dari galeri. |
| Lokasi perkiraan | Menampilkan cuaca di sekitar Anda. Anda bisa menolaknya dan memilih wilayah sendiri. |
| Internet | Mengambil data cuaca dan panduan terbaru. |

## Membacakan panduan

Tombol "Dengarkan" memakai layanan suara yang terpasang di HP Anda. Pengolahan teks oleh layanan itu mengikuti kebijakan penyedianya.

## Khusus admin

Bagian ini hanya berlaku untuk pengelola panduan. Petani tidak memerlukannya.

- Email, nama dan kata sandi admin dikelola Firebase Authentication. Email dan nama tersimpan bersama catatan aktivitas dan hanya terlihat oleh admin lain.
- Foto panduan yang diterbitkan diunggah ke Google Drive milik pengelola dan dapat dibuka siapa pun yang memiliki tautannya. Data lokasi dan kamera di dalam foto dibuang sebelum diunggah.
- Aplikasi hanya dapat membuka berkas Drive yang dibuatnya sendiri.
- Aplikasi meminta izin Google Drive `drive.file` hanya saat admin menerbitkan foto. Izin itu dipakai untuk mengunggah foto panduan dan mengatur siapa yang dapat membukanya. Data dari akun Google tidak dijual, tidak dipakai untuk iklan, dan tidak diberikan ke pihak lain.
- Admin dapat mencabut izin itu kapan saja di halaman keamanan akun Google.

## Cadangan

Berkas cadangan ZIP hanya dibuat bila Anda memintanya, dan disimpan di tempat yang Anda pilih. Berkas itu **tidak dikunci dengan kata sandi**. Siapa pun yang memilikinya dapat membuka foto dan data di dalamnya.

## Menghapus data

Hasil pemeriksaan dan lahan dapat dihapus satu per satu. Menghapus aplikasi akan menghapus data di dalam aplikasi. Foto di galeri, PDF dan berkas ZIP yang sudah Anda simpan perlu dihapus sendiri.

## Kontak

Pengembang SIPADI: adminsipadi@gmail.com
