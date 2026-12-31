import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/format.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';
import '../deteksi/layar_hasil.dart' show LabelKondisi;
import '../deteksi/pemeriksaan.dart';
import 'layar_detail_riwayat.dart';

/// Membuka detail [p]. Mengembalikan true bila petani menghapusnya di sana.
Future<bool> bukaHasil(BuildContext context, WidgetRef ref, Pemeriksaan p,
    {required String asal}) async {
  final hapus = await Navigator.of(context, rootNavigator: true)
      .push<bool>(MaterialPageRoute(builder: (_) => LayarDetailRiwayat(p, asal: asal)));
  if (hapus != true || !context.mounted) return false;
  final pesan = ScaffoldMessenger.of(context);
  try {
    await ref.read(pemeriksaanRepositoryProvider).hapus(p);
  } catch (e) {
    debugPrint('Hasil gagal dihapus: $e');
    pesan.showSnackBar(const SnackBar(content: Text('Gagal menghapus. Coba lagi.')));
    return false;
  }
  pesan.showSnackBar(const SnackBar(content: Text('Hasil dihapus')));
  if (context.mounted) ref.invalidate(riwayatProvider);
  return true;
}

const double sisiFotoBaris = 64;
const double sudutFotoBaris = 10;

class BarisRiwayat extends StatelessWidget {
  BarisRiwayat(this.hasil,
      {required this.keterangan, required this.asal, required this.ketuk})
      : super(key: Key('riwayat-${hasil.id}'));

  final Pemeriksaan hasil;

  /// Lahan, tanggal atau jam di bawah kondisi.
  final String keterangan;

  /// Layar tempat baris ini berada, lihat [tagFotoRiwayat].
  final String asal;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final foto = Image.file(
      hasil.foto,
      width: sisiFotoBaris,
      height: sisiFotoBaris,
      cacheWidth: 256,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: Warna.kartuTegas,
        child: SizedBox.square(
            dimension: sisiFotoBaris, child: Icon(Ikon.eco, color: Warna.tintaLembut)),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: ketuk,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration:
                const BoxDecoration(border: Border(bottom: BorderSide(color: Warna.garis))),
            child: Row(
              spacing: 12,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(sudutFotoBaris),
                  child: HeroMode(
                    enabled: !MediaQuery.disableAnimationsOf(context),
                    child: Hero(
                      tag: tagFotoRiwayat(asal, hasil.id),
                      // Foto kecil sudah termuat, jadi tidak kosong selama membesar.
                      flightShuttleBuilder: (_, _, _, _, _) => Image(
                          image: foto.image, fit: BoxFit.cover, errorBuilder: foto.errorBuilder),
                      child: foto,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      LabelKondisi(hasil.kelas, hasil.kelas.nama),
                      Text(keterangan,
                          style: teks.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Text(formatSkor(hasil.skor),
                    semanticsLabel: 'Skor ${formatSkor(hasil.skor)}',
                    style: teks.titleMedium!.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
