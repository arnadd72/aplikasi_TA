# Fondasi Aplikasi dan Beranda SIPADI: Rencana Implementasi

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Membangun aplikasi Flutter SIPADI yang bisa dipasang, dengan:
- tema lengkap sesuai desain;
- navigasi bawah lima slot;
- layar Sambutan (S00) dan Beranda (S01) yang sama dengan mockup;
- ikon aplikasi dan splash Android 12 beranimasi.

**Architecture:**
- Kode dikelompokkan per fitur (`lib/features/...`), sesuai PRD bagian 10.
- Status aplikasi memakai Riverpod tanpa codegen, dan navigasi memakai GoRouter dengan `StatefulShellRoute`.
- Profil petani disimpan di SQLite (sqflite).
- Data Beranda yang fiturnya belum dibangun (cuaca, lahan) datang dari provider yang mengembalikan keadaan instalasi baru: belum ada lokasi dan belum ada lahan. Rencana berikutnya mengganti isi provider itu tanpa mengubah layar.

**Tech Stack:**
- Flutter 3.41.0 / Dart 3.11.
- flutter_riverpod, go_router, sqflite, path, flutter_svg, material_symbols_icons.
- sqflite_common_ffi (hanya untuk tes).

**Spec:**
- `docs/DESAIN_UIUX_SIPADI.md`: bagian 3, 4, 5, 6 (Splash, S00, S01), 7 dan 8.
- `docs/mockup/sipadi-mockup.html`: frame Splash, S00, S01, S01 digulir dan S01 offline.
- `docs/PRD_SIPADI_Draf_0.11.md`: P01 dan tabel `profil` di bagian 7.

## Urutan rencana

Spesifikasi mencakup beberapa subsistem yang berdiri sendiri. Karena itu, pekerjaan dipecah menjadi tujuh rencana. Ini rencana 1.

1. **Fondasi dan Beranda** (rencana ini).
2. Pemeriksaan daun: S02–S08, model TFLite dari `D:\TUGAS AKHIR\sempro1_1\colab\download colab\` (SHA-256 `4063fa01…`, sudah dicek) dan panduan bawaan.
3. Lahan (S17–S19), Riwayat (S12) dan Statistik (S13).
4. Pemantauan (S10, S11) dan pengingat.
5. Info penyakit (S15, S16), TTS dan sinkronisasi panduan dari Firestore.
6. Cuaca (S14) beserta perantara Cloudflare Workers.
7. Profil dan pengaturan (S20), cadangkan dan pulihkan (S21, S22), Tentang (S23), dan mode admin (A01–A05).

## Global Constraints

**Platform**
- Android saja. Paket `id.ac.telkomuniversity.padi_scan`. Label aplikasi "SIPADI". `minSdk` 26.
- Tema terang saja. Tema gelap dan Dynamic Color tidak dipakai.

**Tampilan**
- Warna, ukuran teks, radius dan token gerak disalin persis dari desain bagian 3.1, 3.2, 3.3 dan 7.1. Tidak ada hex mentah di luar `lib/core/tema/`.
- Font Plus Jakarta Sans disimpan sebagai aset lokal dengan bobot 400, 500, 600, 700 dan 800. Ikon antarmuka memakai Material Symbols Rounded. Aplikasi harus berjalan tanpa internet.
- Teks memakai satuan sp. Skala teks sistem dibatasi paling tinggi 2,0.

**Teks antarmuka**
- Bahasa Indonesia. Huruf kapital hanya di awal kalimat.
- Kosakata mengikuti desain bagian 8: periksa, hasil, Lahan, Panduan.
- Sapaan netral, tanpa "Pak" atau "Bu".

**Gerak**
- Tanpa `BackdropFilter`, Lottie, Rive, paralaks atau shader.
- Hanya opasitas dan transformasi yang dianimasikan.
- Bila `MediaQuery.disableAnimations` aktif, perpindahan menjadi seketika dan crossfade menjadi 100 ms.

**Format**
- Tanggal "15 Des 2026", jam "08.00".
- Luas "3.000 m²" di bawah 1 ha dan "1,2 ha" mulai 1 ha.
- Suhu "27°C", curah hujan "5,1 mm", angin "8 km/j".

**Proses**
- Jangan menyalin kode atau aset dari `D:\TUGAS AKHIR\aplikasi TA`.
- Setiap tugas selesai dengan `flutter analyze` tanpa isu dan `flutter test` lulus.

## Review Focus

1. **Status bar lebih tinggi dari 24 dp** (HP berponi, `padding.top` 40). Semua posisi Beranda bergeser sebesar selisihnya (16 dp), dan tinggi header ikut bertambah. Logo tidak boleh tertimpa status bar. Tesnya ada di Tugas 6.
2. **Teks 200% di lebar 360 dp.** Beranda berpindah ke tata letak mengalir tanpa posisi tetap: dua tile cuaca bertumpuk, tanpa overflow. Sambutan tetap bisa digulir saat keyboard terbuka. Tesnya ada di Tugas 5 dan 6.
3. **Foto header gagal dimuat.** Header memakai gradasi `langitAtas` → `langitBawah` dan aplikasi tidak galat. Tesnya ada di Tugas 5.
4. **Nama panggilan aneh.** Isian spasi saja atau kosong menjadi "Petani". Spasi ganda dirapikan. Nama lebih dari 30 karakter dipotong menjadi 30. Nama panjang di Beranda tampil satu baris dengan elipsis. Tesnya ada di Tugas 3 dan 6.
5. **Tombol Kembali Android.** Dari akar tab Lahan, Riwayat atau Profil, Kembali membuka Beranda. Dari Beranda, Kembali menutup aplikasi. Lembar "Lainnya" tertutup dengan Kembali. Tesnya ada di Tugas 4.

---

## Struktur berkas

```
lib/
  main.dart                          buka DB, baca profil, runApp
  app/app.dart                       SipadiApp: MaterialApp.router, tema, batas skala teks
  app/rute.dart                      konstanta jalur + buatRouter(lokasiAwal)
  app/kerangka_navigasi.dart         KerangkaNavigasi: navigasi bawah, tombol kamera, fade-through
  app/layar_segera.dart              LayarSegera: pengganti layar yang belum dibangun
  core/tema/warna.dart               Warna (const) + WarnaKondisi
  core/tema/tema.dart                buatTema(), teks, Bentuk (radius/spasi), Gerak
  core/format/format.dart            fungsi format dan sapaan
  core/db/basis_data.dart            bukaBasisData()
  features/profil/profil.dart        Profil, normalisasiNama, ProfilRepository, ProfilSqlite, provider
  features/sambutan/logo_sipadi.dart LogoSipadi, WordmarkSipadi
  features/sambutan/layar_sambutan.dart  S00
  features/beranda/data_beranda.dart CuacaBeranda (sealed), RingkasanLahan, provider
  features/beranda/header_beranda.dart   foto header + lapisan putih + gradasi cadangan
  features/beranda/kartu_cuaca.dart  KartuCuaca, TileCuaca, ChipAbu
  features/beranda/menu_utama.dart   MenuUtama, tampilkanLembarLainnya()
  features/beranda/kartu_lahan.dart  KartuLahan, KartuDaftarkanLahan
  features/beranda/layar_beranda.dart  S01: tata letak tetap + tata letak mengalir
assets/fonts/PlusJakartaSans-{Regular,Medium,SemiBold,Bold,ExtraBold}.ttf
assets/gambar/foto/header-sawah.webp
assets/gambar/fluent/*.png (128 px) + LICENSE.txt
assets/gambar/ref/*.png
assets/logo/logo-sipadi.svg
android/app/src/main/res/...         ikon adaptif, splash beranimasi, wordmark
test/bantu/pasang.dart               pasangLayar(): ukuran 360×760, padding, skala teks
test/...                             satu berkas tes per tugas
```

---

### Tugas 1: Proyek, aset dan tema

**Files:**
- Modify: `pubspec.yaml`, `.gitignore`
- Create: `lib/core/tema/warna.dart`, `lib/core/tema/tema.dart`, folder `assets/` seperti di atas
- Test: `test/core/tema_test.dart`

**Interfaces:**
- Produces:
  - `abstract final class Warna` berisi konstanta `Color` dengan nama token desain 3.1: `primer`, `diAtasPrimer`, `wadahPrimer`, `diAtasWadahPrimer`, `wadahLangit`, `diAtasWadahLangit`, `permukaan`, `kartu`, `kartuTegas`, `latar`, `tinta`, `tintaLembut`, `garis`, `tintaPekat`, `galat`, `langitAtas`, `langitBawah`, `bingkai`. Ditambah `abuChip = Color(0xFFEEF2EF)` (chip di kartu cuaca mockup) dan `krem = Color(0xFFF6F5EE)` (lingkaran "Lainnya").
  - `ThemeData buatTema()`.
  - `abstract final class Bentuk` berisi `kecil 8`, `sedang 12`, `kartu 16`, `lembar 28` dan `margin 16`.
  - `abstract final class Gerak` berisi `sentuh/pendek/sedang/panjang/keluar` (Duration) dan `static Duration crossfade(BuildContext c)`, yang memberi 100 ms bila `MediaQuery.disableAnimationsOf(c)` dan 200 ms bila tidak.
  - `const String fontSipadi = 'PlusJakartaSans'`.

- [ ] **Step 1: Siapkan repo dan dependensi**

```bash
cd "D:/TUGAS AKHIR/padi app"
git init
printf '\n.superpowers/\n.impeccable/review/\n' >> .gitignore
flutter pub add flutter_riverpod go_router sqflite path flutter_svg material_symbols_icons
flutter pub add dev:sqflite_common_ffi
```

Expected: `flutter pub get` berhasil. Hapus `cupertino_icons` dari pubspec karena aplikasi ini hanya untuk Android.

- [ ] **Step 2: Unduh font dan salin aset**

Font diunduh dari `https://github.com/tokotype/PlusJakartaSans/raw/master/fonts/ttf/PlusJakartaSans-<Bobot>.ttf`, dengan bobot Regular, Medium, SemiBold, Bold dan ExtraBold, ke `assets/fonts/`. Pakai header `-A "design-mockup-script/0.1"`.

Aset gambar disalin dari `docs/mockup/aset/`:
- `foto/header-sawah.webp` ke `assets/gambar/foto/`.
- `ref/*.png` ke `assets/gambar/ref/`.
- `logo/logo-sipadi.svg` ke `assets/logo/`.
- `fluent/*.png` ke `assets/gambar/fluent/`, diperkecil ke 128 px dengan `python -P` dan PIL (`Image.LANCZOS`), ditambah `LICENSE.txt`.

Daftarkan di pubspec:
- `fonts:` keluarga `PlusJakartaSans`, dengan `weight` 400, 500, 600, 700 dan 800.
- `assets:` keempat folder gambar dan logo.

- [ ] **Step 3: Tulis tes tema yang gagal**

```dart
test('peran warna sesuai desain 3.1', () {
  final s = buatTema().colorScheme;
  expect(s.primary, const Color(0xFF2E7D32));
  expect(s.onSurface, const Color(0xFF1B211D));
  expect(s.onSurfaceVariant, const Color(0xFF56625A));
  expect(s.surfaceContainerLow, const Color(0xFFF2F5F2));
  expect(s.outlineVariant, const Color(0xFFD5DDD7));
  expect(s.error, const Color(0xFFB3261E));
  expect(s.brightness, Brightness.light);
});
test('tipografi sesuai desain 3.2', () {
  final t = buatTema().textTheme;
  expect(t.bodyLarge!.fontSize, 17);
  expect(t.bodyLarge!.height, closeTo(26 / 17, 0.001));
  expect(t.headlineSmall!.fontWeight, FontWeight.w800);
  expect(t.labelSmall!.fontSize, 12);
  expect(t.bodyLarge!.fontFamily, 'PlusJakartaSans');
});
test('tombol utama berbentuk pil setinggi 56', () {
  final st = buatTema().filledButtonTheme.style!;
  expect(st.minimumSize!.resolve({}), const Size(64, 56));
  expect(st.shape!.resolve({}), isA<StadiumBorder>());
});
test('transisi halaman Android memakai predictive back', () {
  expect(buatTema().pageTransitionsTheme.builders[TargetPlatform.android],
      isA<PredictiveBackPageTransitionsBuilder>());
});
```

- [ ] **Step 4: Jalankan tes dan pastikan gagal**

Run: `flutter test test/core/tema_test.dart`

Expected: FAIL karena `buatTema` belum ada.

- [ ] **Step 5: Implementasikan `warna.dart` dan `tema.dart`**

Isi `buatTema()`:
- `ColorScheme(brightness: light, ...)` dari tabel 3.1.
- `textTheme` sembilan peran dari tabel 3.2. Gunakan `height` = tinggi baris / ukuran dan `FontFeature.tabularFigures()` di `displaySmall`.
- `filledButtonTheme` dan `outlinedButtonTheme` berbentuk pil 56. Tombol bergaris memakai `garis` 1,5.
- `pageTransitionsTheme` Android dengan `PredictiveBackPageTransitionsBuilder` (kelas ini ada di Flutter 3.41.0 dan sudah dicek).
- `scaffoldBackgroundColor` `permukaan`.
- `snackBarTheme` berlatar `tintaPekat`.

Tambahkan juga `WarnaKondisi`, berupa record berisi teks dan wadah untuk enam kondisi di tabel 3.1. Rencana 2 akan memakainya.

- [ ] **Step 6: Jalankan tes dan pastikan lulus**

Run: `flutter test test/core/tema_test.dart && flutter analyze`

Expected: semua tes lulus dan tidak ada isu.

- [ ] **Step 7: Commit**

```bash
git add -A && git commit -m "feat: tema, font dan aset dasar SIPADI"
```

---

### Tugas 2: Format tampilan dan sapaan

**Files:**
- Create: `lib/core/format/format.dart`
- Test: `test/core/format_test.dart`

**Interfaces:**
- Produces:
  - `String formatTanggal(DateTime d)`
  - `String formatJam(DateTime d)`
  - `String formatLuas(double m2)`
  - `String formatSuhu(double c)`
  - `String formatHujan(double mm)`
  - `String formatAngin(double kmj)`
  - `String formatSkor(double skor01)`
  - `String sapaan(DateTime d)`
  - `int hariKe(DateTime tanam, DateTime hariIni)`

  Semua ditulis manual, tanpa paket `intl`. Nama bulan: Jan, Feb, Mar, Apr, Mei, Jun, Jul, Agu, Sep, Okt, Nov, Des.

- [ ] **Step 1: Tulis tes yang gagal**

```dart
test('tanggal dan jam', () {
  expect(formatTanggal(DateTime(2026, 12, 15)), '15 Des 2026');
  expect(formatTanggal(DateTime(2026, 8, 1)), '1 Agu 2026');
  expect(formatJam(DateTime(2026, 1, 1, 8, 0)), '08.00');
  expect(formatJam(DateTime(2026, 1, 1, 23, 5)), '23.05');
});
test('luas', () {
  expect(formatLuas(3000), '3.000 m²');
  expect(formatLuas(250), '250 m²');
  expect(formatLuas(9999), '9.999 m²');
  expect(formatLuas(10000), '1 ha');
  expect(formatLuas(12000), '1,2 ha');
  expect(formatLuas(15550), '1,56 ha');
});
test('cuaca dan skor', () {
  expect(formatSuhu(27.4), '27°C');
  expect(formatSuhu(-0.4), '0°C');
  expect(formatHujan(5.1), '5,1 mm');
  expect(formatHujan(0), '0 mm');
  expect(formatAngin(8.2), '8 km/j');
  expect(formatSkor(0.9249), '92%');
  expect(formatSkor(0.73588014), '74%');
});
test('sapaan sesuai jam', () {
  expect(sapaan(DateTime(2026, 1, 1, 4)), 'Selamat pagi');
  expect(sapaan(DateTime(2026, 1, 1, 10, 59)), 'Selamat pagi');
  expect(sapaan(DateTime(2026, 1, 1, 11)), 'Selamat siang');
  expect(sapaan(DateTime(2026, 1, 1, 15)), 'Selamat sore');
  expect(sapaan(DateTime(2026, 1, 1, 18)), 'Selamat malam');
  expect(sapaan(DateTime(2026, 1, 1, 3, 59)), 'Selamat malam');
});
test('umur tanaman', () {
  expect(hariKe(DateTime(2026, 11, 1), DateTime(2026, 12, 15, 21)), 45);
  expect(hariKe(DateTime(2026, 12, 15), DateTime(2026, 12, 15)), 1);
});
```

- [ ] **Step 2: Jalankan dan pastikan gagal**

Run: `flutter test test/core/format_test.dart`

Expected: FAIL.

- [ ] **Step 3: Implementasikan `format.dart`**

Aturan yang tidak tertulis di signature:
- Luas dalam ha memakai paling banyak 2 desimal, dibulatkan, tanpa nol di belakang. Desimal memakai koma dan ribuan memakai titik.
- `hariKe` membandingkan tanggal kalender saja, tanpa jam, lalu ditambah 1. Tanggal tanam di masa depan menghasilkan nilai ≤ 0. Pemanggil yang menangani nilai itu.
- `-0` pada suhu ditampilkan "0".

- [ ] **Step 4: Jalankan dan pastikan lulus**

Run: `flutter test test/core/format_test.dart`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add -A && git commit -m "feat: format tanggal, luas, cuaca dan sapaan"
```

---

### Tugas 3: Basis data lokal dan profil

**Files:**
- Create: `lib/core/db/basis_data.dart`, `lib/features/profil/profil.dart`
- Test: `test/features/profil_test.dart`

**Interfaces:**
- Produces:
  - `Future<Database> bukaBasisData({String? path, DatabaseFactory? pabrik})`. Bawaannya `join(await getDatabasesPath(), 'sipadi.db')`, versi 1, dan `onConfigure` menjalankan `PRAGMA foreign_keys = ON`.
  - `class Profil { final String nama; final bool sudahSambutan; }`. Nilai bawaan `'Petani'` dan `false`.
  - `String normalisasiNama(String? masukan)`.
  - `abstract interface class ProfilRepository { Future<Profil> baca(); Future<void> simpan(Profil p); }`.
  - `class ProfilSqlite implements ProfilRepository` (konstruktor `ProfilSqlite(Database db)`).
  - `final profilRepositoryProvider = Provider<ProfilRepository>((_) => throw UnimplementedError())`. Provider ini di-override di `main` dan di tes.
  - `final profilProvider = AsyncNotifierProvider<ProfilNotifier, Profil>(ProfilNotifier.new)`, dengan metode `Future<void> selesaikanSambutan({String? nama})`.
  - `class ProfilMemori implements ProfilRepository` di `test/bantu/pasang.dart`, untuk tes widget.

Skema versi 1 (tabel lain menyusul lewat `onUpgrade` di rencana berikutnya):

```sql
CREATE TABLE profil (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  nama TEXT NOT NULL DEFAULT 'Petani',
  sudah_sambutan INTEGER NOT NULL DEFAULT 0 CHECK (sudah_sambutan IN (0, 1))
);
INSERT INTO profil (id) VALUES (1);
```

- [ ] **Step 1: Tulis tes yang gagal**

```dart
setUpAll(sqfliteFfiInit);
Future<ProfilSqlite> baru() async => ProfilSqlite(
    await bukaBasisData(path: inMemoryDatabasePath, pabrik: databaseFactoryFfi));

test('instalasi baru: Petani, belum sambutan', () async {
  final p = await (await baru()).baca();
  expect(p.nama, 'Petani');
  expect(p.sudahSambutan, isFalse);
});
test('simpan lalu baca', () async {
  final r = await baru();
  await r.simpan(const Profil(nama: 'Darto', sudahSambutan: true));
  final p = await r.baca();
  expect((p.nama, p.sudahSambutan), ('Darto', true));
});
test('normalisasi nama', () {
  expect(normalisasiNama(null), 'Petani');
  expect(normalisasiNama('   '), 'Petani');
  expect(normalisasiNama('  Darto   Wijaya '), 'Darto Wijaya');
  expect(normalisasiNama('a' * 40), 'a' * 30);
});
test('selesaikanSambutan menyimpan nama yang dinormalkan', () async {
  final repo = ProfilMemori();
  final c = ProviderContainer(
      overrides: [profilRepositoryProvider.overrideWithValue(repo)]);
  await c.read(profilProvider.future);
  await c.read(profilProvider.notifier).selesaikanSambutan(nama: '  ');
  expect((await repo.baca()).nama, 'Petani');
  expect(c.read(profilProvider).value!.sudahSambutan, isTrue);
});
```

Bila `sqfliteFfiInit` di Windows gagal karena `sqlite3.dll` tidak ditemukan, laporkan galatnya apa adanya. Jangan melewati tes ini.

- [ ] **Step 2: Jalankan dan pastikan gagal**

Run: `flutter test test/features/profil_test.dart`

Expected: FAIL.

- [ ] **Step 3: Implementasikan `basis_data.dart` dan `profil.dart`**

`normalisasiNama` memotong dengan `characters.take(30)` agar emoji tidak terbelah. Buat juga `test/bantu/pasang.dart` berisi `ProfilMemori`.

- [ ] **Step 4: Jalankan dan pastikan lulus**

Run: `flutter test test/features/profil_test.dart`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add -A && git commit -m "feat: basis data lokal dan profil petani"
```

---

### Tugas 4: Kerangka aplikasi, rute dan navigasi bawah

**Files:**
- Create: `lib/app/app.dart`, `lib/app/rute.dart`, `lib/app/kerangka_navigasi.dart`, `lib/app/layar_segera.dart`
- Modify: `lib/main.dart`, `test/bantu/pasang.dart`
- Delete: `test/widget_test.dart`
- Test: `test/app/navigasi_test.dart`

**Interfaces:**
- Consumes: `buatTema()`, `profilRepositoryProvider`, `ProfilMemori`.
- Produces:
  - `abstract final class Rute` berisi jalur `sambutan '/sambutan'`, `beranda '/beranda'`, `lahan '/lahan'`, `riwayat '/riwayat'`, `profil '/profil'`, `periksa '/periksa'`, `cuaca '/cuaca'`, `penyakit '/penyakit'`, `pantau '/pantau'`, `statistik '/statistik'`, `panduanFoto '/panduan-foto'` dan `tentang '/tentang'`.
  - `GoRouter buatRouter({required String lokasiAwal})`.
  - `class SipadiApp extends ConsumerWidget { const SipadiApp({required this.lokasiAwal}); }`.
  - `class LayarSegera extends StatelessWidget { const LayarSegera({required this.judul}); }`, berupa bilah atas M3 kecil dengan judul dan teks "Bagian ini sedang dibuat.".
  - `Future<void> pasangAplikasi(WidgetTester t, {List<Override> overrides = const [], String lokasiAwal = Rute.beranda, double atasStatus = 24, double skalaTeks = 1.0})`. Fungsi ini mengatur `t.view.physicalSize = Size(360, 760)`, `devicePixelRatio = 1`, `t.view.padding = FakeViewPadding(top: atasStatus, bottom: 0)` dan `t.platformDispatcher.textScaleFactorTestValue = skalaTeks`, lalu memompa `ProviderScope(overrides: [profilRepositoryProvider.overrideWithValue(ProfilMemori()), ...overrides], child: SipadiApp(lokasiAwal: lokasiAwal))`.

Keputusan:
- **Shell:** `StatefulShellRoute` dengan empat cabang (Beranda, Lahan, Riwayat, Profil). `navigatorContainerBuilder` menumpuk cabang dalam `Stack`. Cabang aktif memudar masuk selama `Gerak.crossfade(context)` dengan kurva `Easing.standard`. Cabang nonaktif dibungkus `Offstage` dan `TickerMode(enabled: false)` setelah pudar selesai. Tidak ada geser.
- **Isi tab:** Lahan, Riwayat dan Profil berisi `LayarSegera` di rencana ini.
- **Rute lain:** `periksa`, `cuaca`, `penyakit`, `pantau`, `statistik`, `panduanFoto` dan `tentang` adalah rute tingkat atas di luar shell, berisi `LayarSegera` dengan judul berturut-turut "Periksa daun", "Cuaca", "Info penyakit", "Pemantauan", "Statistik", "Panduan foto" dan "Tentang aplikasi".
- **Navigasi bawah:**
  - Tinggi 72 ditambah `padding.bottom` sistem. Latar putih dengan garis atas `garis` 1 dp, tanpa bayangan.
  - Lima kolom sama lebar. Ikon Material Symbols Rounded `home`, `map`, `history` dan `person`. Ikon aktif terisi (`fill: 1`) di dalam pil `wadahPrimer` 56 × 30. Label 12 sp 600, aktif berwarna `tinta` dan nonaktif `tintaLembut`.
  - Slot tengah berisi tombol kamera: lingkaran 64 `tintaPekat`, ikon `photo_camera` putih 28, menonjol 20 dp di atas bilah, bayangan `0 6 16 rgba(27,33,29,0.25)`, dan `Semantics(label: 'Periksa daun', button: true)`. Tombol ini menjalankan `context.push(Rute.periksa)`.
- **Kembali:** `PopScope` di shell. `canPop` hanya bila cabang aktif adalah Beranda. Selain itu Kembali menjalankan `goBranch(0)`.
- **Skala teks:** `SipadiApp.builder` membungkus anak dengan `MediaQuery.withClampedTextScaling(maxScaleFactor: 2.0)`.
- **`main()`:** `ensureInitialized` → `bukaBasisData()` → `ProfilSqlite(db).baca()` → `lokasiAwal = profil.sudahSambutan ? Rute.beranda : Rute.sambutan` → `runApp`. Tidak ada splash Flutter kedua dan tidak ada timer.

- [ ] **Step 1: Tulis tes yang gagal**

Isi Beranda dan Sambutan belum ada, jadi untuk sementara `beranda` dan `sambutan` juga memakai `LayarSegera` dengan judul "Beranda" dan "Sambutan". Tugas 5 dan 6 menggantinya.

```dart
testWidgets('lima slot navigasi dengan label', (t) async {
  await pasangAplikasi(t);
  for (final l in ['Beranda', 'Lahan', 'Riwayat', 'Profil']) {
    expect(find.descendant(of: find.byKey(const Key('navigasi-bawah')),
        matching: find.text(l)), findsOneWidget);
  }
  expect(find.bySemanticsLabel('Periksa daun'), findsOneWidget);
});
testWidgets('tombol kamera membuka Periksa daun tanpa navigasi bawah', (t) async {
  await pasangAplikasi(t);
  await t.tap(find.bySemanticsLabel('Periksa daun'));
  await t.pumpAndSettle();
  expect(find.text('Periksa daun'), findsWidgets);
  expect(find.byKey(const Key('navigasi-bawah')), findsNothing);
});
testWidgets('Kembali dari tab Lahan membuka Beranda', (t) async {
  await pasangAplikasi(t);
  await t.tap(find.text('Lahan'));
  await t.pumpAndSettle();
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
  expect(find.byKey(const Key('layar-beranda')), findsOneWidget);
});
testWidgets('skala teks dibatasi 2,0', (t) async {
  await pasangAplikasi(t, skalaTeks: 3.0);
  final ctx = t.element(find.byKey(const Key('navigasi-bawah')));
  expect(MediaQuery.textScalerOf(ctx).scale(10), 20);
});
testWidgets('bilah navigasi setinggi 72', (t) async {
  await pasangAplikasi(t);
  expect(t.getSize(find.byKey(const Key('navigasi-bawah'))).height, 72);
});
```

Halaman Beranda sementara diberi `Key('layar-beranda')`. Tugas 6 memindahkan kunci ini ke `LayarBeranda`.

- [ ] **Step 2: Jalankan dan pastikan gagal**

Run: `flutter test test/app/navigasi_test.dart`

Expected: FAIL.

- [ ] **Step 3: Implementasikan kerangka sesuai keputusan di atas**

- [ ] **Step 4: Jalankan dan pastikan lulus**

Run: `flutter test && flutter analyze`

Expected: PASS dan tidak ada isu.

- [ ] **Step 5: Commit**

```bash
git add -A && git commit -m "feat: kerangka aplikasi, rute dan navigasi bawah"
```

---

### Tugas 5: S00 Sambutan dan logo

**Files:**
- Create: `lib/features/sambutan/logo_sipadi.dart`, `lib/features/sambutan/layar_sambutan.dart`, `lib/features/beranda/header_beranda.dart`
- Modify: `lib/app/rute.dart` (rute `sambutan` memakai `LayarSambutan`)
- Test: `test/features/sambutan_test.dart`

**Interfaces:**
- Consumes: `profilProvider.notifier.selesaikanSambutan`, `Rute.beranda`.
- Produces:
  - `LogoSipadi({double ukuran = 30})`, berupa `SvgPicture.asset('assets/logo/logo-sipadi.svg')` dengan `excludeFromSemantics: true`.
  - `WordmarkSipadi({double ukuranTeks = 22})`, berupa `Text.rich` "SI" `tinta` dan "PADI" `primer`, bobot 800, `letterSpacing -0.4`, dengan semantik "SIPADI".
  - `LayarSambutan()`.
  - `HeaderBeranda({required double tinggi, String foto = 'assets/gambar/foto/header-sawah.webp'})`, dipakai juga oleh Beranda di Tugas 6. Isinya mengikuti paragraf **Header** di Tugas 6.

Tata letak dari frame S00 di mockup:
- **Header:** `HeaderBeranda` setinggi 54% layar.
- **Logo:** di tengah atas, top 56 + (`padding.top` − 24). Logo 44, lalu wordmark 32 sp.
- **Lembar putih:** mulai di 46% tinggi layar dengan sudut atas `Bentuk.lembar`, padding 28/20. Isinya berurutan:
  - judul "Periksa daun padi langsung dari HP" (`titleLarge`);
  - teks "Tetap bisa dipakai tanpa internet. Foto Anda tidak dikirim ke mana pun." (`bodyLarge`, `tintaLembut`);
  - bidang "Nama panggilan (opsional)" dengan petunjuk "Contoh: Darto", `maxLength` 30 tanpa penghitung, dan `textInputAction: done`.
- **Bilah bawah bertumpuk:** `FilledButton` "Mulai" dan `TextButton` "Lewati".
  - "Mulai" menjalankan `selesaikanSambutan(nama: isian)`.
  - "Lewati" menjalankan `selesaikanSambutan()`.
  - Keduanya lalu menjalankan `context.go(Rute.beranda)`.
  - Kedua tombol nonaktif selama penyimpanan berjalan. Bila simpan gagal, tampilkan snackbar "Gagal menyimpan. Coba lagi.".
- **Teks besar dan keyboard:** isi lembar berada di `SingleChildScrollView` agar tidak overflow saat keyboard terbuka atau teks 200%.

- [ ] **Step 1: Tulis tes yang gagal**

```dart
testWidgets('Mulai menyimpan nama lalu membuka Beranda', (t) async {
  final repo = ProfilMemori();
  await pasangAplikasi(t, lokasiAwal: Rute.sambutan,
      overrides: [profilRepositoryProvider.overrideWithValue(repo)]);
  expect(find.text('Periksa daun padi langsung dari HP'), findsOneWidget);
  await t.enterText(find.byType(TextField), '  Darto ');
  await t.tap(find.text('Mulai'));
  await t.pumpAndSettle();
  expect((await repo.baca()).nama, 'Darto');
  expect((await repo.baca()).sudahSambutan, isTrue);
  expect(find.byKey(const Key('layar-beranda')), findsOneWidget);
});
testWidgets('Lewati tetap memakai nama Petani', (t) async {
  final repo = ProfilMemori();
  await pasangAplikasi(t, lokasiAwal: Rute.sambutan,
      overrides: [profilRepositoryProvider.overrideWithValue(repo)]);
  await t.tap(find.text('Lewati'));
  await t.pumpAndSettle();
  expect((await repo.baca()).nama, 'Petani');
  expect((await repo.baca()).sudahSambutan, isTrue);
});
testWidgets('teks 200% dengan keyboard terbuka tanpa overflow', (t) async {
  await pasangAplikasi(t, lokasiAwal: Rute.sambutan, skalaTeks: 2.0);
  t.view.viewInsets = const FakeViewPadding(bottom: 300);
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
  await t.scrollUntilVisible(find.text('Lewati'), 100);
  expect(find.text('Lewati'), findsOneWidget);
});
testWidgets('foto header gagal: gradasi cadangan', (t) async {
  await t.pumpWidget(const MaterialApp(home: Scaffold(
      body: HeaderBeranda(tinggi: 360, foto: 'assets/tidak-ada.webp'))));
  await t.pumpAndSettle();
  expect(find.byKey(const Key('langit-cadangan')), findsOneWidget);
});
```

- [ ] **Step 2: Jalankan dan pastikan gagal**

Run: `flutter test test/features/sambutan_test.dart`

Expected: FAIL.

- [ ] **Step 3: Implementasikan `logo_sipadi.dart` dan `layar_sambutan.dart`**

- [ ] **Step 4: Jalankan dan pastikan lulus**

Run: `flutter test && flutter analyze`

Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add -A && git commit -m "feat: layar sambutan dan logo SIPADI"
```

---

### Tugas 6: S01 Beranda

**Files:**
- Create: berkas lain di `lib/features/beranda/` (`header_beranda.dart` sudah ada dari Tugas 5)
- Modify: `lib/app/rute.dart` (cabang Beranda memakai `LayarBeranda`)
- Test: `test/features/beranda_test.dart`

**Interfaces:**
- Consumes: `profilProvider`, fungsi dari `format.dart`, `Rute`, `LogoSipadi`, `WordmarkSipadi`.
- Produces:
  - `sealed class CuacaBeranda` dengan tiga turunan:
    - `CuacaTanpaLokasi()`.
    - `CuacaBelumTersedia()`.
    - `CuacaTersedia({required String lokasi, required double suhuC, required DateTime tanggal, required String kondisi, required String ikonAset, required int kelembapanPersen, required double hujanMm, required double anginKmj})`.
  - `class RingkasanLahan({required String id, required String nama, String? varietas, double? luasM2, DateTime? tanggalTanam, String? fotoAset})`.
  - `final cuacaBerandaProvider = Provider<CuacaBeranda>((_) => const CuacaTanpaLokasi())`, dengan komentar `// shortcut: belum ada fitur cuaca, ganti di rencana 6`.
  - `final lahanBerandaProvider = FutureProvider<List<RingkasanLahan>>((_) async => const [])`, dengan komentar `// shortcut: belum ada tabel lahan, ganti di rencana 3`.
  - `final jamProvider = Provider<DateTime Function()>((_) => DateTime.now)`.
  - `LayarBeranda()` dengan `Key('layar-beranda')`.

**Posisi (layar acuan 360 × 760, status bar 24, skala teks ≤ 1,3).** Semua posisi atas ditambah `geser = max(0, padding.top − 24)`. Bagian di dalam header ditempatkan dengan `Stack` + `Positioned`. Bagian di bawah header memakai `Column` di dalam `SingleChildScrollView` dengan jarak tetap, sehingga posisinya jatuh tepat di angka berikut.

| Kunci widget | Atas | Ukuran / catatan |
|---|---|---|
| `header-beranda` | 0 | tinggi 360 + geser. Tinggi 280 + geser bila `CuacaTanpaLokasi` atau `CuacaBelumTersedia` |
| `logo-beranda` | 24 | baris tengah: `LogoSipadi(30)` + jarak 8 + `WordmarkSipadi(22)` |
| `baris-sapaan` | 72 | kiri 16. Avatar `ref/avatar.png` 44, lalu dua baris: sapaan 14 sp `tintaLembut` dan nama 17 sp 700 (`maxLines 1`, elipsis) |
| `kartu-cuaca` | 126 | kiri/kanan 16, tinggi 122 (130 untuk keadaan tanpa lokasi), radius 14, putih 86%, bayangan `0 2 10 rgba(27,33,29,.06)` |
| `tile-hujan` / `tile-angin` | 258 | 160 × 86, x = 16 dan 184, radius 14, putih 86% |
| teks "Menu utama" | header + 16 | 20 sp 700 |
| `menu-lahan` dst. | header + 50 | lima kolom sama lebar. Lingkaran 46, jarak 6, label 13,5 sp 600 |
| `kartu-lahan-0` / `-1` | header + 130 / + 242 | kiri/kanan 16, tinggi 100, jarak 12, latar `kartu`, radius 16, padding 12. Foto 136 × 76 radius 10 |

**Isi kartu cuaca (`CuacaTersedia`):**
- Chip lokasi `ChipAbu` dengan ikon `location_on`, setinggi 28.
- Baris suhu: `formatSuhu` 31 sp 800, garis tegak, lalu `| 15 Des 2026` 13 sp `tintaLembut`.
- Dua chip abu setinggi 26, 11,5 sp 600, berjarak 6: kondisi dengan ikon `cloud`, dan "Kelembapan 78%" dengan ikon `water_drop`.
- "WeatherAPI.com" 10 sp di kanan 14, atas 9.
- Ilustrasi `ikonAset` 72 di kanan 12, atas 28, dengan `excludeSemantics`.
- Kartu bisa diketuk dan menjalankan `context.push(Rute.cuaca)`.

**Tile:** label dengan ikon `ref/tile-hujan.png` atau `ref/tile-angin.png` 22 dalam lingkaran (13,5 sp 600), dan angka 25 sp 800 di kiri 12, bawah 10.

**Keadaan cuaca lain:**
- `CuacaTanpaLokasi`: kartu berisi "Lihat cuaca di sawah Anda" dan `FilledButton` "Pilih wilayah" (push `Rute.cuaca`). Tanpa tile.
- `CuacaBelumTersedia`: kartu satu baris "Cuaca belum tersedia". Tanpa tile.

**Menu utama:**
- Gambar `ref/menu-lahan.png` "Lahan" → `context.go(Rute.lahan)`.
- `ref/menu-penyakit.png` "Penyakit" → push `penyakit`.
- `ref/menu-pantau.png` "Pantau" → push `pantau`.
- `ref/menu-statistik.png` "Statistik" → push `statistik`.
- Lingkaran `krem` dengan ikon `more_horiz` "Lainnya" → `tampilkanLembarLainnya(context)`. Isinya bottom sheet M3 dengan pegangan, berisi tiga `ListTile`: "Cuaca", "Panduan foto" dan "Tentang aplikasi", yang masing-masing menutup lembar lalu push rutenya.
- Setiap butir menu punya area sentuh minimal 48 × 48 dan semantik tombol dengan labelnya.

**Kartu lahan:**
- Foto (`fotoAset`, atau `fluent/padi.png` 48 di atas `wadahPrimer` bila kosong) dan nama (`titleMedium`).
- Chip varietas (`wadahPrimer` / `diAtasWadahPrimer`) dan chip luas `formatLuas` (`wadahLangit` / `diAtasWadahLangit`), masing-masing setinggi 28 dan hanya muncul bila ada.
- "Hari ke-N" `bodyMedium`, hanya bila `tanggalTanam` ada dan N ≥ 1.
- Dalam rencana ini kartu belum bisa diketuk. Rencana 3 menambahkannya.

**Lahan kosong:** `KartuDaftarkanLahan` berisi `fluent/padi.png` 48, "Daftarkan sawah Anda", satu kalimat "Catat lahan agar hasil pemeriksaan bisa dikelompokkan." dan `OutlinedButton` "Tambah lahan" (`go(Rute.lahan)`).

**Lahan sedang dimuat:** dua kotak skeleton berbentuk kartu, hanya bila pemuatan lebih dari 300 ms. **Gagal memuat:** kartu satu baris "Lahan belum bisa dimuat." dengan tombol teks "Coba lagi" (`ref.invalidate`).

**Tata letak mengalir** (`MediaQuery.textScalerOf(context).scale(1) > 1.3`):
- Urutan sama, tanpa `Positioned` dan tinggi tetap.
- Header menjadi latar dari logo sampai tile. Tinggi minimalnya mengikuti isi, dengan `ConstrainedBox(minHeight: 360 + geser)`.
- Kedua tile ditumpuk satu kolom.

**Header:** `Image.asset(foto, fit: cover, alignment: Alignment(0, -0.4), cacheWidth: lebar layar × devicePixelRatio)` ditumpuk dengan `LinearGradient` putih 0,78 / 0,45 / 0 di posisi 0 / 0,4 / 0,7. `errorBuilder` mengembalikan `Container(key: Key('langit-cadangan'))` bergradasi `langitAtas` → `langitBawah`. Status bar memakai ikon gelap (`SystemUiOverlayStyle.dark` lewat `AnnotatedRegion`).

- [ ] **Step 1: Tulis tes yang gagal**

```dart
final contohCuaca = CuacaTersedia(lokasi: 'Kec. Sukamaju', suhuC: 27,
    tanggal: DateTime(2026, 12, 15), kondisi: 'Berawan',
    ikonAset: 'assets/gambar/fluent/cerah_berawan.png',
    kelembapanPersen: 78, hujanMm: 5.1, anginKmj: 8);
final contohLahan = [
  RingkasanLahan(id: 'a', nama: 'Sawah Lor', varietas: 'IR64',
      luasM2: 3000, tanggalTanam: DateTime(2026, 11, 1)),
  const RingkasanLahan(id: 'b', nama: 'Sawah Kidul', varietas: 'Ciherang'),
];
List<Override> isi({CuacaBeranda? cuaca, List<RingkasanLahan>? lahan}) => [
  cuacaBerandaProvider.overrideWithValue(cuaca ?? contohCuaca),
  lahanBerandaProvider.overrideWith((_) async => lahan ?? contohLahan),
  jamProvider.overrideWithValue(() => DateTime(2026, 12, 15, 8)),
];
double atas(WidgetTester t, String k) => t.getTopLeft(find.byKey(Key(k))).dy;

testWidgets('posisi sesuai referensi', (t) async {
  await pasangAplikasi(t, overrides: isi());
  await t.pumpAndSettle();
  expect(atas(t, 'logo-beranda'), closeTo(24, 1));
  expect(atas(t, 'baris-sapaan'), closeTo(72, 1));
  expect(t.getRect(find.byKey(const Key('kartu-cuaca'))),
      rectMoreOrLessEquals(const Rect.fromLTWH(16, 126, 328, 122), epsilon: 1));
  expect(t.getRect(find.byKey(const Key('tile-hujan'))),
      rectMoreOrLessEquals(const Rect.fromLTWH(16, 258, 160, 86), epsilon: 1));
  expect(t.getTopLeft(find.byKey(const Key('tile-angin'))).dx, closeTo(184, 1));
  expect(t.getTopLeft(find.text('Menu utama')).dy, closeTo(376, 1));
  expect(atas(t, 'menu-lahan'), closeTo(410, 1));
  expect(atas(t, 'kartu-lahan-0'), closeTo(490, 1));
  expect(atas(t, 'kartu-lahan-1'), closeTo(602, 1));
  expect(t.getSize(find.byKey(const Key('kartu-lahan-0'))).height, closeTo(100, 1));
});
testWidgets('isi cuaca, sapaan dan lahan', (t) async {
  await pasangAplikasi(t, overrides: isi());
  await t.pumpAndSettle();
  for (final s in ['Selamat pagi', 'Petani', 'Kec. Sukamaju', '27°C',
      'Berawan', 'Kelembapan 78%', 'WeatherAPI.com', '5,1 mm', '8 km/j',
      'Sawah Lor', 'IR64', '3.000 m²', 'Hari ke-45']) {
    expect(find.textContaining(s), findsWidgets, reason: s);
  }
});
testWidgets('tanpa lokasi: kartu ajakan, header 280', (t) async {
  await pasangAplikasi(t, overrides: isi(cuaca: const CuacaTanpaLokasi()));
  await t.pumpAndSettle();
  expect(find.text('Lihat cuaca di sawah Anda'), findsOneWidget);
  expect(find.text('Pilih wilayah'), findsOneWidget);
  expect(find.byKey(const Key('tile-hujan')), findsNothing);
  expect(t.getSize(find.byKey(const Key('header-beranda'))).height, closeTo(280, 1));
  expect(t.getTopLeft(find.text('Menu utama')).dy, closeTo(296, 1));
});
testWidgets('belum ada lahan: ajakan daftar', (t) async {
  await pasangAplikasi(t, overrides: isi(lahan: const []));
  await t.pumpAndSettle();
  expect(find.text('Daftarkan sawah Anda'), findsOneWidget);
  expect(find.text('Tambah lahan'), findsOneWidget);
});
testWidgets('menu Lainnya membuka lembar dan bisa ditutup dengan Kembali', (t) async {
  await pasangAplikasi(t, overrides: isi());
  await t.pumpAndSettle();
  await t.tap(find.text('Lainnya'));
  await t.pumpAndSettle();
  for (final s in ['Cuaca', 'Panduan foto', 'Tentang aplikasi']) {
    expect(find.text(s), findsOneWidget);
  }
  await t.binding.handlePopRoute();
  await t.pumpAndSettle();
  expect(find.text('Tentang aplikasi'), findsNothing);
});
testWidgets('menu Penyakit membuka Info penyakit', (t) async {
  await pasangAplikasi(t, overrides: isi());
  await t.pumpAndSettle();
  await t.tap(find.text('Penyakit'));
  await t.pumpAndSettle();
  expect(find.text('Info penyakit'), findsOneWidget);
});
testWidgets('status bar 40: semua bergeser 16', (t) async {
  await pasangAplikasi(t, overrides: isi(), atasStatus: 40);
  await t.pumpAndSettle();
  expect(atas(t, 'logo-beranda'), closeTo(40, 1));
  expect(atas(t, 'kartu-cuaca'), closeTo(142, 1));
  expect(t.getSize(find.byKey(const Key('header-beranda'))).height, closeTo(376, 1));
});
testWidgets('teks 200%: tata letak mengalir, tanpa overflow', (t) async {
  await pasangAplikasi(t, overrides: isi(), skalaTeks: 2.0);
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
  final hujan = t.getRect(find.byKey(const Key('tile-hujan')));
  expect(t.getTopLeft(find.byKey(const Key('tile-angin'))).dy,
      greaterThanOrEqualTo(hujan.bottom));
});
testWidgets('nama panjang satu baris dengan elipsis', (t) async {
  final repo = ProfilMemori()..profil = Profil(nama: 'a' * 30, sudahSambutan: true);
  await pasangAplikasi(t, overrides: [
    ...isi(), profilRepositoryProvider.overrideWithValue(repo)]);
  await t.pumpAndSettle();
  final teks = t.widget<Text>(find.text('a' * 30));
  expect((teks.maxLines, teks.overflow), (1, TextOverflow.ellipsis));
});
```

Agar tes nama panjang bisa ditulis seperti di atas, `ProfilMemori` di Tugas 3 punya kolom `Profil profil` yang bisa diubah.

- [ ] **Step 2: Jalankan dan pastikan gagal**

Run: `flutter test test/features/beranda_test.dart`

Expected: FAIL.

- [ ] **Step 3: Implementasikan berkas `features/beranda/` sesuai tabel dan keputusan di atas**

Bungkus header dengan `RepaintBoundary`.

- [ ] **Step 4: Jalankan dan pastikan lulus**

Run: `flutter test && flutter analyze`

Expected: PASS.

- [ ] **Step 5: Bandingkan secara visual dengan mockup**

Run: `flutter test --update-goldens test/features/beranda_golden_test.dart`

Tes golden ini memompa Beranda dengan `isi()` di 360 × 760, setelah memuat font asli lewat `FontLoader('PlusJakartaSans')` dari `assets/fonts/`. Simpan hasilnya di `test/features/goldens/beranda.png`.

Bandingkan gambar itu berdampingan dengan frame S01 mockup. Tangkapan mockup dibuat dengan perintah:

```
C:/Users/hp_5c/.claude/skills/impeccable/scripts/impeccable shot docs/mockup/sipadi-mockup.html --viewport 1200x900 --out .impeccable/review
```

Expected: posisi, warna dan ikon sama. Bedanya hanya ikon UI, karena tes golden tidak memuat font simbol.

- [ ] **Step 6: Commit**

```bash
git add -A && git commit -m "feat: layar beranda sesuai referensi"
```

---

### Tugas 7: Nama, ikon aplikasi dan splash beranimasi Android

**Files:**
- Modify: `android/app/src/main/AndroidManifest.xml` (`android:label="SIPADI"`), `android/app/build.gradle.kts` (`minSdk = 26`), `android/app/src/main/res/drawable/launch_background.xml`, `android/app/src/main/res/drawable-v21/launch_background.xml`, `android/app/src/main/res/values/styles.xml`
- Create:
  - `res/values-v31/styles.xml`
  - `res/mipmap-anydpi-v26/ic_launcher.xml`
  - `res/drawable/ic_launcher_latar.xml`
  - `res/drawable/ic_launcher_depan.xml`
  - `res/drawable/ic_launcher_mono.xml`
  - `res/drawable/logo_sipadi.xml`
  - `res/drawable/splash_logo_animasi.xml`
  - `res/drawable/splash_wordmark.xml`
  - `tool/buat_wordmark.py`
- Delete: `res/mipmap-*/ic_launcher.png`, `res/values-night/styles.xml` (tema terang saja)

**Interfaces:**
- Consumes: `assets/logo/logo-sipadi.svg` (viewBox 96) dan `assets/fonts/PlusJakartaSans-ExtraBold.ttf`.
- Produces: resource Android di atas. Tidak ada kode Dart.

Keputusan penerjemahan SVG ke VectorDrawable:
- **Bentuk dasar.** `rect rx=26` menjadi path bersudut busur. Setiap `ellipse rx ry` dengan `transform="translate(x y) rotate(a)"` menjadi `<group translateX=x translateY=y rotation=a>`. Grup itu berisi grup dalam bernama `bulir_N` yang memegang skala, dan grup dalam itu berisi path elips di titik asal: `M-rx,0 a rx,ry 0 1,0 2rx,0 a rx,ry 0 1,0 -2rx,0`. VectorDrawable menerapkan skala, lalu rotasi, lalu translasi, sehingga hasilnya sama dengan SVG.
- **Gradasi.** Gradasi memakai `<aapt:attr name="android:fillColor"><gradient .../></aapt:attr>` dengan warna dan stop dari SVG. Kilau radial memakai `#42FFFFFF` → `#00FFFFFF`.
- **Ikon adaptif.** Viewport 108.
  - Lapisan belakang: kotak penuh dengan gradasi latar dan kilau.
  - Lapisan depan: sudut, daun, batang dan bulir, di dalam `group scaleX/Y=0.6875 translateX/Y=21` agar muat di zona aman 66.
  - Monokrom: path yang sama dengan isi `#FF000000`.
- **`logo_sipadi.xml`.** Logo diam lengkap (viewport 96) untuk `launch_background` Android 8–11. Di `launch_background`, item ini memakai `android:gravity="center"`, `android:width="128dp"` dan `android:height="128dp"` di atas latar putih.
- **`splash_logo_animasi.xml`.** Ini `animated-vector` dengan vector inline berviewport 240 dan ukuran 240dp. Semua seni berada di `group translateX/Y=56 scaleX/Y=1.3333`, sehingga kotak logo 128 dp muat di lingkaran aman 160. Animator dipasang inline per target, mengikuti desain bagian 6 Splash:

  | Target | Properti | Nilai | Mulai / durasi (ms) | Interpolator |
  |---|---|---|---|---|
  | grup `kotak` (pivot 48,48) | scaleX, scaleY | 0,82 → 1 | 0 / 260 | `@android:interpolator/fast_out_slow_in` |
  | path latar dan kilau | fillAlpha | 0 → 1 | 0 / 260 | sama |
  | grup `sudut_1..4` | translateX/Y | ±7 → 0 (keluar dari pusat) | 120 / 300 | sama |
  | path `batang` | trimPathEnd | 0 → 1 | 260 / 300 | `@android:interpolator/fast_out_slow_in` |
  | grup `daun` (pivot 43.5,64.5) | scaleX, scaleY | 0,3 → 1 | 420 / 260 | sama |
  | grup `bulir_1..8` | scaleX, scaleY | 0 → 1 | 525 + 45·(N−1) / 160 | sama |
  | grup `pindai` | translateY | 0 → 57 | 700 / 300 | `@android:interpolator/fast_out_linear_in` |
  | path `pindai` | strokeAlpha | 0 → 0,95 → 0 (keyframe 0 / 0,2 / 1) | 700 / 300 | sama |

  - Durasi per bulir 160 ms, bukan 200 ms seperti di mockup, agar bulir terakhir selesai tepat di 1000 ms.
  - Sebelum animasinya mulai, batang (`trimPathEnd` awal 0), daun dan bulir (skala awal 0) serta pindai (`strokeAlpha` awal 0) sudah tersembunyi lewat nilai awal di vector.
  - Garis pindai berupa path horizontal `M22,17 H74` dengan stroke `#B4F2C4`, lebar 2.
- **Wordmark.** `tool/buat_wordmark.py` (dijalankan dengan `python -P`) memakai fontTools `SVGPathPen` untuk mengubah glif "SIPADI" ExtraBold menjadi `splash_wordmark.xml`, dengan "SI" `#1B211D` dan "PADI" `#2E7D32`, tinggi 40dp. Animasi naik dan memudar pada wordmark (desain 600–900 ms) tidak bisa dibuat di sistem, karena gambar branding Android 12 statis. Catat penyimpangan ini di `docs/DESAIN_UIUX_SIPADI.md` bagian 6 Splash.
- **`values-v31/styles.xml`.** `LaunchTheme` memakai `windowSplashScreenBackground #FFFFFF`, `windowSplashScreenAnimatedIcon @drawable/splash_logo_animasi`, `windowSplashScreenAnimationDuration 1000` dan `windowSplashScreenBrandingImage @drawable/splash_wordmark`. `NormalTheme` tetap seperti `values/styles.xml`.

- [ ] **Step 1: Buat resource sesuai keputusan di atas dan jalankan generator wordmark**

Run: `python -P tool/buat_wordmark.py assets/fonts/PlusJakartaSans-ExtraBold.ttf android/app/src/main/res/drawable/splash_wordmark.xml`

Expected: berkas XML terbentuk dan berisi 6 elemen `<path>`.

- [ ] **Step 2: Bangun APK debug**

Run: `flutter build apk --debug`

Expected: `✓ Built build/app/outputs/flutter-apk/app-debug.apk`. Bila gagal karena lisensi SDK, pengguna perlu menjalankan `flutter doctor --android-licenses` sendiri, karena perintah itu interaktif. Laporkan dan berhenti.

- [ ] **Step 3: Periksa di perangkat atau emulator Android 12 ke atas**

Run: `flutter run --release`

Expected:
- Cold start menampilkan animasi logo 1 detik (kotak, sudut, batang, daun, bulir, sapuan) dan wordmark di bawah.
- Setelah itu S00 tampil pada instalasi pertama, atau S01 bila sudah pernah dibuka.
- Ikon di peluncur berbentuk logo dengan latar gradasi hijau, dan ikon bertema Android 13 menampilkan siluet.
- Bila tidak ada perangkat, tulis langkah ini sebagai belum diperiksa.

- [ ] **Step 4: Jalankan seluruh pemeriksaan**

Run: `flutter analyze && flutter test`

Expected: tidak ada isu dan semua tes lulus.

- [ ] **Step 5: Commit**

```bash
git add -A && git commit -m "feat: ikon adaptif dan splash beranimasi Android"
```

---

## Di luar rencana ini (disengaja)

- **Bagian Beranda yang belum ada.** Penanda "Offline" di Beranda butuh pemantau koneksi (rencana 5). Kartu "Pemantauan berjalan" muncul di rencana 4.
- **Ikon `aset/ref`.** Ikon ini masih hasil potongan beresolusi rendah dari gambar referensi (sekitar 138 px). Versi HD menunggu keputusan pengguna.
- **Pengaturan ukuran teks.** Pilihan Normal / Besar / Sangat besar ada di rencana 7. Rencana ini hanya membatasi skala sistem di 2,0.
