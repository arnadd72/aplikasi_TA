import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/rute.dart';
import '../../core/tema/ikon.dart';
import '../../core/tema/tema.dart';

const _gayaLabel = TextStyle(
  fontSize: 13.5,
  height: 1.26,
  fontWeight: FontWeight.w600,
  color: Warna.tinta,
);

/// Empat ikon menu utama (desain S01 butir 3).
class MenuUtama extends StatelessWidget {
  const MenuUtama({super.key});

  @override
  Widget build(BuildContext context) {
    Widget gambar(String nama) => ClipOval(
          child: Image.asset('assets/gambar/ref/$nama.png',
              width: 46, height: 46, cacheWidth: 138, fit: BoxFit.cover),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Butir(kunci: 'menu-lahan', label: 'Lahan', ikon: gambar('menu-lahan'),
            ketuk: () => context.go(Rute.lahan)),
        _Butir(kunci: 'menu-penyakit', label: 'Penyakit', ikon: gambar('menu-penyakit'),
            ketuk: () => context.push(Rute.penyakit)),
        _Butir(
          kunci: 'menu-cuaca',
          label: 'Cuaca',
          ikon: Container(
            width: 46,
            height: 46,
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Warna.wadahLangit, shape: BoxShape.circle),
            child: Image.asset('assets/gambar/fluent/cerah_berawan.png', cacheWidth: 90),
          ),
          ketuk: () => context.push(Rute.cuaca),
        ),
        _Butir(
          kunci: 'menu-lainnya',
          label: 'Lainnya',
          ikon: Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(color: Warna.krem, shape: BoxShape.circle),
            child: const Icon(Ikon.moreHoriz, color: Warna.tinta),
          ),
          ketuk: () => tampilkanLembarLainnya(context),
        ),
      ],
    );
  }
}

class _Butir extends StatelessWidget {
  const _Butir({required this.kunci, required this.label, required this.ikon, required this.ketuk});

  final String kunci;
  final String label;
  final Widget ikon;
  final VoidCallback ketuk;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          key: Key(kunci),
          onTap: ketuk,
          borderRadius: BorderRadius.circular(Bentuk.sedang),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Column(
              children: [
                ikon,
                const SizedBox(height: 6),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: _gayaLabel),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lembar "Lainnya": Panduan foto dan Tentang aplikasi.
Future<void> tampilkanLembarLainnya(BuildContext context) {
  final router = GoRouter.of(context);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (lembar) {
      Widget butir(IconData ikon, String label, String rute) => ListTile(
            minTileHeight: 56,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(ikon, color: Warna.tinta),
            title: Text(label, style: Theme.of(lembar).textTheme.bodyLarge),
            onTap: () {
              Navigator.of(lembar).pop();
              router.push(rute);
            },
          );
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 16),
              decoration: BoxDecoration(
                color: Warna.pegangan,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            butir(Ikon.photoCamera, 'Panduan foto', Rute.panduanFoto),
            butir(Ikon.info, 'Tentang aplikasi', Rute.tentang),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );
}
