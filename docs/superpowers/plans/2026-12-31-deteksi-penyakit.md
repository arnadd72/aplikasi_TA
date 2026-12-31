# Pemeriksaan Daun dan Info Penyakit: Rencana Implementasi

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Petani bisa memeriksa foto daun padi di HP tanpa internet, menyimpan hasilnya, dan membaca info penyakit beserta penanganannya tanpa harus memotret daun.

**Architecture:**
- Satu tabel `panduan` di SQLite menjadi sumber isi untuk hasil pemeriksaan (S05, S06) dan Info penyakit (S15, S16). Versi 0 diisi dari aset APK. Sinkronisasi dari admin (rencana 5) nanti hanya menambah versi baru ke tabel yang sama.
- Foto dibaca dengan `dart:ui`, dikecilkan menjadi 224 × 224, lalu dijalankan pada satu `Interpreter` TFLite di isolate terpisah.
- Alur periksa dikendalikan satu `Notifier` Riverpod. Layar hanya menggambar statusnya.

**Tech Stack:** Flutter 3.41.0 / Dart 3.11, flutter_riverpod 3, go_router, sqflite. Paket baru: `flutter_litert ^4.5.0`, `image_picker ^1.2.4`, `camera ^0.12.0+2`, `url_launcher ^6.3.3`, dan `integration_test` dari SDK (hanya untuk tes).

**Spec:**
- `docs/PRD_SIPADI_Draf_0.11.md`: 3.1, 3.2, 5.3, 7, 10, serta P03, P04, UT02, IT01, BB01, BB02.
- `docs/DESAIN_UIUX_SIPADI.md`: S02–S08, S15, S16.
- `docs/mockup/sipadi-mockup.html`: bagian 2, 3 dan 5. Bila dokumen desain dan mockup berbeda, mockup yang dipakai.
- Proposal, Tabel 2.2 (isi panduan) dan rujukan [20], [21], [22].

## Urutan rencana

Ini rencana 2 dari 7. Info penyakit (S15, S16) dipindah ke sini dari rencana 5 karena memakai tabel dan tampilan panduan yang sama. Rencana 5 menyisakan suara (TTS) dan sinkronisasi panduan dari admin. Rencana 3 mengerjakan daftar Riwayat dan Lahan.

## Global Constraints

**Model**
- Berkas `mobilenetv2_rice_leaf.tflite`, 2.860.240 byte, SHA-256 `4063fa01ec9e3c12f27c7dd9ca4cf72bceedfdb78a68316bbdb093e07a648328`. Hash ini juga menjadi `model_id`.
- Masukan float32 `[1, 224, 224, 3]`, RGB dibagi 255. Seluruh foto diubah langsung menjadi 224 × 224 tanpa dipotong.
- Keluaran `[1, 4]` softmax, urutan: `bercak_cokelat`, `blas_daun`, `hawar_daun_bakteri`, `daun_sehat`.
- Ambang `0.73588014`. Skor mentah yang sama dengan atau di atas ambang diterima. Pembulatan hanya untuk tampilan.

**Isi dan teks**
- Kelas ketiga selalu tampil sebagai "Hawar Daun".
- Tidak ada bahan aktif, merek dagang atau dosis dalam panduan awal.
- Aplikasi tidak pernah menyatakan "bukan daun padi".
- Skor di bawah ambang: tanpa rekomendasi, tanpa angka skor, tanpa tombol simpan.
- Hasil hanya disimpan setelah petani mengetuk "Simpan hasil".

**Data**
- Foto di galeri tidak pernah diubah atau dihapus. Tidak ada foto yang dikirim ke internet.
- Foto dari `test_928.zip` tidak dipakai untuk menetapkan batas peringatan mutu.

**Tampilan**
- Sasaran sentuh minimal 48 dp. Tidak ada hex mentah di luar `lib/core/tema/`.
- Tombol "Dengarkan" (rencana 5), serta baris lahan, kotak Varietas dan Umur (rencana 3), tidak ditampilkan dulu supaya tidak ada tombol mati.

**Commit**
- Penulis arnadd72, tanpa trailer lain. Push hanya bila diminta.

## Review Focus

1. Foto potret dari kamera HP yang menyimpan arah di EXIF: harus tegak di pratinjau dan di masukan model. (Tugas 1)
2. Pemasangan lama (skema 1) dengan nama petani yang sudah diisi: setelah pembaruan, nama tetap ada dan empat panduan terisi. (Tugas 3)
3. Petani menekan Kembali saat pemeriksaan berjalan: hasil yang datang belakangan tidak membuka layar dan tidak disimpan. (Tugas 6)
4. Berkas galeri yang tidak bisa dibuka, misalnya HEIC atau unduhan rusak: tampil pesan foto tidak terbaca, bukan layar galat. (Tugas 6)
5. Android menutup aplikasi saat galeri terbuka, yang lazim pada HP dengan RAM kecil: foto yang sudah dipilih tetap masuk ke pratinjau. (Tugas 7)

## Struktur berkas

| Berkas | Tanggung jawab |
|---|---|
| `lib/features/deteksi/kelas_daun.dart` | Enum empat kelas, ID, nama tampil |
| `lib/features/deteksi/gambar_model.dart` | Baca foto, kecilkan, ubah ke tensor |
| `lib/features/deteksi/mutu_foto.dart` | Foto kosong, gelap, terang, buram |
| `lib/features/deteksi/pengenal.dart` | Memuat model dan menjalankannya |
| `lib/features/deteksi/pemeriksaan.dart` | Model data dan penyimpanan hasil |
| `lib/features/deteksi/alur_periksa.dart` | Status alur dari foto sampai tersimpan |
| `lib/features/deteksi/layar_kamera.dart`, `layar_pratinjau.dart`, `layar_hasil.dart`, `lembar_panduan_foto.dart` | S02, S04, S05–S08, S03 |
| `lib/features/panduan/panduan.dart` | Model data, pembacaan aset, repository |
| `lib/features/panduan/isi_panduan.dart` | Tampilan isi panduan, dipakai S05, S06 dan S16 |
| `lib/features/panduan/layar_info_penyakit.dart`, `layar_detail_penyakit.dart` | S15, S16 |
| `assets/model/`, `assets/panduan/` | Model, `panduan.json`, gambar referensi |

---

### Task 1: Model memberi skor yang benar di HP

Tugas ini dikerjakan paling dulu. Bila skornya tidak cocok, tugas lain tidak ada gunanya.

**Files:**
- Create: `lib/features/deteksi/kelas_daun.dart`, `gambar_model.dart`, `pengenal.dart`, `assets/model/mobilenetv2_rice_leaf.tflite`, `tool/skor_acuan.py`
- Modify: `pubspec.yaml`
- Test: `test/features/deteksi/gambar_model_test.dart`, `test/features/deteksi/kelas_daun_test.dart`, `integration_test/skor_model_test.dart`

**Interfaces:**
- Produces:
  - `enum KelasDaun { bercakCokelat, blasDaun, hawarDaun, daunSehat }` dengan `String id`, `String nama`, dan `static KelasDaun dariId(String)`. Urutan enum sama dengan indeks keluaran model.
  - `class GambarRgba { final int lebar, tinggi; final Uint8List piksel; }`
  - `Future<GambarRgba> bacaGambar(Uint8List berkas)` melempar `FotoTidakTerbaca` bila gagal.
  - `GambarRgba kecilkan(GambarRgba g, int lebar, int tinggi)` dengan rata-rata area.
  - `Float32List keTensor(GambarRgba g224)`
  - `abstract interface class Pengenal { Future<List<double>> skor(Float32List tensor); Future<void> tutup(); }`
  - `class PengenalTflite implements Pengenal` dengan `static Future<PengenalTflite> buka()`.
  - `const ambangSkor = 0.73588014;` dan `const idModel = '4063fa01…'` (hash penuh).

- [ ] **Step 1: Tulis tes yang gagal**

```dart
test('urutan kelas sama dengan labels.txt model', () {
  expect(KelasDaun.values.map((k) => k.id),
      ['bercak_cokelat', 'blas_daun', 'hawar_daun_bakteri', 'daun_sehat']);
  expect(KelasDaun.hawarDaun.nama, 'Hawar Daun');
});

test('gambar 224 tidak berubah dan dibagi 255', () {
  final g = GambarRgba(224, 224, Uint8List(224 * 224 * 4)..setAll(0, [255, 51, 0, 255]));
  final t = keTensor(kecilkan(g, 224, 224));
  expect(t.length, 224 * 224 * 3);
  expect(t.take(3), [1.0, closeTo(0.2, 1e-6), 0.0]);
});

test('pengecilan merata-ratakan area', () {
  // 2×1 piksel, hitam dan putih, menjadi 1×1.
  final g = GambarRgba(2, 1, Uint8List.fromList([0, 0, 0, 255, 255, 255, 255, 255]));
  expect(kecilkan(g, 1, 1).piksel[0], closeTo(128, 1));
});

testWidgets('foto EXIF orientasi 6 dibaca tegak', (t) async {
  final g = await t.runAsync(() => bacaGambar(File('test/bantu/exif6.jpg').readAsBytesSync()));
  expect((g!.lebar, g.tinggi), (30, 40)); // berkas mentahnya 40×30
});

testWidgets('berkas rusak melempar FotoTidakTerbaca', (t) async {
  await t.runAsync(() => expectLater(
      bacaGambar(Uint8List.fromList([1, 2, 3])), throwsA(isA<FotoTidakTerbaca>())));
});
```

Berkas `test/bantu/exif6.jpg` (40 × 30, orientasi 6) dibuat sekali dengan PIL.

- [ ] **Step 2: Jalankan, pastikan gagal**

Run: `flutter test --no-pub test/features/deteksi`
Expected: FAIL, berkas `kelas_daun.dart` dan `gambar_model.dart` belum ada.

- [ ] **Step 3: Tambah paket dan aset, lalu buat `kelas_daun.dart` dan `gambar_model.dart`**

Salin model dari `D:\TUGAS AKHIR\sempro1_1\colab\download colab\`, lalu cocokkan SHA-256 salinannya dengan Global Constraints. Dekode memakai `ui.instantiateImageCodec` dan `toByteData(format: rawStraightRgba)`.

- [ ] **Step 4: Jalankan tes unit**

Run: `flutter test --no-pub test/features/deteksi`
Expected: PASS.

- [ ] **Step 5: Buat `pengenal.dart`**

Pakai `Interpreter.fromAsset` dan `IsolateInterpreter.create(address: ...)` dari `flutter_litert`, tanpa delegate GPU supaya skornya sama di semua HP. `buka()` memeriksa bentuk masukan dan keluaran, dan melempar bila berbeda. `tutup()` menutup isolate lebih dulu, baru interpreter.

- [ ] **Step 6: Siapkan skor acuan Python**

`tool/skor_acuan.py` menerima folder model dan folder `test_928`, lalu menulis `skor_acuan.json` berisi nama berkas, label, dan empat skor untuk semua foto. Komputer ini tidak punya TFLite untuk Python, jadi skrip dijalankan pemilik proyek di Colab.

- [ ] **Step 7: Tulis `integration_test/skor_model_test.dart` dan jalankan di HP**

Tes membaca foto dan `skor_acuan.json` dari folder luar milik aplikasi, yang diisi lewat `adb push`. Foto uji tidak pernah masuk `assets/`.

```dart
// satu foto per kelas, IT01
expect(indeksTertinggi(skor), acuan.indeksTertinggi);
for (var i = 0; i < 4; i++) expect(skor[i], closeTo(acuan.skor[i], 0.02));
// seluruh 928 foto
expect(benar, greaterThanOrEqualTo(836)); // 90%; acuan Python 902
expect(rataRata30Inferensi, lessThan(const Duration(milliseconds: 1000)));
```

Waktu dihitung dari tensor masuk sampai skor keluar, pada build profile, setelah satu pemanasan. Catat jumlah benar dan rata-rata waktu. Perintah tes Flutter dapat mencopot aplikasi setelah selesai, jadi pasang lagi build profile sesudahnya dan beri tahu pemilik HP bahwa nama panggilan perlu diisi ulang.

Expected: PASS. Bila skor berbeda, berhenti dan periksa urutan label, skala RGB dan pengecilan sebelum lanjut.

- [ ] **Step 8: Commit** `feat: model TFLite memberi skor sesuai acuan`

---

### Task 2: Pemeriksaan mutu foto

**Files:**
- Create: `lib/features/deteksi/mutu_foto.dart`
- Test: `test/features/deteksi/mutu_foto_test.dart`

**Interfaces:**
- Consumes: `GambarRgba`, `kecilkan`.
- Produces: `enum MutuFoto { baik, kosong, gelap, terang, buram }` dan `MutuFoto nilaiMutu(GambarRgba g)`.

- [ ] **Step 1: Tulis tes yang gagal** dengan gambar buatan:
  - satu warna penuh menghasilkan `kosong`;
  - pola kotak dengan nilai 0–20 menghasilkan `gelap`;
  - pola kotak dengan nilai 240–255 menghasilkan `terang`;
  - gradasi halus di tengah rentang menghasilkan `buram`;
  - pola kotak tajam 60–200 menghasilkan `baik`;
  - pola kotak tajam cokelat dan kuning menghasilkan `baik`, sebagai bukti warna selain hijau tidak ditolak.
- [ ] **Step 2: Jalankan, pastikan gagal.** Run: `flutter test --no-pub test/features/deteksi/mutu_foto_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implementasikan `nilaiMutu`** pada gambar yang dikecilkan ke 256 × 256. Urutan pemeriksaan sama dengan urutan enum setelah `baik`. Nilai awal: gelap bila lebih dari 60% piksel luminansinya di bawah 30; terang bila lebih dari 60% di atas 240; buram bila variansi Laplacian di bawah 40. Simpan ketiganya sebagai konstanta dengan komentar `shortcut: batas sementara, kalibrasi dengan foto lapangan sebelum pengujian akhir`.
- [ ] **Step 4: Jalankan tes.** Expected: PASS.
- [ ] **Step 5: Commit** `feat: peringatan mutu foto`

---

### Task 3: Panduan bawaan di SQLite

**Files:**
- Create: `lib/features/panduan/panduan.dart`, `assets/panduan/panduan.json`, `assets/panduan/gambar/{bercak,blas,hawar,sehat}.webp`
- Modify: `lib/core/db/basis_data.dart`, `lib/main.dart`, `pubspec.yaml`, `test/bantu/pasang.dart`
- Test: `test/features/panduan/panduan_test.dart`

**Interfaces:**
- Consumes: `KelasDaun`.
- Produces:
  - `class Sumber { String judul, lembaga; int? tahun; String tautan; }`
  - `class Langkah { String judul, isi; int sumber; }`, dengan `sumber` sebagai indeks ke daftar sumber.
  - `class Panduan { KelasDaun kelas; int versi; DateTime terbit; String ciri, gejala; String? catatan, penyebab, pengantarPencegahan; List<Langkah> penanganan, pencegahan; String kapanMintaBantuan; List<Sumber> sumber; List<String> gambar; }`
  - `abstract interface class PanduanRepository { Future<List<Panduan>> semuaAktif(); Future<Panduan> aktif(KelasDaun k); }`, `PanduanSqlite(Database)`, dan `panduanRepositoryProvider`.
  - `Future<void> isiPanduanAwal(DatabaseExecutor db, String json)`

**Skema 2:**

```sql
CREATE TABLE panduan (
  kelas TEXT NOT NULL, versi INTEGER NOT NULL,
  aktif INTEGER NOT NULL CHECK (aktif IN (0, 1)),
  terbit_ms INTEGER NOT NULL, isi_json TEXT NOT NULL,
  PRIMARY KEY (kelas, versi));
CREATE UNIQUE INDEX panduan_satu_aktif ON panduan (kelas) WHERE aktif = 1;
CREATE TABLE pemeriksaan (
  id TEXT PRIMARY KEY, lahan_id TEXT,
  kelas TEXT NOT NULL, versi_panduan INTEGER NOT NULL,
  foto TEXT NOT NULL, skor REAL NOT NULL CHECK (skor BETWEEN 0 AND 1),
  model_id TEXT NOT NULL, waktu_ms INTEGER NOT NULL,
  FOREIGN KEY (kelas, versi_panduan) REFERENCES panduan (kelas, versi));
```

**Isi `panduan.json`** disalin dari Tabel 2.2 proposal. Tidak ada kalimat anjuran di luar tabel itu.

| Kelas | Penanganan | Pencegahan | Sumber |
|---|---|---|---|
| Bercak cokelat | Periksa kekurangan hara dan sesuaikan pemupukan; pantau gejala | Benih direndam air panas 53–54 °C selama 10–12 menit; varietas tahan; benamkan atau musnahkan jerami dan singgang | [22] Jackson, Lucidcentral, 2025 |
| Blas daun | Pantau; minta bantuan PPL atau POPT bila bercak bertambah atau muncul di leher malai | Varietas tahan dan pergiliran varietas; N dan K berimbang; jarak tanam tidak rapat atau legowo; pengairan berselang; bersihkan gulma inang dan sisa tanaman, komposkan jerami | [20] BPTP Gorontalo, 2016 |
| Hawar Daun | Minta PPL atau POPT memastikan penyebabnya; perbaiki drainase dan hindari tambahan N berlebihan | Pengantar "Bila sudah dipastikan hawar daun bakteri:", lalu varietas tahan; atur pemupukan dan jarak tanam; bersihkan gulma dan sisa tanaman; kelola pengairan | [21] PhilRice, tanpa tahun |
| Daun sehat | Tidak tampak gejala; tetap pantau berkala | Kosong | Kosong |

`penyebab` untuk daun sehat bernilai null. Gambar bercak, hawar dan sehat berasal dari `docs/mockup/aset/foto/`. Gambar blas hanya 163 × 252 piksel dan perlu diganti saat ada foto berlisensi yang lebih besar.

- [ ] **Step 1: Tulis tes yang gagal**

```dart
test('pemasangan baru berisi empat panduan aktif versi 0', ...);   // 4 baris, semua versi 0
test('pembaruan dari skema 1 mempertahankan nama petani', ...);    // buat DB v1, isi nama 'Sari', buka lagi: nama 'Sari' dan 4 panduan
test('kelas yang hilang dari aset membatalkan seluruh pengisian', ...); // JSON 3 kelas: melempar, tabel panduan kosong
test('setiap langkah merujuk sumber yang ada', ...);               // indeks sumber valid; judul dan lembaga tidak kosong
test('daun sehat tanpa penyebab', ...);                            // penyebab == null
test('panduan awal tanpa pengendalian kimia', ...);                // teks tidak memuat 'fungisida', 'bakterisida', 'ml/l', 'dosis'
```

- [ ] **Step 2: Jalankan, pastikan gagal.** Run: `flutter test --no-pub test/features/panduan`. Expected: FAIL.
- [ ] **Step 3: Naikkan `versiSkema` menjadi 2.** `bukaBasisData` mendapat parameter `required String panduanAwal`. Pembuatan tabel dan `isiPanduanAwal` dipakai bersama oleh `onCreate` dan `onUpgrade`, yang sudah berjalan dalam satu transaksi. `main.dart` memuat JSON dari aset dan menimpa `panduanRepositoryProvider`. `pasangAplikasi` mendapat repository memori yang membaca JSON yang sama.
- [ ] **Step 4: Jalankan seluruh tes.** Run: `flutter test --no-pub`. Expected: PASS.
- [ ] **Step 5: Commit** `feat: panduan bawaan empat kondisi`

---

### Task 4: Info penyakit (S15, S16)

Setelah tugas ini, menu Penyakit di Beranda sudah berguna tanpa kamera.

**Files:**
- Create: `lib/features/panduan/isi_panduan.dart`, `layar_info_penyakit.dart`, `layar_detail_penyakit.dart`
- Modify: `lib/app/rute.dart`
- Test: `test/features/panduan/info_penyakit_test.dart`

**Interfaces:**
- Consumes: `Panduan`, `panduanRepositoryProvider`, `offlineProvider`.
- Produces:
  - `class IsiPanduan extends StatelessWidget { const IsiPanduan(this.panduan); }` berisi Penanganan (untuk daun sehat berjudul "Pemeliharaan"), Pencegahan, Gejala, Kemungkinan penyebab, dan Kapan minta bantuan penyuluh. Bagian yang kosong tidak ditampilkan.
  - `void tampilkanSumber(BuildContext, Sumber)`
  - Rute `/penyakit` dan `/penyakit/:kelas`.

- [ ] **Step 1: Tulis tes yang gagal**
  - Dari Beranda, ketuk `menu-penyakit`: tampil "Bercak cokelat", "Blas daun", "Hawar Daun" dan "Daun sehat".
  - Ketuk "Hawar Daun": tampil "Penyebab pastinya perlu diperiksa di sawah" dan "Pastikan penyebabnya". Tidak ada teks "Skor" dan "Simpan hasil".
  - Ketuk nama sumber saat offline: judul dan lembaga terbaca, "Buka tautan" nonaktif, dan tampil "Perlu internet untuk membuka tautan".
  - Buka "Daun sehat": judul "Pemeliharaan" ada, "Kemungkinan penyebab" tidak ada.
  - Skala teks 2,0 pada layar 360 × 640 tanpa luapan, untuk S15 dan S16.
  - Pedoman sasaran sentuh Android dan label terpenuhi, seperti pada `aksesibilitas_test.dart`.
- [ ] **Step 2: Jalankan, pastikan gagal.** Run: `flutter test --no-pub test/features/panduan/info_penyakit_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implementasikan ketiga berkas** sesuai mockup bagian 5. Pada skala teks di atas 1,3, kisi berubah menjadi satu kolom. "Buka tautan" memakai `url_launcher`, dengan pesan "Tautan tidak bisa dibuka" bila gagal.
- [ ] **Step 4: Jalankan tes, lalu seluruh tes.** Expected: PASS.
- [ ] **Step 5: Commit** `feat: info penyakit bisa dibaca tanpa memeriksa daun`

---

### Task 5: Menyimpan hasil pemeriksaan

**Files:**
- Create: `lib/features/deteksi/pemeriksaan.dart`
- Test: `test/features/deteksi/pemeriksaan_test.dart`

**Interfaces:**
- Consumes: tabel `pemeriksaan`, `KelasDaun`, `idModel`.
- Produces:
  - `class Pemeriksaan { String id; KelasDaun kelas; int versiPanduan; String foto; double skor; DateTime waktu; }`, dengan `foto` relatif terhadap folder foto aplikasi.
  - `abstract interface class PemeriksaanRepository { Future<Pemeriksaan> simpan({required String id, required File foto, required KelasDaun kelas, required int versiPanduan, required double skor, required DateTime waktu}); Future<List<Pemeriksaan>> semua(); }`
  - `PemeriksaanSqlite(Database db, Directory folderFoto)` dan `pemeriksaanRepositoryProvider`.

- [ ] **Step 1: Tulis tes yang gagal** (UT02), dengan SQLite FFI dan folder sementara
  - Simpan lalu buka ulang basis data: kelas, skor mentah, versi panduan, waktu dan isi berkas foto sama.
  - Penyisipan gagal karena versi panduan tidak ada: jumlah baris tetap, salinan foto terhapus, foto asal tetap ada.
  - Menyalin foto gagal karena berkas asal hilang: jumlah baris tetap.
  - Menyimpan dua kali dengan `id` yang sama: tetap satu baris dan foto pertama tetap ada.
- [ ] **Step 2: Jalankan, pastikan gagal.** Expected: FAIL.
- [ ] **Step 3: Implementasikan.** Salin foto ke `<folderFoto>/<id>.jpg`, lalu sisipkan baris. Bila penyisipan gagal dan `id` belum tersimpan sebelumnya, hapus salinannya dan lempar ulang. Folder foto berada di sebelah folder basis data aplikasi, sehingga tidak perlu paket baru.
- [ ] **Step 4: Jalankan tes.** Expected: PASS.
- [ ] **Step 5: Commit** `feat: simpan hasil pemeriksaan`

---

### Task 6: Alur dari galeri sampai hasil (S04–S08)

**Files:**
- Create: `lib/features/deteksi/alur_periksa.dart`, `layar_pratinjau.dart`, `layar_hasil.dart`
- Modify: `lib/app/rute.dart`, `lib/main.dart`, `test/bantu/pasang.dart`
- Test: `test/features/deteksi/alur_periksa_test.dart`, `test/features/deteksi/layar_periksa_test.dart`

**Interfaces:**
- Consumes: semua `Produces` dari Tugas 1, 2, 3 dan 5, serta `IsiPanduan`.
- Produces:

```dart
sealed class StatusPeriksa {}
class Kosong, FotoRusak, Siap(File foto, MutuFoto mutu), Memeriksa(File foto),
      Dikenali(File foto, KelasDaun kelas, double skor, Panduan panduan, StatusSimpan simpan),
      BelumDikenali(File foto), Gagal(File foto) extends StatusPeriksa;
enum StatusSimpan { belum, menyimpan, tersimpan, gagal }

class AlurPeriksa extends Notifier<StatusPeriksa> {
  Future<void> pilihFoto(File foto);
  Future<void> periksa();   // juga dipakai "Coba lagi"
  Future<void> simpan();
  void batal();             // kembali ke Kosong, hasil yang sedang berjalan diabaikan
}
```

- [ ] **Step 1: Tulis tes alur yang gagal**, dengan `Pengenal` palsu
  - Skor `[0.73588014, …]` menghasilkan `Dikenali`. Skor `0.7358` menghasilkan `BelumDikenali`.
  - Berkas rusak dan foto satu warna menghasilkan `FotoRusak`, dan `Pengenal` tidak pernah dipanggil.
  - Foto gelap menghasilkan `Siap(mutu: gelap)` dan `periksa()` tetap bisa dijalankan.
  - `Pengenal` melempar: hasilnya `Gagal`, bukan `BelumDikenali`. Memanggil `periksa()` lagi berhasil.
  - `periksa()` dipanggil dua kali beruntun: `Pengenal` berjalan sekali.
  - `batal()` saat `Memeriksa`: status tetap `Kosong` setelah skor datang, dan tidak ada baris tersimpan.
  - `simpan()` gagal: status tetap `Dikenali` dengan `gagal`. `simpan()` berikutnya menghasilkan satu baris.
- [ ] **Step 2: Jalankan, pastikan gagal.** Expected: FAIL.
- [ ] **Step 3: Implementasikan `AlurPeriksa`.** `Pengenal` dibuka saat pertama dipakai, dipakai ulang, dan ditutup lewat `ref.onDispose`. Setiap pemeriksaan membawa nomor urut, dan hasil dengan nomor lama diabaikan.
- [ ] **Step 4: Jalankan tes alur.** Expected: PASS.
- [ ] **Step 5: Tulis tes layar yang gagal**
  - S04: tombol "Foto ulang" dan "Periksa daun ini", serta teks "Pastikan satu daun padi terlihat jelas dan memenuhi bingkai." Foto rusak menampilkan "Foto tidak terbaca atau kosong. Ambil foto lain." tanpa tombol periksa.
  - S05: "Dugaan penyakit", nama kondisi, persen, dan isi panduan. "Simpan hasil" berubah menjadi "Periksa lagi" dan "Selesai" setelah tersimpan.
  - S07: tidak ada tanda "%", tidak ada "Penanganan", dan tidak ada "Simpan hasil".
  - S08: "Pemeriksaan gagal dijalankan" beserta "Coba lagi".
  - Simpan gagal: foto dan hasil tetap tampil, disertai "Belum tersimpan" dan "Coba lagi".
  - Skala teks 2,0 pada layar 360 × 640 tanpa luapan untuk S04, S05 dan S07.
- [ ] **Step 6: Jalankan, pastikan gagal, lalu buat kedua layar** sesuai mockup bagian 2 dan 3. Keadaan memeriksa memakai kerangka `Kilau` yang sudah ada.
- [ ] **Step 7: Jalankan seluruh tes.** Expected: PASS.
- [ ] **Step 8: Commit** `feat: alur pemeriksaan foto dan hasil`

---

### Task 7: Kamera, galeri dan panduan foto (S02, S03)

**Files:**
- Create: `lib/features/deteksi/layar_kamera.dart`, `lembar_panduan_foto.dart`
- Modify: `android/app/src/main/AndroidManifest.xml`, `lib/app/rute.dart`, `lib/features/beranda/menu_utama.dart`
- Test: `test/features/deteksi/layar_kamera_test.dart`

**Interfaces:**
- Consumes: `AlurPeriksa.pilihFoto`.
- Produces: `abstract interface class SumberFoto { Future<File?> dariGaleri(); Future<File?> fotoTertinggal(); }` dengan `sumberFotoProvider`, dan `Future<void> tampilkanPanduanFoto(BuildContext)`.

- [ ] **Step 1: Tulis tes yang gagal**
  - Izin kamera ditolak: tampil "Kamera belum diizinkan", dan tombol galeri tetap membuka pratinjau.
  - HP tanpa kamera: keadaan yang sama, tanpa galat.
  - Galeri dibatalkan: tetap di layar kamera, status tetap `Kosong`.
  - `fotoTertinggal()` mengembalikan berkas saat aplikasi dibuka: pratinjau langsung tampil.
  - "Panduan" di layar kamera dan "Panduan foto" di Lainnya membuka lembar yang sama dengan tiga kartu.
- [ ] **Step 2: Jalankan, pastikan gagal.** Expected: FAIL.
- [ ] **Step 3: Implementasikan.** Kamera belakang, `ResolutionPreset.high`, `enableAudio: false`. Kamera ditutup saat aplikasi masuk latar belakang dan dibuka lagi saat kembali. Galeri memakai `ImagePicker().pickImage` dengan sisi terpanjang 1600. `fotoTertinggal` memakai `retrieveLostData`. Manifest mendapat izin `CAMERA` dan `uses-feature` kamera dengan `required="false"`. Tombol rana dinonaktifkan selama foto diambil.
- [ ] **Step 4: Jalankan seluruh tes dan analisis.** Run: `flutter test --no-pub` dan `flutter analyze --no-pub`. Expected: PASS dan tanpa temuan.
- [ ] **Step 5: Commit** `feat: kamera dan galeri untuk memeriksa daun`

---

### Task 8: Uji di HP dan catat hasilnya

**Files:**
- Modify: `docs/RIWAYAT_SESI.md`, `docs/DESAIN_UIUX_SIPADI.md` (hanya bila hasil akhir berbeda)

- [ ] **Step 1: Pasang build profile di HP uji, aktifkan mode pesawat, lalu jalankan:**
  - Beranda, Penyakit, lalu buka keempat kondisi.
  - Galeri dengan satu foto per kelas, periksa, simpan, tutup paksa aplikasi, dan buka lagi. Baris tersimpan dibaca dengan `run-as` karena layar Riwayat baru ada di rencana 3.
  - Kamera pada satu daun: potret, periksa, dan tekan Kembali di tengah pemeriksaan.
  - Izin kamera ditolak, lalu lanjut lewat galeri.
- [ ] **Step 2: Periksa dukungan halaman memori 16 KB** pada `.so` di dalam APK. Bila ada yang tidak selaras, catat sebagai syarat sebelum rilis ke Play Store. Pemasangan langsung di HP uji tidak terpengaruh.
- [ ] **Step 3: Catat angka nyata** di `RIWAYAT_SESI.md`: jumlah benar dari 928, rata-rata waktu 30 inferensi, model HP, ukuran APK, dan hal yang belum diuji.
- [ ] **Step 4: Commit** `docs: hasil uji deteksi di HP`

## Keputusan yang perlu diperiksa pemilik proyek

1. **Foto tidak dipotong mengikuti bingkai kamera.** Seluruh foto dikecilkan ke 224 × 224, sama seperti pelatihan model. Bingkai hijau hanya membantu mengarahkan kamera.
2. **Batas gelap, terang dan buram masih sementara** dan hanya memberi peringatan. Perlu foto lapangan untuk menetapkannya.
3. **Isi panduan awal berasal dari Tabel 2.2 proposal.** Aplikasi memeriksa kelengkapan sumber, bukan kebenaran agronomisnya. Sebaiknya penyuluh (PPL atau POPT) membaca keempat panduan sebelum dipakai petani.
4. **`tool/skor_acuan.py` perlu dijalankan di Colab** oleh pemilik proyek.
5. **Paket tambahan `url_launcher`** dipakai untuk membuka tautan sumber.
