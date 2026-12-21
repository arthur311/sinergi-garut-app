import 'package:flutter/material.dart';

import '../inti/bahasa.dart';
import '../inti/gudang.dart';
import '../inti/model.dart';
import '../inti/tema.dart';
import 'pesanan.dart';
import 'umum.dart';

List<Pesanan> _antre(Gudang g) => g.pesanan.where((p) => p.status == StatusPesanan.tunggu).toList().reversed.toList();

class HalamanRingkasan extends StatelessWidget {
  const HalamanRingkasan({super.key});
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), q = _antre(g);
    Widget kotak(String k, String t, int n) => Expanded(child: Kartu(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text('$n', key: Key('n-$k'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: hijau)), Text(t, style: redup)])));
    Widget dua(Widget a, Widget b) => Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [a, const SizedBox(width: 12), b])));
    Widget status(StatusPesanan s) => kotak(s.name, s.nama, g.jumlahStatus(s));
    return Scaffold(
      appBar: AppBar(title: Text(tr('Ringkasan', 'Overview'))),
      body: ListView(padding: const EdgeInsets.only(top: 16, bottom: 20), children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Kartu(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(tr('Total pendapatan', 'Total revenue'), style: redup),
              Text(rupiah(g.pendapatan()), key: const Key('pendapatan'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: hijau)),
              for (final j in Jenis.values) KunciIsi(j.nama, rupiah(g.pendapatan(j))),
            ]),
          ),
        ),
        dua(kotak('semua', tr('Semua transaksi', 'All transactions'), g.pesanan.length), status(StatusPesanan.tunggu)),
        dua(status(StatusPesanan.belum), status(StatusPesanan.lunas)),
        dua(status(StatusPesanan.batal), kotak('akun', tr('Akun menunggu', 'Pending accounts'), g.akun.where((a) => a.status == StatusAkun.menunggu).length)),
        JudulBagian(tr('Perlu diperiksa', 'Needs review'), aksi: tr('Lihat semua', 'See all'), onAksi: () => g.bukaTab(1)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: q.isEmpty ? _beres() : KartuAntre(q.first)),
      ]),
    );
  }
}

Widget _beres() => Kosong(Icons.task_alt, tr('Semua sudah diperiksa', 'All reviewed'), tr('Tidak ada pembayaran yang menunggu.', 'No payments waiting.'));

class HalamanKonfirmasi extends StatelessWidget {
  const HalamanKonfirmasi({super.key});
  @override
  Widget build(BuildContext context) {
    final q = _antre(Lingkup.of(context));
    return Scaffold(
      appBar: AppBar(title: Text(tr('Konfirmasi pembayaran', 'Confirm payments'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [if (q.isEmpty) _beres(), for (final p in q) Padding(padding: const EdgeInsets.only(bottom: 12), child: KartuAntre(p))]),
    );
  }
}

class KartuAntre extends StatelessWidget {
  const KartuAntre(this.p, {super.key});
  final Pesanan p;

  Future<void> _tolak(BuildContext c, Gudang g) async {
    final alasan = await showDialog<String>(context: c, builder: (_) => const _DialogTolak());
    if (alasan != null && g.tolak(p, alasan) && c.mounted) kilat(c, tr('Bukti ditolak. Wisatawan bisa mengunggah ulang.', 'Proof rejected. The traveler can upload again.'));
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context);
    return Kartu(
      key: Key('antre-${p.id}'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        KepalaPesanan(p),
        Baris(Icons.person_outline, g.pemesan(p)?.nama ?? '-'),
        Baris(Icons.calendar_today_outlined, p.rincian),
        Baris(Icons.receipt_long_outlined, '${p.kode}, ${namaMetode(p.metode)}'),
        const SizedBox(height: 6),
        Text(rupiah(p.total), style: uang),
        const SizedBox(height: 10),
        InkWell(
          onTap: () => buka(context, HalamanFoto(p.bukti)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [ClipRRect(borderRadius: BorderRadius.circular(12), child: Gambar(p.bukti, tinggi: 150, posisi: Alignment.topCenter)), Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(tr('Ketuk untuk memperbesar', 'Tap to enlarge'), style: redup))]),
        ),
        Row(children: [
          Expanded(
              child: FilledButton(
                  key: Key('lunas-${p.id}'),
                  onPressed: () {
                    if (g.konfirmasi(p)) kilat(context, tr('Pembayaran dikonfirmasi.', 'Payment confirmed.'));
                  },
                  child: Text(tr('Konfirmasi', 'Confirm')))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(key: Key('tolak-${p.id}'), style: OutlinedButton.styleFrom(foregroundColor: merah, side: const BorderSide(color: merah, width: 1.5)), onPressed: () => _tolak(context, g), child: Text(tr('Tolak', 'Reject')))),
        ]),
      ]),
    );
  }
}

class _DialogTolak extends StatefulWidget {
  const _DialogTolak();
  @override
  State<_DialogTolak> createState() => _DialogTolakState();
}

class _DialogTolakState extends State<_DialogTolak> {
  final _c = TextEditingController();
  String? _g;
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(tr('Tolak bukti pembayaran', 'Reject payment proof')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(tr('Wisatawan akan melihat alasan ini dan bisa mengunggah bukti baru.', 'The traveler will see this reason and can upload a new proof.')),
          const SizedBox(height: 14),
          Isian('alasan', tr('Alasan penolakan', 'Reason'), _c, galat: _g, baris: 3),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Kembali', 'Go back'))),
          FilledButton(
            key: const Key('kirim-tolak'),
            style: FilledButton.styleFrom(backgroundColor: merah),
            onPressed: () => _c.text.trim().isEmpty ? setState(() => _g = tr('Isi alasan penolakan.', 'Enter a reason.')) : Navigator.pop(context, _c.text),
            child: Text(tr('Kirim penolakan', 'Send rejection')),
          ),
        ],
      );
}

class HalamanPengelola extends StatelessWidget {
  const HalamanPengelola({super.key});
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context);
    final a = g.akun.where((a) => a.peran.kelola != null).toList()..sort((x, y) => (y.status == StatusAkun.menunggu ? 1 : 0) - (x.status == StatusAkun.menunggu ? 1 : 0));
    final y = g.item.where((x) => x.pemilik == null).toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('Pengelola', 'Managers')),
          bottom: TabBar(labelColor: Colors.white, unselectedLabelColor: const Color(0xFFD9EFDF), indicatorColor: Colors.white, tabs: [Tab(text: tr('Akun', 'Accounts')), Tab(text: '${tr('Tanpa pemilik', 'Unassigned')} (${y.length})')]),
        ),
        body: TabBarView(children: [
          ListView(padding: const EdgeInsets.all(16), children: [for (final x in a) Padding(padding: const EdgeInsets.only(bottom: 12), child: _KartuAkun(x))]),
          ListView(padding: const EdgeInsets.all(16), children: [
            if (y.isEmpty) Kosong(Icons.task_alt, tr('Semua data punya pemilik', 'All data has an owner'), tr('Tidak ada yang perlu ditetapkan.', 'Nothing to assign.')),
            for (final x in y) Padding(key: ValueKey(x.id), padding: const EdgeInsets.only(bottom: 12), child: _KartuTetap(x)),
          ]),
        ]),
      ),
    );
  }
}

class _KartuAkun extends StatelessWidget {
  const _KartuAkun(this.a);
  final Akun a;
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context);
    final (t, b, w) = switch (a.status) {
      StatusAkun.aktif => (tr('Aktif', 'Active'), const Color(0xFFD9EFDF), const Color(0xFF00471F)),
      StatusAkun.menunggu => (tr('Menunggu', 'Pending'), const Color(0xFFFFF3CD), const Color(0xFF7A5200)),
      StatusAkun.ditolak => (tr('Ditolak', 'Rejected'), const Color(0xFFFDECEA), const Color(0xFF8F1D17)),
    };
    return Kartu(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, spacing: 10, children: [Text(a.nama, style: tebal), Lencana(t, latar: b, warna: w)]),
        Baris(Icons.mail_outline, a.email),
        Baris(Icons.badge_outlined, a.peran.nama),
        if (a.status == StatusAkun.menunggu)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(children: [
              Expanded(child: FilledButton(key: Key('setuju-${a.email}'), onPressed: () => g.putuskanAkun(a, true), child: Text(tr('Setujui', 'Approve')))),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton(key: Key('tolakakun-${a.email}'), style: OutlinedButton.styleFrom(foregroundColor: merah, side: const BorderSide(color: merah, width: 1.5)), onPressed: () => g.putuskanAkun(a, false), child: Text(tr('Tolak', 'Reject')))),
            ]),
          ),
      ]),
    );
  }
}

class _KartuTetap extends StatefulWidget {
  const _KartuTetap(this.x);
  final Item x;
  @override
  State<_KartuTetap> createState() => _KartuTetapState();
}

class _KartuTetapState extends State<_KartuTetap> {
  int? _p;
  String? _g;
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), x = widget.x, c = g.akun.where((a) => a.peran.kelola == x.jenis && a.status == StatusAkun.aktif).toList();
    return Kartu(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(x.nama, style: tebal),
        Baris(ikonJenis(x.jenis), '${x.jenis.nama}, ${rupiah(x.harga)}'),
        const SizedBox(height: 12),
        LabelIsian(tr('Tetapkan pemilik', 'Assign owner')),
        DropdownButtonFormField<int>(key: Key('pemilik-${x.id}'), isExpanded: true, hint: Text(tr('Pilih pengelola', 'Choose a manager')), decoration: InputDecoration(errorText: _g), items: [for (final a in c) DropdownMenuItem(value: a.id, child: Text(a.nama))], onChanged: (v) => _p = v),
        const SizedBox(height: 12),
        FilledButton(
          key: Key('tetapkan-${x.id}'),
          onPressed: () {
            if (_p == null) return setState(() => _g = tr('Pilih pengelola dulu.', 'Choose a manager first.'));
            kilat(context, tr('Pemilik disimpan.', 'Owner saved.'));
            g.tetapkan(x, c.firstWhere((a) => a.id == _p));
          },
          child: Text(tr('Simpan pemilik', 'Save owner')),
        ),
      ]),
    );
  }
}
