import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../inti/bahasa.dart';
import '../inti/gudang.dart';
import '../inti/model.dart';
import '../inti/tema.dart';

const redup = TextStyle(color: teksRedup, fontSize: 13);
const tebal = TextStyle(fontWeight: FontWeight.w700, fontSize: 15);
const uang = TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: hijau);

void kilat(BuildContext c, String t) => ScaffoldMessenger.of(c)
  ..clearSnackBars()
  ..showSnackBar(SnackBar(duration: const Duration(milliseconds: 2500), content: Text(t)));

Future<T?> buka<T>(BuildContext c, Widget w) {
  // Pemberitahuan lama jangan sampai menutupi tombol di layar baru.
  ScaffoldMessenger.of(c).clearSnackBars();
  return Navigator.of(c).push<T>(MaterialPageRoute(builder: (_) => w));
}

IconData ikonJenis(Jenis j) => switch (j) { Jenis.wisata => Icons.confirmation_number_outlined, Jenis.penginapan => Icons.hotel_outlined, Jenis.guide => Icons.explore_outlined };

String inisial(String n) => n.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).take(2).map((s) => s[0]).join().toUpperCase();

/// Gambar dari aset aplikasi atau berkas di HP.
class Gambar extends StatelessWidget {
  const Gambar(this.alamat, {super.key, this.lebar, this.tinggi, this.fit = BoxFit.cover, this.posisi = Alignment.center});
  final String alamat;
  final double? lebar, tinggi;
  final BoxFit fit;
  final Alignment posisi;

  @override
  Widget build(BuildContext context) {
    Widget kosong(_, _, _) => Container(
          width: lebar,
          height: tinggi,
          color: hijauLembut,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.photo_camera_outlined, color: hijau),
            Text(tr('Foto belum tersedia', 'No photo yet'), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: hijau)),
          ]),
        );
    if (alamat.isEmpty) return kosong(null, null, null);
    return alamat.startsWith('assets/')
        ? Image.asset(alamat, width: lebar, height: tinggi, fit: fit, alignment: posisi, errorBuilder: kosong)
        : Image.file(File(alamat), width: lebar, height: tinggi, fit: fit, alignment: posisi, errorBuilder: kosong);
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.nama, {super.key, this.jari = 28});
  final String nama;
  final double jari;
  @override
  Widget build(BuildContext context) => CircleAvatar(radius: jari, backgroundColor: hijau, foregroundColor: Colors.white, child: Text(inisial(nama), textScaler: TextScaler.noScaling, style: TextStyle(fontWeight: FontWeight.w700, fontSize: jari * .68)));
}

class Kartu extends StatelessWidget {
  const Kartu({super.key, required this.child, this.onTap, this.isi = const EdgeInsets.all(14)});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets isi;
  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 1.5,
        shadowColor: const Color(0x55003C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: isi, child: child)),
      );
}

class Baris extends StatelessWidget {
  const Baris(this.ikon, this.teks, {super.key});
  final IconData ikon;
  final String teks;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(ikon, size: 17, color: teksRedup), const SizedBox(width: 6), Expanded(child: Text(teks, style: redup))]),
      );
}

class KunciIsi extends StatelessWidget {
  const KunciIsi(this.kunci, this.isi, {super.key});
  final String kunci, isi;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFD6E2D8)))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 2, child: Text(kunci, style: redup)),
          const SizedBox(width: 12),
          Expanded(flex: 3, child: Text(isi, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );
}

class Lencana extends StatelessWidget {
  const Lencana(this.teks, {super.key, required this.latar, required this.warna});
  factory Lencana.pesanan(StatusPesanan s) => switch (s) {
        StatusPesanan.lunas => Lencana(s.nama, latar: const Color(0xFFD9EFDF), warna: const Color(0xFF00471F)),
        StatusPesanan.tunggu => Lencana(s.nama, latar: const Color(0xFFFFF3CD), warna: const Color(0xFF7A5200)),
        StatusPesanan.belum => Lencana(s.nama, latar: const Color(0xFFFDECEA), warna: const Color(0xFF8F1D17)),
        StatusPesanan.batal => Lencana(s.nama, latar: const Color(0xFFE9ECEA), warna: const Color(0xFF4A544D)),
      };
  final String teks;
  final Color latar, warna;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(12)),
        child: Text(teks, style: TextStyle(color: warna, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}

enum Nada { biasa, awas, galat }

class Kotak extends StatelessWidget {
  const Kotak(this.teks, {super.key, this.judul, this.nada = Nada.biasa});
  final String teks;
  final String? judul;
  final Nada nada;
  @override
  Widget build(BuildContext context) {
    final (b, w) = switch (nada) {
      Nada.biasa => (hijauLembut, const Color(0xFF16291B)),
      Nada.awas => (const Color(0xFFFFF3CD), const Color(0xFF5C3E00)),
      Nada.galat => (const Color(0xFFFDECEA), const Color(0xFF7D1A14)),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: b, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (judul != null) Text(judul!, style: TextStyle(color: w, fontWeight: FontWeight.w700)),
        Text(teks, style: TextStyle(color: w)),
      ]),
    );
  }
}

class Kosong extends StatelessWidget {
  const Kosong(this.ikon, this.judul, this.teks, {super.key, this.aksi});
  final IconData ikon;
  final String judul, teks;
  final Widget? aksi;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
        child: Column(children: [
          Icon(ikon, size: 48, color: teksRedup),
          const SizedBox(height: 10),
          Text(judul, textAlign: TextAlign.center, style: tebal.copyWith(fontSize: 17)),
          const SizedBox(height: 4),
          Text(teks, textAlign: TextAlign.center, style: redup),
          if (aksi != null) Padding(padding: const EdgeInsets.only(top: 14), child: aksi),
        ]),
      );
}

class JudulBagian extends StatelessWidget {
  const JudulBagian(this.teks, {super.key, this.aksi, this.onAksi});
  final String teks;
  final String? aksi;
  final VoidCallback? onAksi;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(children: [
            Expanded(child: Text(teks, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
            if (aksi != null) TextButton(onPressed: onAksi, child: Text(aksi!)),
          ]),
        ),
      );
}

class TotalHarga extends StatelessWidget {
  const TotalHarga({super.key, required this.label, required this.nilai, this.rumus = ''});
  final String label, rumus;
  final int nilai;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: hijau, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
            if (rumus.isNotEmpty) Text(rumus, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ])),
          const SizedBox(width: 10),
          Text(rupiah(nilai), key: const Key('total'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
        ]),
      );
}

/// Isian teks dengan label di atasnya.
class Isian extends StatelessWidget {
  const Isian(this.kunci, this.label, this.c, {super.key, this.galat, this.bantuan, this.angka = false, this.sandi = false, this.baris = 1, this.papan, this.onChanged});
  final String kunci, label;
  final TextEditingController c;
  final String? galat, bantuan;
  final bool angka, sandi;
  final int baris;
  final TextInputType? papan;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LabelIsian(label),
          TextField(
            key: Key('isi-$kunci'),
            controller: c,
            obscureText: sandi,
            maxLines: baris,
            keyboardType: angka ? TextInputType.number : papan ?? (baris > 1 ? TextInputType.multiline : null),
            inputFormatters: [if (angka) FilteringTextInputFormatter.digitsOnly, if (angka) LengthLimitingTextInputFormatter(9)],
            onChanged: onChanged,
            decoration: InputDecoration(errorText: galat, helperText: bantuan),
          ),
        ]),
      );
}

class LabelIsian extends StatelessWidget {
  const LabelIsian(this.teks, {super.key});
  final String teks;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(teks, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)));
}

/// Kotak pilih foto dari galeri.
class PilihFoto extends StatelessWidget {
  const PilihFoto({super.key, required this.foto, required this.onUbah, this.galat});
  final String foto;
  final ValueChanged<String> onUbah;
  final String? galat;

  Future<void> _ambil(BuildContext c) async {
    try {
      final f = await Lingkup.baca(c).ambilFoto?.call();
      if (f != null) onUbah(f);
    } catch (_) {
      if (c.mounted) kilat(c, tr('Foto tidak bisa dibuka. Coba foto lain.', 'The photo could not be opened. Try another one.'));
    }
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (foto.isEmpty)
          OutlinedButton(
            key: const Key('pilih-foto'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(120), backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), side: BorderSide(color: galat == null ? const Color(0xFF7FA98B) : merah, width: 1.5)),
            onPressed: () => _ambil(context),
            child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.add_a_photo_outlined, size: 32), const SizedBox(height: 6), Text(tr('Pilih foto', 'Choose photo'))]),
          )
        else ...[
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Container(color: const Color(0xFFE3E8E4), child: Gambar(foto, tinggi: 240, fit: BoxFit.contain))),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: () => onUbah(''), icon: const Icon(Icons.close), label: Text(tr('Ganti foto', 'Change photo'))),
        ],
        if (galat != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(galat!, style: const TextStyle(color: merah, fontWeight: FontWeight.w600, fontSize: 13))),
      ]);
}

/// Pilihan bentuk kapsul, bisa digeser ke samping.
class Kapsul extends StatelessWidget {
  const Kapsul({super.key, required this.pilihan, required this.nilai, required this.onPilih, this.lipat = false});
  final List<(String, String)> pilihan;
  final String? nilai;
  final ValueChanged<String> onPilih;
  final bool lipat;
  @override
  Widget build(BuildContext context) {
    final anak = [
      for (final (k, t) in pilihan)
        ChoiceChip(
          key: Key('kapsul-$k'),
          label: Text(t),
          selected: k == nilai,
          onSelected: (_) => onPilih(k),
          showCheckmark: false,
          selectedColor: hijau,
          backgroundColor: Colors.white,
          labelStyle: TextStyle(color: k == nilai ? Colors.white : const Color(0xFF16291B), fontWeight: FontWeight.w600, fontSize: 13),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          shape: const StadiumBorder(side: BorderSide(color: Color(0xFFC4D4C8))),
        ),
    ];
    return lipat ? Wrap(spacing: 8, children: anak) : SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Row(children: [for (final a in anak) Padding(padding: const EdgeInsets.only(right: 8), child: a)]));
  }
}

/// Kartu wisata, penginapan, atau pemandu dalam daftar.
class KartuItem extends StatelessWidget {
  const KartuItem(this.x, {super.key, this.onTap, this.bawah});
  final Item x;
  final VoidCallback? onTap;
  final Widget? bawah;
  @override
  Widget build(BuildContext context) {
    final guide = x.jenis == Jenis.guide;
    return Kartu(
      onTap: onTap,
      isi: EdgeInsets.zero,
      child: Column(children: [
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(width: 108, child: guide ? Container(color: hijauLembut, alignment: Alignment.center, child: Avatar(x.nama)) : Stack(fit: StackFit.expand, children: [Gambar(x.foto)])),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 108),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(x.nama, style: tebal),
                    if (guide) Baris(Icons.translate, x.bahasa) else Baris(Icons.place_outlined, x.lokasi),
                    if (guide) Baris(Icons.star_outline, x.pengalaman),
                    if (x.jenis == Jenis.wisata) Baris(Icons.confirmation_number_outlined, x.stok > 0 ? '${tr('Stok', 'Stock')} ${x.stok}' : tr('Tiket habis', 'Sold out')),
                    if (x.fasilitas.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(x.fasilitas, style: redup)),
                    const SizedBox(height: 6),
                    HargaSatuan(x),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        ?bawah,
      ]),
    );
  }
}

class HargaSatuan extends StatelessWidget {
  const HargaSatuan(this.x, {super.key, this.besar = false});
  final Item x;
  final bool besar;
  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(children: [
        TextSpan(text: rupiah(x.harga), style: uang.copyWith(fontSize: besar ? 21 : 15)),
        TextSpan(text: ' / ${x.jenis.satuan}', style: redup),
      ]));
}

class TidakAda extends StatelessWidget {
  const TidakAda({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(tr('Tidak tersedia', 'Unavailable'))), body: Kosong(Icons.info_outline, tr('Data tidak tersedia', 'Data unavailable'), tr('Data ini sudah dihapus atau bukan milik Anda.', 'It was deleted or does not belong to you.')));
}

Future<bool> tanya(BuildContext c, String judul, String teks, String ya) async =>
    await showDialog<bool>(
      context: c,
      builder: (c) => AlertDialog(title: Text(judul), content: Text(teks), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Kembali', 'Go back'))),
        FilledButton(key: const Key('ya'), style: FilledButton.styleFrom(backgroundColor: merah), onPressed: () => Navigator.pop(c, true), child: Text(ya)),
      ]),
    ) ??
    false;

class PilihBahasa extends StatelessWidget {
  const PilihBahasa({super.key});
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context);
    return SegmentedButton<bool>(
      style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(56, 48))),
      showSelectedIcon: false,
      segments: const [ButtonSegment(value: false, label: Text('ID', key: Key('bahasa-id'))), ButtonSegment(value: true, label: Text('EN', key: Key('bahasa-en')))],
      selected: {Bahasa.en},
      onSelectionChanged: (s) => g.gantiBahasa(s.first),
    );
  }
}
