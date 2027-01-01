import 'package:flutter_test/flutter_test.dart';
import 'package:padi_scan/features/deteksi/kelas_daun.dart';
import 'package:padi_scan/features/panduan/draf_panduan.dart';
import 'package:padi_scan/features/panduan/panduan.dart';

import '../../bantu/konten.dart';

void main() {
  DrafPanduan draf([KelasDaun k = KelasDaun.blasDaun]) => DrafPanduan.dariJson(isiBawaan(k));

  test('keempat panduan bawaan lengkap dan tidak berubah saat ditulis ulang', () {
    for (final k in KelasDaun.values) {
      final d = draf(k);
      expect(d.kekurangan(), isEmpty, reason: k.nama);
      expect(DrafPanduan.dariJson(d.keJson()).perubahan(d), isEmpty, reason: k.nama);
      final p = Panduan.dariJson(d.keJson(), versi: 1, terbit: DateTime(2027));
      expect(p.gambar.single.berkas, startsWith('assets/'));
      expect(p.sumber.length, d.sumber.length);
    }
  });

  test('langkah tetap menunjuk sumbernya saat sumber lain dihapus', () {
    final d = draf();
    final baru = SumberDraf(judul: 'B', lembaga: 'Dinas', tautan: 'https://b.id');
    d.sumber.insert(0, baru);
    expect(d.keJson()['penanganan'], everyElement(containsPair('sumber', 1)));
    d.hapusSumber(baru);
    expect(d.keJson()['penanganan'], everyElement(containsPair('sumber', 0)));
    d.hapusSumber(d.sumber.single);
    expect(d.kekurangan(), {
      BagianDraf.penanganan: 'sumber kurang',
      BagianDraf.pencegahan: 'sumber kurang',
    });
  });

  test('langkah daun sehat boleh tanpa sumber, tetapi tanpa bagian kimia', () {
    final d = draf(KelasDaun.daunSehat);
    final s = SumberDraf(judul: 'A', lembaga: 'Dinas', tautan: 'https://a.id', resmi: true);
    d.sumber.add(s);
    d.kimia.add(LangkahDraf(judul: 'X', sumber: s));
    expect(d.kekurangan(), {BagianDraf.kimia: 'tidak berlaku untuk daun sehat'});
  });

  test('pengendalian kimia wajib bersumber resmi', () {
    final d = draf();
    d.kimia.add(LangkahDraf(judul: 'Anjuran', sumber: d.sumber.single));
    expect(d.kekurangan(), {BagianDraf.kimia: 'perlu sumber resmi'});
    d.sumber.single.resmi = true;
    expect(d.kekurangan(), isEmpty);
    final p = Panduan.dariJson(d.keJson(), versi: 1, terbit: DateTime(2027));
    expect(p.kimia.single.judul, 'Anjuran');
  });

  test('gambar paling banyak tiga, paling sedikit satu, dan wajib berkredit', () {
    final d = draf();
    final g = d.gambar.single;
    d.gambar.addAll([g, g]);
    expect(d.kekurangan(), isEmpty);
    d.gambar.add(g);
    expect(d.kekurangan(), {BagianDraf.gambar: 'paling banyak 3'});
    d.gambar.clear();
    expect(d.kekurangan(), {BagianDraf.gambar: 'belum ada'});
    d.gambar.add(g);
    d.kreditGambar = ' ';
    expect(d.kekurangan(), {BagianDraf.gambar: 'asal foto belum diisi'});
  });

  test('nama berkas gambar dari server tidak boleh menjadi jalur', () {
    for (final nama in ['../profil.db', 'a/b.jpg', 'abc.jpg', 'assets/../x.webp']) {
      final d = DrafPanduan.dariJson({
        ...isiBawaan(KelasDaun.blasDaun),
        'gambar': [
          {'berkas': nama, 'jenis': 'gejala', 'fileId': 'x'},
        ],
      });
      expect(d.kekurangan(), {BagianDraf.gambar: 'gambar tidak dikenal'}, reason: nama);
    }
  });

  test('tautan sumber harus alamat web', () {
    final d = draf();
    for (final t in ['', 'bukan tautan', 'javascript:alert(1)', 'https://']) {
      d.sumber.single.tautan = t;
      expect(d.kekurangan(), {BagianDraf.sumber: 'belum lengkap'}, reason: t);
    }
  });

  test('ringkasan perubahan menyebut bagian, gambar baru, dan langkahnya', () {
    final lama = draf();
    final d = draf()..ciri = 'Baru';
    d.penanganan[1].isi = 'Diganti';
    d.gambar.add(GambarPanduan.dariJson(gambarUji('a', jenis: 'penanganan').$1));
    expect(d.perubahan(lama), ['1 gambar baru', 'Deskripsi', 'Langkah 2']);
    final urut = draf();
    urut.penanganan.insert(0, urut.penanganan.removeLast());
    expect(urut.perubahan(lama), ['Langkah 1', 'Langkah 2']);
  });
}
