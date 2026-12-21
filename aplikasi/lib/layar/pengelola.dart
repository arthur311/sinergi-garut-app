import 'package:flutter/material.dart';

import '../inti/bahasa.dart';
import '../inti/gudang.dart';
import '../inti/model.dart';
import '../inti/tema.dart';
import 'pesanan.dart';
import 'umum.dart';

String _tambah(Jenis j) => switch (j) { Jenis.wisata => tr('Tambah wisata', 'Add attraction'), Jenis.penginapan => tr('Tambah penginapan', 'Add lodging'), Jenis.guide => tr('Tambah profil', 'Add profile') };

class HalamanData extends StatelessWidget {
  const HalamanData({super.key});

  Future<void> _hapus(BuildContext c, Gudang g, Item x) async {
    final n = g.pesananAktif(x);
    if (n > 0) return kilat(c, tr('Tidak bisa dihapus: masih ada $n pesanan aktif.', 'Cannot delete: $n active booking(s) remain.'));
    if (await tanya(c, tr('Hapus data ini?', 'Delete this entry?'), '${x.nama}. ${tr('Data yang dihapus tidak bisa dikembalikan.', 'This cannot be undone.')}', tr('Hapus', 'Delete')) && g.hapusItem(x) && c.mounted) kilat(c, tr('Data dihapus.', 'Deleted.'));
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), j = g.peran?.kelola ?? Jenis.wisata, d = g.dataku;
    return Scaffold(
      appBar: AppBar(title: Text(switch (j) { Jenis.wisata => tr('Wisata saya', 'My attractions'), Jenis.penginapan => tr('Penginapan saya', 'My lodging'), Jenis.guide => tr('Profil pemandu', 'Guide profile') })),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        FilledButton.icon(key: const Key('tambah-data'), onPressed: () => buka(context, const HalamanForm()), icon: const Icon(Icons.add), label: Text(_tambah(j))),
        const SizedBox(height: 12),
        if (d.isEmpty) Kosong(Icons.inbox_outlined, tr('Belum ada data', 'No data yet'), tr('Tambahkan data pertama Anda. Data lama bisa ditetapkan admin ke akun ini.', 'Add your first entry. An admin can also assign existing data to this account.')),
        for (final x in d)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: KartuItem(
              x,
              bawah: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Expanded(child: OutlinedButton.icon(key: Key('ubah-${x.id}'), onPressed: () => buka(context, HalamanForm(id: x.id)), icon: const Icon(Icons.edit_outlined), label: Text(tr('Ubah', 'Edit')))),
                  const SizedBox(width: 10),
                  Expanded(child: OutlinedButton.icon(key: Key('hapus-${x.id}'), style: OutlinedButton.styleFrom(foregroundColor: merah, side: const BorderSide(color: merah, width: 1.5)), onPressed: () => _hapus(context, g, x), icon: const Icon(Icons.delete_outline), label: Text(tr('Hapus', 'Delete')))),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

class HalamanForm extends StatefulWidget {
  const HalamanForm({super.key, this.id});
  final int? id;
  @override
  State<HalamanForm> createState() => _HalamanFormState();
}

class _HalamanFormState extends State<HalamanForm> {
  final _c = <String, TextEditingController>{};
  final _letak = <String, GlobalKey>{};
  String _foto = '';
  var _g = <String, String>{};

  @override
  void initState() {
    super.initState();
    final x = widget.id == null ? null : Lingkup.baca(context).cari(widget.id!);
    final v = {'nama': x?.nama, 'lokasi': x?.lokasi, 'harga': x?.harga, 'stok': x?.stok, 'kamar': x?.kamar, 'fasilitas': x?.fasilitas, 'bahasa': x?.bahasa, 'kontak': x?.kontak, 'pengalaman': x?.pengalaman, 'deskripsi': x?.deskripsi};
    v.forEach((k, n) => _c[k] = TextEditingController(text: '${n ?? ''}'));
    _foto = x?.foto ?? '';
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), j = g.peran?.kelola, x = widget.id == null ? null : g.cari(widget.id!);
    if (j == null || (widget.id != null && x?.pemilik != g.aku?.id)) return const TidakAda();
    Widget isi(String k, String l, {bool angka = false, String? b, int baris = 1, TextInputType? papan}) => KeyedSubtree(key: _letak.putIfAbsent(k, GlobalKey.new), child: Isian(k, l, _c[k]!, galat: _g[k], angka: angka, bantuan: b, baris: baris, papan: papan));
    return Scaffold(
      appBar: AppBar(title: Text(x == null ? _tambah(j) : tr('Ubah data', 'Edit data'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          isi('nama', tr('Nama', 'Name')),
          if (j == Jenis.guide) ...[isi('bahasa', tr('Bahasa yang dikuasai', 'Languages spoken')), isi('kontak', tr('Nomor kontak', 'Contact number'), papan: TextInputType.phone), isi('pengalaman', tr('Pengalaman', 'Experience'), b: tr('Contoh: 3 Tahun', 'Example: 3 years'))] else isi('lokasi', tr('Lokasi', 'Location')),
          isi('harga', switch (j) { Jenis.wisata => tr('Harga tiket (Rp)', 'Ticket price (Rp)'), Jenis.penginapan => tr('Harga per malam (Rp)', 'Price per night (Rp)'), Jenis.guide => tr('Harga per orang (Rp)', 'Price per person (Rp)') }, angka: true),
          if (j == Jenis.wisata) isi('stok', tr('Stok tiket', 'Ticket stock'), angka: true),
          if (j == Jenis.penginapan) ...[isi('kamar', tr('Jumlah kamar', 'Number of rooms'), angka: true), isi('fasilitas', tr('Fasilitas', 'Facilities'), b: tr('Pisahkan dengan koma. Contoh: WiFi, AC, parkir', 'Separate with commas. Example: WiFi, AC, parkir'))],
          isi('deskripsi', tr('Deskripsi', 'Description'), baris: 3),
          if (j != Jenis.guide) ...[LabelIsian(tr('Foto', 'Photo')), PilihFoto(foto: _foto, onUbah: (f) => setState(() => _foto = f)), const SizedBox(height: 18)],
          FilledButton(
            key: const Key('simpan'),
            onPressed: () {
              final r = g.simpanItem(x, {for (final e in _c.entries) e.key: e.value.text, 'foto': _foto});
              if (r.isNotEmpty) {
                setState(() => _g = r);
                final letak = _c.keys.where(r.containsKey).map((k) => _letak[k]?.currentContext).nonNulls.firstOrNull;
                if (letak != null) Scrollable.ensureVisible(letak, duration: const Duration(milliseconds: 250), alignment: .1);
                return;
              }
              kilat(context, tr('Data disimpan.', 'Saved.'));
              Navigator.pop(context);
            },
            child: Text(tr('Simpan', 'Save')),
          ),
        ]),
      ),
    );
  }
}

class HalamanMasukan extends StatelessWidget {
  const HalamanMasukan({super.key});
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), d = g.pesananMasuk;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Pesanan masuk', 'Incoming bookings'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr('Hanya untuk dilihat. Pembayaran dikonfirmasi admin.', 'View only. Payments are confirmed by an admin.'), style: redup),
        const SizedBox(height: 12),
        if (d.isEmpty) Kosong(Icons.receipt_long_outlined, tr('Belum ada pesanan', 'No bookings yet'), tr('Pesanan untuk data Anda akan muncul di sini.', 'Bookings for your listings will appear here.')),
        for (final p in d)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Kartu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                KepalaPesanan(p, judul: g.pemesan(p)?.nama),
                Baris(ikonJenis(p.jenis), p.nama),
                Baris(Icons.calendar_today_outlined, p.rincian),
                if (p.catatan.isNotEmpty) Baris(Icons.notes, p.catatan),
                const SizedBox(height: 6),
                Text(rupiah(p.total), style: uang),
              ]),
            ),
          ),
      ]),
    );
  }
}
