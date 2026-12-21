import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../inti/bahasa.dart';
import '../inti/gudang.dart';
import '../inti/model.dart';
import '../inti/tema.dart';
import 'akun.dart';
import 'pesanan.dart';
import 'umum.dart';

class HalamanBeranda extends StatelessWidget {
  const HalamanBeranda({super.key});
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), w = g.semua(Jenis.wisata), p = g.semua(Jenis.penginapan);
    final sapa = g.aku == null ? tr('Halo!', 'Hello!') : '${tr('Halo', 'Hello')}, ${g.aku!.nama.split(' ').first}';
    Widget layanan(IconData i, String t, Jenis j) => Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => g.bukaTab(1, jenis: j),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(children: [CircleAvatar(radius: 26, backgroundColor: hijauLembut, foregroundColor: hijau, child: Icon(i)), const SizedBox(height: 6), Text(t, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))]),
            ),
          ),
        );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(padding: const EdgeInsets.only(bottom: 20), children: [
        Stack(alignment: Alignment.bottomLeft, children: [
          const Gambar('assets/foto/papandayan.jpg', tinggi: 220, lebar: double.infinity),
          const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x33001E0F), Color(0xE6003219)])))),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(sapa, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
              Text(tr('Mau ke mana di Garut?', 'Where to in Garut?'), style: const TextStyle(color: Colors.white)),
            ]),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Material(
            color: Colors.white,
            shape: const StadiumBorder(side: BorderSide(color: Color(0xFFC4D4C8))),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('buka-cari'),
              onTap: () => buka(context, const HalamanCari()),
              child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [const Icon(Icons.search, color: teksRedup), const SizedBox(width: 10), Expanded(child: Text(tr('Cari wisata, penginapan, pemandu', 'Search attractions, lodging, guides'), style: redup))])),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            layanan(Icons.landscape_outlined, tr('Wisata', 'Attractions'), Jenis.wisata),
            layanan(Icons.hotel_outlined, tr('Penginapan', 'Lodging'), Jenis.penginapan),
            layanan(Icons.explore_outlined, 'Tour Guide', Jenis.guide),
          ]),
        ),
        JudulBagian(tr('Wisata populer', 'Popular attractions'), aksi: tr('Lihat semua', 'See all'), onAksi: () => g.bukaTab(1, jenis: Jenis.wisata)),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 10),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final x in w)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SizedBox(
                    width: 210,
                    child: Kartu(
                      isi: EdgeInsets.zero,
                      onTap: () => buka(context, HalamanDetail(x.id)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Gambar(x.foto, tinggi: 118, lebar: 210),
                        Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(x.nama, style: tebal), Baris(Icons.place_outlined, x.lokasi), const SizedBox(height: 6), HargaSatuan(x)])),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        JudulBagian(tr('Rekomendasi penginapan', 'Recommended lodging'), aksi: tr('Sesuaikan', 'Customize'), onAksi: () => buka(context, const HalamanRekomendasi())),
        for (final x in p.take(2)) Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), child: KartuItem(x, onTap: () => buka(context, HalamanDetail(x.id)))),
      ]),
    );
  }
}

class HalamanJelajah extends StatefulWidget {
  const HalamanJelajah({super.key});
  @override
  State<HalamanJelajah> createState() => _HalamanJelajahState();
}

class _HalamanJelajahState extends State<HalamanJelajah> {
  final _q = TextEditingController();
  String _harga = 'semua';
  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  bool _masukHarga(int h) => switch (_harga) { 'murah' => h <= 25000, 'sedang' => h > 25000 && h <= 50000, 'mahal' => h > 50000, _ => true };

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), j = g.jelajah;
    final d = g.semua(j).where((x) => x.cocok(_q.text) && (j != Jenis.wisata || _masukHarga(x.harga))).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('Jelajah', 'Explore'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<Jenis>(
              style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(48, 48)), padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6))),
              showSelectedIcon: false,
              segments: [ButtonSegment(value: Jenis.wisata, label: Text(tr('Wisata', 'Attractions'))), ButtonSegment(value: Jenis.penginapan, label: Text(tr('Penginapan', 'Lodging'))), const ButtonSegment(value: Jenis.guide, label: Text('Tour Guide'))],
              selected: {j},
              onSelectionChanged: (s) => g.bukaTab(1, jenis: s.first),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 0), child: KotakCari(_q, onChanged: () => setState(() {}))),
        if (j == Jenis.wisata) Kapsul(pilihan: [('semua', tr('Semua harga', 'All prices')), ('murah', tr('s.d. Rp25.000', 'Up to Rp25.000')), ('sedang', 'Rp25.001-50.000'), ('mahal', tr('di atas Rp50.000', 'Above Rp50.000'))], nilai: _harga, onPilih: (k) => setState(() => _harga = k)),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 20), children: [
            if (j == Jenis.penginapan) Padding(padding: const EdgeInsets.only(bottom: 12), child: OutlinedButton.icon(onPressed: () => buka(context, const HalamanRekomendasi()), icon: const Icon(Icons.tune), label: Text(tr('Cari menurut anggaran', 'Find by budget')))),
            if (d.isEmpty) Kosong(Icons.search_off, tr('Tidak ditemukan', 'Nothing found'), tr('Coba kata lain atau ubah filter.', 'Try another word or change the filter.')),
            for (final x in d) Padding(padding: const EdgeInsets.only(bottom: 12), child: KartuItem(x, onTap: () => buka(context, HalamanDetail(x.id)))),
          ]),
        ),
      ]),
    );
  }
}

class KotakCari extends StatelessWidget {
  const KotakCari(this.c, {super.key, required this.onChanged, this.fokus = false});
  final TextEditingController c;
  final VoidCallback onChanged;
  final bool fokus;
  @override
  Widget build(BuildContext context) => TextField(
        key: const Key('isi-cari'),
        controller: c,
        autofocus: fokus,
        textInputAction: TextInputAction.search,
        onChanged: (_) => onChanged(),
        decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: tr('Nama, lokasi, fasilitas, bahasa', 'Name, location, facility, language'), hintMaxLines: 1),
      );
}

class HalamanCari extends StatefulWidget {
  const HalamanCari({super.key});
  @override
  State<HalamanCari> createState() => _HalamanCariState();
}

class _HalamanCariState extends State<HalamanCari> {
  final _q = TextEditingController();
  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), q = _q.text.trim();
    final d = q.isEmpty ? <Item>[] : g.item.where((x) => x.cocok(q)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('Cari', 'Search'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        KotakCari(_q, onChanged: () => setState(() {}), fokus: true),
        const SizedBox(height: 12),
        if (q.isEmpty) Kosong(Icons.search, tr('Ketik untuk mencari', 'Type to search'), tr('Contoh: Santolo, WiFi, Inggris', 'Example: Santolo, WiFi, Inggris')) else if (d.isEmpty) Kosong(Icons.search_off, tr('Tidak ditemukan', 'Nothing found'), tr('Coba kata lain.', 'Try another word.')),
        for (final x in d) Padding(padding: const EdgeInsets.only(bottom: 12), child: KartuItem(x, onTap: () => buka(context, HalamanDetail(x.id)))),
      ]),
    );
  }
}

class HalamanRekomendasi extends StatefulWidget {
  const HalamanRekomendasi({super.key});
  @override
  State<HalamanRekomendasi> createState() => _HalamanRekomendasiState();
}

class _HalamanRekomendasiState extends State<HalamanRekomendasi> {
  final _a = TextEditingController();
  String? _f;
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), n = _a.text.isEmpty ? 1 << 40 : int.tryParse(_a.text) ?? 0;
    final d = g.rekomendasi(n, _f);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Rekomendasi penginapan', 'Lodging recommendations'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Isian('anggaran', tr('Anggaran per malam (Rp)', 'Budget per night (Rp)'), _a, angka: true, bantuan: tr('Kosongkan untuk melihat semua', 'Leave empty to see all'), onChanged: (_) => setState(() {})),
        LabelIsian(tr('Fasilitas (pilih satu)', 'Facility (choose one)')),
        Kapsul(lipat: true, pilihan: [for (final k in fasilitasPilihan) (k, namaFasilitas(k))], nilai: _f, onPilih: (k) => setState(() => _f = _f == k ? null : k)),
        const SizedBox(height: 14),
        Text(tr('${d.length} penginapan cocok, dari yang termurah', '${d.length} matching, cheapest first'), key: const Key('jumlah-cocok'), style: tebal),
        const SizedBox(height: 10),
        if (d.isEmpty) Kosong(Icons.hotel_outlined, tr('Belum ada yang cocok', 'No match yet'), tr('Naikkan anggaran atau ganti fasilitas.', 'Raise the budget or change the facility.')),
        for (final x in d) Padding(padding: const EdgeInsets.only(bottom: 12), child: KartuItem(x, onTap: () => buka(context, HalamanDetail(x.id)))),
      ]),
    );
  }
}

class HalamanDetail extends StatefulWidget {
  const HalamanDetail(this.id, {super.key});
  final int id;
  @override
  State<HalamanDetail> createState() => _HalamanDetailState();
}

class _HalamanDetailState extends State<HalamanDetail> {
  final _jml = TextEditingController(text: '1'), _cat = TextEditingController();
  String _tgl = '', _keluar = '';
  var _e = <String, String>{};

  @override
  void initState() {
    super.initState();
    final g = Lingkup.baca(context);
    _tgl = g.hari(1);
    _keluar = g.hari(2);
  }

  @override
  void dispose() {
    _jml.dispose();
    _cat.dispose();
    super.dispose();
  }

  int? get _n => int.tryParse(_jml.text);

  Future<void> _pilihTanggal(Gudang g, bool keluar) async {
    final min = keluar ? tambahHari(_tgl, 1) : g.hari(), kini = keluar ? _keluar : _tgl;
    DateTime l(String s) => DateTime.parse(s);
    final d = await showDatePicker(context: context, initialDate: l(kini.compareTo(min) < 0 ? min : kini), firstDate: l(min), lastDate: l(g.hari(366)));
    if (d == null || !mounted) return;
    setState(() {
      if (keluar) {
        _keluar = isoTanggal(d);
      } else {
        _tgl = isoTanggal(d);
        if (_keluar.compareTo(_tgl) <= 0) _keluar = tambahHari(_tgl, 1);
      }
      _e = {};
    });
  }

  void _ubahJumlah(int d) {
    final n = ((_n ?? 0) + d).clamp(1, 999999999);
    setState(() {
      _jml.text = '$n';
      _e.remove('jumlah');
    });
  }

  void _pesan(Gudang g, Item x) {
    final e = <String, String>{};
    final p = g.pesan(x, jumlah: _n, tgl: _tgl, keluar: _keluar, catatan: _cat.text, galat: e);
    if (p == null) return setState(() => _e = e);
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst);
    g.bukaTab(2);
    nav.push(MaterialPageRoute(builder: (_) => HalamanBayar(p.id)));
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), x = g.cari(widget.id);
    if (x == null) return const TidakAda();
    final j = x.jenis, guide = j == Jenis.guide, inap = j == Jenis.penginapan;
    final judul = switch (j) { Jenis.wisata => tr('Pesan tiket', 'Book ticket'), Jenis.penginapan => tr('Pesan kamar', 'Book room'), Jenis.guide => tr('Pesan pemandu', 'Book guide') };
    final m = selisihHari(_tgl, _keluar), n = _n ?? 0;
    final rumus = switch (j) {
      Jenis.wisata => '$n ${tr('tiket', 'ticket(s)')} × ${rupiah(x.harga)}',
      Jenis.guide => '$n ${tr('orang', 'person(s)')} × ${rupiah(x.harga)}',
      Jenis.penginapan => '$m ${tr('malam', 'night(s)')} × $n ${tr('kamar', 'room(s)')} × ${rupiah(x.harga)}',
    };
    Widget tgl(String k, String label, String isi, bool keluar) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LabelIsian(label),
            InkWell(
              key: Key('isi-$k'),
              borderRadius: BorderRadius.circular(10),
              onTap: () => _pilihTanggal(g, keluar),
              child: InputDecorator(decoration: InputDecoration(errorText: _e[k], suffixIcon: const Icon(Icons.calendar_month_outlined)), child: Text(tanggal(isi), style: const TextStyle(fontSize: 16))),
            ),
          ]),
        );
    final Widget form;
    if (g.aku == null) {
      form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Kotak(tr('Masuk dulu untuk memesan. Anda akan kembali ke halaman ini.', 'Sign in to book. You will return to this page.')),
        const SizedBox(height: 12),
        FilledButton(key: const Key('masuk-dulu'), onPressed: () => buka(context, const HalamanMasuk(kembali: true)), child: Text(tr('Masuk untuk memesan', 'Sign in to book'))),
      ]);
    } else if (g.peran != Peran.wisatawan) {
      form = Kotak(tr('Pemesanan hanya untuk akun wisatawan.', 'Only traveler accounts can book.'));
    } else if (j == Jenis.wisata && x.stok < 1) {
      form = Kotak(tr('Tiket sedang habis.', 'Tickets are sold out.'), nada: Nada.awas);
    } else {
      form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        tgl('tgl', inap ? 'Check-in' : guide ? tr('Tanggal tur', 'Tour date') : tr('Tanggal kunjungan', 'Visit date'), _tgl, false),
        if (inap) tgl('keluar', 'Check-out', _keluar, true),
        LabelIsian(inap ? tr('Jumlah kamar', 'Number of rooms') : guide ? tr('Jumlah orang', 'Number of people') : tr('Jumlah tiket', 'Number of tickets')),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconButton.filledTonal(key: const Key('kurang'), tooltip: tr('Kurangi', 'Decrease'), constraints: const BoxConstraints(minWidth: 52, minHeight: 52), onPressed: () => _ubahJumlah(-1), icon: const Icon(Icons.remove)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const Key('isi-jumlah'),
              controller: _jml,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              onChanged: (_) => setState(() => _e.remove('jumlah')),
              decoration: InputDecoration(errorText: _e['jumlah']),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(key: const Key('tambah'), tooltip: tr('Tambah', 'Increase'), constraints: const BoxConstraints(minWidth: 52, minHeight: 52), onPressed: () => _ubahJumlah(1), icon: const Icon(Icons.add)),
        ]),
        if (inap) Padding(padding: const EdgeInsets.only(top: 6), child: Text(tr('Tersisa ${g.kamarSisa(x, _tgl, _keluar)} kamar pada tanggal ini.', '${g.kamarSisa(x, _tgl, _keluar)} rooms left on these dates.'), style: redup)),
        const SizedBox(height: 16),
        if (guide) Isian('catatan', tr('Catatan (opsional)', 'Notes (optional)'), _cat, baris: 3),
        TotalHarga(label: tr('Total', 'Total'), nilai: g.hitung(x, _n, _tgl, _keluar), rumus: rumus),
        const SizedBox(height: 14),
        FilledButton(key: const Key('pesan'), onPressed: () => _pesan(g, x), child: Text(judul)),
        const SizedBox(height: 8),
        Text(tr('Bayar dalam 24 jam setelah memesan.', 'Pay within 24 hours of booking.'), textAlign: TextAlign.center, style: redup),
      ]);
    }
    return Scaffold(
      appBar: AppBar(title: Text(x.nama)),
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!guide) Gambar(x.foto, tinggi: 230, lebar: double.infinity),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                if (guide) Padding(padding: const EdgeInsets.only(right: 14), child: Avatar(x.nama, jari: 38)),
                Expanded(child: Text(x.nama, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
              ]),
              const SizedBox(height: 8),
              HargaSatuan(x, besar: true),
              if (x.deskripsi.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(x.deskripsi)),
              if (x.lokasi.isNotEmpty) Baris(Icons.place_outlined, x.lokasi),
              if (j == Jenis.wisata) Baris(Icons.confirmation_number_outlined, '${tr('Stok', 'Stock')}: ${x.stok} ${tr('tiket', 'tickets')}'),
              if (x.fasilitas.isNotEmpty) Baris(Icons.check_circle_outline, x.fasilitas),
              if (inap) Baris(Icons.hotel_outlined, '${x.kamar} ${tr('kamar', 'rooms')}'),
              if (guide) Baris(Icons.translate, x.bahasa),
              if (guide) Baris(Icons.star_outline, '${tr('Pengalaman', 'Experience')}: ${x.pengalaman}'),
              if (guide) Baris(Icons.phone_outlined, x.kontak),
              const SizedBox(height: 22),
              Text(judul, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              form,
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 12),
            ]),
          ),
        ]),
      ),
    );
  }
}
