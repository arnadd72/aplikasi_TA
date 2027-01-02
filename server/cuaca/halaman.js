// Beranda dan kebijakan privasi yang diminta layar izin Google.
// Isi privasi sama dengan docs/KEBIJAKAN_PRIVASI.md; tesnya menjaga keduanya sejalan.
const bungkus = (judul, isi) => `<!doctype html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${judul}</title>
<style>
body{font:1.0625rem/1.65 system-ui,sans-serif;max-width:40rem;margin:0 auto;padding:1.5rem;color:#1b211d;background:#fff}
h1,h2{line-height:1.25;color:#1e5b2a}h2{margin-top:2rem}a{color:#1e5b2a}
table{border-collapse:collapse;width:100%}th,td{border:1px solid #cfd8d2;padding:.5rem;text-align:left;vertical-align:top}
</style>
</head>
<body>
${isi}
</body>
</html>
`;

export const BERANDA = bungkus('SIPADI, Sistem Identifikasi Penyakit Padi', `<h1>SIPADI</h1>
<p><strong>Sistem Identifikasi Penyakit Padi</strong> adalah aplikasi Android untuk membantu petani mengenali penyakit daun padi dari foto.</p>
<ul>
<li>Memeriksa foto daun di dalam HP, juga tanpa internet.</li>
<li>Panduan penanganan dengan gambar dan suara.</li>
<li>Catatan lahan, riwayat pemeriksaan dan cuaca setempat.</li>
</ul>
<p>Admin kelompok tani dapat menerbitkan foto panduan. Untuk itu SIPADI meminta izin Google Drive yang hanya mencakup berkas buatan aplikasi sendiri.</p>
<p><a href="/privasi">Kebijakan privasi</a></p>
<p>Kontak: adminsipadi@gmail.com</p>`);

export const PRIVASI = bungkus('Kebijakan Privasi SIPADI', `<h1>Kebijakan Privasi SIPADI</h1>
<p>Berlaku sejak 2 Januari 2027, untuk aplikasi SIPADI versi 1.0.0.</p>
<p>SIPADI membantu petani mengenali penyakit daun padi dari foto. Aplikasi ini tidak meminta akun dan tidak memuat iklan.</p>
<h2>Data yang disimpan di HP Anda</h2>
<ul>
<li>Nama panggilan, avatar, dan pengaturan tampilan serta suara.</li>
<li>Foto daun yang hasilnya Anda simpan, hasil pemeriksaan, dan waktunya.</li>
<li>Data lahan yang Anda isi: nama, foto, luas, varietas, tanggal tanam dan catatan.</li>
<li>Data cuaca terakhir dan wilayah yang dipakai.</li>
</ul>
<p>Foto daun diperiksa di dalam HP. Foto, hasil pemeriksaan dan data lahan tidak dikirim ke server SIPADI.</p>
<h2>Data yang dikirim lewat internet</h2>
<p><strong>Pembaruan panduan.</strong> Saat ada internet, aplikasi memeriksa panduan penyakit terbaru di Cloud Firestore milik Google dan mengunduh gambarnya lewat perantara SIPADI di Cloudflare. Aplikasi hanya mengambil panduan. Petani tidak perlu akun, dan data petani tidak dikirim.</p>
<p><strong>Cuaca.</strong> Cuaca memerlukan internet. Setelah Anda memakai lokasi HP atau memilih wilayah, aplikasi mengirim koordinatnya ke perantara SIPADI di Cloudflare setiap kali cuaca diperbarui, termasuk untuk kartu cuaca di Beranda. Bila Anda mencari nama wilayah, teks itu juga dikirim. Perantara membulatkan koordinat ke sekitar satu kilometer, lalu meneruskannya ke WeatherAPI.com. Nama, foto dan hasil pemeriksaan tidak ikut dikirim.</p>
<p>Seperti layanan internet lainnya, Google dan Cloudflare menerima alamat IP HP Anda. Perantara memakainya untuk membatasi jumlah permintaan.</p>
<h2>Izin yang diminta</h2>
<table><tr><th>Izin</th><th>Kegunaan</th></tr><tr><td>Kamera</td><td>Memotret daun atau lahan. Anda juga bisa memakai foto dari galeri.</td></tr><tr><td>Lokasi perkiraan</td><td>Menampilkan cuaca di sekitar Anda. Anda bisa menolaknya dan memilih wilayah sendiri.</td></tr><tr><td>Internet</td><td>Mengambil data cuaca dan panduan terbaru.</td></tr></table>
<h2>Membacakan panduan</h2>
<p>Tombol "Dengarkan" memakai layanan suara yang terpasang di HP Anda. Pengolahan teks oleh layanan itu mengikuti kebijakan penyedianya.</p>
<h2>Khusus admin</h2>
<p>Bagian ini hanya berlaku untuk pengelola panduan. Petani tidak memerlukannya.</p>
<ul>
<li>Email, nama dan kata sandi admin dikelola Firebase Authentication. Email dan nama tersimpan bersama catatan aktivitas dan hanya terlihat oleh admin lain.</li>
<li>Foto panduan yang diterbitkan diunggah ke Google Drive milik pengelola dan dapat dibuka siapa pun yang memiliki tautannya. Data lokasi dan kamera di dalam foto dibuang sebelum diunggah.</li>
<li>Aplikasi hanya dapat membuka berkas Drive yang dibuatnya sendiri.</li>
<li>Aplikasi meminta izin Google Drive <code>drive.file</code> hanya saat admin menerbitkan foto. Izin itu dipakai untuk mengunggah foto panduan dan mengatur siapa yang dapat membukanya. Data dari akun Google tidak dijual, tidak dipakai untuk iklan, dan tidak diberikan ke pihak lain.</li>
<li>Admin dapat mencabut izin itu kapan saja di halaman keamanan akun Google.</li>
</ul>
<h2>Cadangan</h2>
<p>Berkas cadangan ZIP hanya dibuat bila Anda memintanya, dan disimpan di tempat yang Anda pilih. Berkas itu <strong>tidak dikunci dengan kata sandi</strong>. Siapa pun yang memilikinya dapat membuka foto dan data di dalamnya.</p>
<h2>Menghapus data</h2>
<p>Hasil pemeriksaan dan lahan dapat dihapus satu per satu. Menghapus aplikasi akan menghapus data di dalam aplikasi. Foto di galeri, PDF dan berkas ZIP yang sudah Anda simpan perlu dihapus sendiri.</p>
<h2>Kontak</h2>
<p>Pengembang SIPADI: adminsipadi@gmail.com</p>
<p><a href="/">Beranda SIPADI</a></p>`);
