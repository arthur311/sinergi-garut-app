import 'package:flutter/material.dart';

import '../inti/bahasa.dart';
import '../inti/gudang.dart';
import '../inti/model.dart';
import '../inti/tema.dart';
import 'umum.dart';

class HalamanAkun extends StatelessWidget {
  const HalamanAkun({super.key});
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), a = g.aku;
    Widget menu(IconData i, String t, VoidCallback f, {Color? w, Key? k}) => ListTile(key: k, minTileHeight: 56, leading: Icon(i, color: w ?? hijau), title: Text(t, style: TextStyle(color: w, fontWeight: FontWeight.w500)), trailing: w == null ? const Icon(Icons.chevron_right) : null, onTap: f);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Akun', 'Account'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          a == null ? const CircleAvatar(radius: 28, backgroundColor: hijau, foregroundColor: Colors.white, child: Icon(Icons.person_outline)) : Avatar(a.nama),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a?.nama ?? tr('Tamu', 'Guest'), style: tebal.copyWith(fontSize: 17)),
            if (a != null) Text(a.email, style: redup),
            if (a != null) Padding(padding: const EdgeInsets.only(top: 6), child: Lencana(a.peran.nama, latar: const Color(0xFFD9EFDF), warna: const Color(0xFF00471F))),
          ])),
        ]),
        const SizedBox(height: 16),
        Kartu(child: Row(children: [Expanded(child: Text(tr('Bahasa', 'Language'), style: const TextStyle(fontWeight: FontWeight.w500))), const PilihBahasa()])),
        const SizedBox(height: 12),
        Kartu(
          isi: EdgeInsets.zero,
          child: Column(children: [
            if (a == null) ...[
              menu(Icons.login, tr('Masuk', 'Sign in'), () => buka(context, const HalamanMasuk()), k: const Key('menu-masuk')),
              menu(Icons.person_add_alt, tr('Daftar akun', 'Create account'), () => buka(context, const HalamanDaftar()), k: const Key('menu-daftar')),
            ] else ...[
              menu(Icons.lock_outline, tr('Ubah kata sandi', 'Change password'), () => buka(context, const HalamanSandi())),
              menu(Icons.logout, tr('Keluar', 'Sign out'), g.keluar, w: merah, k: const Key('keluar')),
            ],
          ]),
        ),
        JudulBagian(tr('Uji coba', 'Trial')),
        Kotak(tr('Semua data hanya tersimpan di HP ini. Ganti akun untuk mencoba peran lain.', 'All data is stored only on this phone. Switch accounts to try other roles.')),
        const SizedBox(height: 12),
        Kartu(
          isi: EdgeInsets.zero,
          child: menu(Icons.restart_alt, tr('Kembalikan data contoh', 'Restore sample data'), () async {
            if (await tanya(context, tr('Kembalikan data contoh?', 'Restore sample data?'), tr('Semua pesanan, akun, dan perubahan di HP ini akan dihapus.', 'All bookings, accounts and changes on this phone will be deleted.'), tr('Hapus dan kembalikan', 'Delete and restore'))) g.isiContoh();
          }, w: merah),
        ),
      ]),
    );
  }
}

class HalamanMasuk extends StatefulWidget {
  const HalamanMasuk({super.key, this.kembali = false, this.pesan});

  /// true: setelah masuk sebagai wisatawan, kembali ke halaman sebelumnya.
  final bool kembali;
  final String? pesan;
  @override
  State<HalamanMasuk> createState() => _HalamanMasukState();
}

class _HalamanMasukState extends State<HalamanMasuk> {
  final _e = TextEditingController(), _s = TextEditingController(), _gulir = ScrollController();
  String? _galat;
  @override
  void dispose() {
    _e.dispose();
    _s.dispose();
    _gulir.dispose();
    super.dispose();
  }

  void _keAtas() => _gulir.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  void _masuk(Gudang g) {
    final nav = Navigator.of(context), r = g.masuk(_e.text, _s.text);
    if (r != null) {
      setState(() => _galat = r);
      return _keAtas();
    }
    widget.kembali && g.peran == Peran.wisatawan ? nav.pop() : nav.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context);
    const demo = ['wisatawan@demo.com', 'pemilik@demo.com', 'penginapan@demo.com', 'guide@demo.com', 'admin@demo.com', 'asep@demo.com'];
    return Scaffold(
      appBar: AppBar(title: Text(tr('Masuk', 'Sign in'))),
      body: ListView(controller: _gulir, padding: const EdgeInsets.all(16), children: [
        if (widget.pesan != null) Padding(padding: const EdgeInsets.only(bottom: 14), child: Kotak(widget.pesan!)),
        if (_galat != null) Padding(padding: const EdgeInsets.only(bottom: 14), child: Kotak(_galat!, nada: Nada.galat)),
        Isian('email', 'Email', _e, papan: TextInputType.emailAddress),
        Isian('sandi', tr('Kata sandi', 'Password'), _s, sandi: true),
        FilledButton(key: const Key('masuk'), onPressed: () => _masuk(g), child: Text(tr('Masuk', 'Sign in'))),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: () => buka(context, const HalamanDaftar()), child: Text(tr('Daftar akun baru', 'Create new account'))),
        const SizedBox(height: 20),
        Text(tr('Akun contoh', 'Sample accounts'), style: tebal),
        const SizedBox(height: 4),
        Text(tr('Ketuk untuk mengisi. Kata sandi semuanya: demo1234', 'Tap to fill in. Password for all: demo1234'), style: redup),
        const SizedBox(height: 10),
        Kartu(
          isi: EdgeInsets.zero,
          child: Column(children: [
            for (final a in g.akun.where((a) => demo.contains(a.email)))
              ListTile(
                key: Key('demo-${a.email}'),
                minTileHeight: 56,
                leading: Avatar(a.nama, jari: 20),
                title: Text('${a.peran.nama}${a.status == StatusAkun.menunggu ? ' (${tr('belum disetujui', 'not approved')})' : ''}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                subtitle: Text(a.email),
                onTap: () {
                  setState(() {
                    _e.text = a.email;
                    _s.text = 'demo1234';
                    _galat = null;
                  });
                  _keAtas();
                },
              ),
          ]),
        ),
      ]),
    );
  }
}

class HalamanDaftar extends StatefulWidget {
  const HalamanDaftar({super.key});
  @override
  State<HalamanDaftar> createState() => _HalamanDaftarState();
}

class _HalamanDaftarState extends State<HalamanDaftar> {
  final _n = TextEditingController(), _e = TextEditingController(), _h = TextEditingController(), _s = TextEditingController();
  Peran _p = Peran.wisatawan;
  var _g = <String, String>{};
  @override
  void dispose() {
    for (final c in [_n, _e, _h, _s]) {
      c.dispose();
    }
    super.dispose();
  }

  void _daftar(Gudang g) {
    final nav = Navigator.of(context), r = g.daftar(nama: _n.text, email: _e.text, hp: _h.text, sandi: _s.text, peran: _p);
    if (r.isNotEmpty) return setState(() => _g = r);
    nav.popUntil((r) => r.isFirst);
    if (_p != Peran.wisatawan) nav.push(MaterialPageRoute(builder: (_) => HalamanMasuk(pesan: tr('Pendaftaran terkirim. Akun pengelola bisa dipakai setelah disetujui admin.', 'Registration sent. Manager accounts can be used once an admin approves them.'))));
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Daftar akun', 'Create account'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Isian('nama', tr('Nama lengkap', 'Full name'), _n, galat: _g['nama']),
          Isian('email', 'Email', _e, galat: _g['email'], papan: TextInputType.emailAddress),
          Isian('hp', tr('Nomor HP', 'Phone number'), _h, galat: _g['hp'], papan: TextInputType.phone),
          Isian('sandi', tr('Kata sandi', 'Password'), _s, galat: _g['sandi'], bantuan: tr('Minimal 8 karakter', 'At least 8 characters'), sandi: true),
          LabelIsian(tr('Daftar sebagai', 'Register as')),
          DropdownButtonFormField<Peran>(
            key: const Key('isi-peran'),
            initialValue: _p,
            isExpanded: true,
            decoration: InputDecoration(helperText: tr('Akun pengelola perlu disetujui admin.', 'Manager accounts need admin approval.')),
            items: [for (final p in Peran.values.where((p) => p != Peran.admin)) DropdownMenuItem(value: p, child: Text(p.nama))],
            onChanged: (p) => _p = p ?? _p,
          ),
          const SizedBox(height: 18),
          FilledButton(key: const Key('daftar'), onPressed: () => _daftar(g), child: Text(tr('Daftar', 'Create account'))),
        ]),
      ),
    );
  }
}

class HalamanSandi extends StatefulWidget {
  const HalamanSandi({super.key});
  @override
  State<HalamanSandi> createState() => _HalamanSandiState();
}

class _HalamanSandiState extends State<HalamanSandi> {
  final _l = TextEditingController(), _b = TextEditingController(), _u = TextEditingController();
  var _g = <String, String>{};
  @override
  void dispose() {
    for (final c in [_l, _b, _u]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context);
    if (g.aku == null) return const TidakAda();
    return Scaffold(
      appBar: AppBar(title: Text(tr('Ubah kata sandi', 'Change password'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Isian('lama', tr('Kata sandi sekarang', 'Current password'), _l, sandi: true, galat: _g['lama']),
        Isian('baru', tr('Kata sandi baru', 'New password'), _b, sandi: true, galat: _g['baru'], bantuan: tr('Minimal 8 karakter', 'At least 8 characters')),
        Isian('ulang', tr('Ulangi kata sandi baru', 'Repeat new password'), _u, sandi: true, galat: _g['ulang']),
        FilledButton(
          key: const Key('simpan'),
          onPressed: () {
            final r = g.gantiSandi(_l.text, _b.text, _u.text);
            if (r.isNotEmpty) return setState(() => _g = r);
            kilat(context, tr('Kata sandi diganti.', 'Password changed.'));
            Navigator.pop(context);
          },
          child: Text(tr('Simpan kata sandi', 'Save password')),
        ),
      ]),
    );
  }
}
