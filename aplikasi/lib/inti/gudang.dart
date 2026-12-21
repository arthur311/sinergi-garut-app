import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';

import 'bahasa.dart';
import 'model.dart';

/// Tempat menyimpan teks. Di HP memakai shared_preferences, di pengujian memakai memori.
abstract class Penyimpan {
  Future<String?> baca();
  Future<void> tulis(String isi);
}

const fasilitasPilihan = ['wifi', 'ac', 'kolam_renang', 'parkir', 'restoran'];
final _polaFasilitas = {
  'wifi': RegExp('wifi', caseSensitive: false),
  'ac': RegExp(r'\bac\b', caseSensitive: false),
  'kolam_renang': RegExp('kolam renang', caseSensitive: false),
  'parkir': RegExp('parkir', caseSensitive: false),
  'restoran': RegExp('restoran', caseSensitive: false),
};
String namaFasilitas(String k) => switch (k) {
      'wifi' => 'WiFi',
      'ac' => 'AC',
      'kolam_renang' => tr('Kolam renang', 'Swimming pool'),
      'parkir' => tr('Parkir', 'Parking'),
      _ => tr('Restoran', 'Restaurant'),
    };

const strukContoh = 'assets/struk_contoh.png';
const batasBayar = Duration(hours: 24);

/// Semua data dan aturan bisnis aplikasi. Versi uji coba: data hanya ada di HP ini.
class Gudang extends ChangeNotifier {
  Gudang({required this.penyimpan, DateTime Function()? jam, this.ambilFoto}) : _jam = jam ?? DateTime.now;

  final Penyimpan penyimpan;
  final DateTime Function() _jam;

  /// Membuka galeri dan mengembalikan alamat foto, atau null bila dibatalkan.
  Future<String?> Function()? ambilFoto;

  final akun = <Akun>[];
  final item = <Item>[];
  final pesanan = <Pesanan>[];
  int _no = 0;
  int? _masuk;
  int tab = 0;
  Jenis jelajah = Jenis.wisata;

  // ---------- Sesi ----------
  Akun? get aku => akun.where((a) => a.id == _masuk).firstOrNull;
  Peran? get peran => aku?.peran;

  void bukaTab(int n, {Jenis? jenis}) {
    tab = n;
    if (jenis != null) jelajah = jenis;
    notifyListeners();
  }

  void gantiBahasa(bool en) {
    Bahasa.en = en;
    _selesai();
  }

  /// Mengembalikan pesan galat, atau null bila berhasil.
  String? masuk(String email, String sandi) {
    final a = akun.where((a) => a.email.toLowerCase() == email.trim().toLowerCase()).firstOrNull;
    if (a == null || a.hash != _hash(sandi, a.garam)) return tr('Email atau kata sandi salah.', 'Wrong email or password.');
    if (a.status == StatusAkun.menunggu) return tr('Akun ini belum disetujui admin.', 'This account has not been approved by an admin.');
    if (a.status == StatusAkun.ditolak) return tr('Pendaftaran akun ini ditolak admin.', 'This registration was rejected by an admin.');
    _masuk = a.id;
    tab = 0;
    _selesai();
    return null;
  }

  void keluar() {
    _masuk = null;
    tab = 0;
    _selesai();
  }

  Map<String, String> daftar({required String nama, required String email, required String hp, required String sandi, required Peran peran}) {
    final e = <String, String>{};
    if (nama.trim().isEmpty) e['nama'] = tr('Isi nama lengkap.', 'Enter your full name.');
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email.trim())) {
      e['email'] = tr('Isi email yang benar.', 'Enter a valid email.');
    } else if (akun.any((a) => a.email.toLowerCase() == email.trim().toLowerCase())) {
      e['email'] = tr('Email sudah terdaftar.', 'This email is already registered.');
    }
    if (!RegExp(r'^[0-9+][0-9 -]{8,16}$').hasMatch(hp.trim())) e['hp'] = tr('Isi nomor HP yang benar.', 'Enter a valid phone number.');
    if (sandi.length < 8) e['sandi'] = tr('Kata sandi minimal 8 karakter.', 'Password needs at least 8 characters.');
    if (peran == Peran.admin) e['peran'] = tr('Peran ini tidak bisa didaftarkan.', 'This role cannot be registered.');
    if (e.isNotEmpty) return e;
    final a = _buatAkun(nama.trim(), email.trim(), sandi, peran, peran == Peran.wisatawan ? StatusAkun.aktif : StatusAkun.menunggu, hp.trim());
    if (a.status == StatusAkun.aktif) {
      _masuk = a.id;
      tab = 0;
    }
    _selesai();
    return e;
  }

  Map<String, String> gantiSandi(String lama, String baru, String ulang) {
    final a = aku!, e = <String, String>{};
    if (a.hash != _hash(lama, a.garam)) e['lama'] = tr('Kata sandi sekarang salah.', 'Current password is wrong.');
    if (baru.length < 8) e['baru'] = tr('Minimal 8 karakter.', 'At least 8 characters.');
    if (baru != ulang) e['ulang'] = tr('Kata sandi tidak sama.', 'Passwords do not match.');
    if (e.isEmpty) {
      a.garam = _acak(12);
      a.hash = _hash(baru, a.garam);
      _selesai();
    }
    return e;
  }

  // ---------- Pencarian ----------
  List<Item> semua(Jenis j) => item.where((x) => x.jenis == j).toList();
  Item? cari(int id) => item.where((x) => x.id == id).firstOrNull;
  Pesanan? lihat(int id) => pesanan.where((p) => p.id == id).firstOrNull;
  Akun? pemesan(Pesanan p) => akun.where((a) => a.id == p.akunId).firstOrNull;
  List<Pesanan> get pesananku => pesanan.where((p) => p.akunId == _masuk).toList();
  List<Item> get dataku => item.where((x) => x.pemilik == _masuk && _masuk != null).toList();
  List<Pesanan> get pesananMasuk {
    final id = dataku.map((x) => x.id).toSet();
    return pesanan.where((p) => id.contains(p.itemId)).toList();
  }

  List<Item> rekomendasi(int anggaran, String? fasilitas) => semua(Jenis.penginapan).where((x) => x.harga <= anggaran && (fasilitas == null || _polaFasilitas[fasilitas]!.hasMatch(x.fasilitas))).toList()..sort((a, b) => a.harga.compareTo(b.harga));

  // ---------- Pemesanan ----------
  String hari([int n = 0]) => tambahHari(isoTanggal(_jam()), n);

  int kamarTerpakai(int id, String masuk, String keluar) {
    var puncak = 0;
    for (var h = masuk; h.compareTo(keluar) < 0; h = tambahHari(h, 1)) {
      final n = pesanan.where((p) => p.itemId == id && p.jenis == Jenis.penginapan && p.aktif && p.tgl.compareTo(h) <= 0 && h.compareTo(p.keluar) < 0).fold(0, (a, p) => a + p.jumlah);
      puncak = max(puncak, n);
    }
    return puncak;
  }

  int kamarSisa(Item x, String masuk, String keluar) => max(0, x.kamar - kamarTerpakai(x.id, masuk, keluar));

  int _puncakKamar(Item x) => pesanan.where((p) => p.itemId == x.id && p.aktif && p.keluar.compareTo(hari()) > 0).fold(0, (a, p) => max(a, kamarTerpakai(x.id, p.tgl, p.keluar)));

  int pesananAktif(Item x) => pesanan.where((p) => p.itemId == x.id && p.aktif && (p.keluar.isEmpty ? p.tgl : p.keluar).compareTo(hari()) >= 0).length;

  int hitung(Item x, int? jumlah, String tgl, String keluar) {
    if (jumlah == null || jumlah < 1) return 0;
    if (x.jenis != Jenis.penginapan) return x.harga * jumlah;
    final m = tgl.isEmpty || keluar.isEmpty ? 0 : selisihHari(tgl, keluar);
    return m > 0 ? x.harga * m * jumlah : 0;
  }

  Map<String, String> periksa(Item x, int? jumlah, String tgl, String keluar) {
    final e = <String, String>{};
    if (tgl.isEmpty) {
      e['tgl'] = tr('Pilih tanggal dulu.', 'Choose a date first.');
    } else if (tgl.compareTo(hari()) < 0) {
      e['tgl'] = tr('Tanggal sudah lewat. Pilih hari ini atau setelahnya.', 'This date has passed. Choose today or later.');
    }
    if (x.jenis == Jenis.penginapan) {
      if (keluar.isEmpty) {
        e['keluar'] = tr('Pilih tanggal check-out.', 'Choose a check-out date.');
      } else if (tgl.isNotEmpty && keluar.compareTo(tgl) <= 0) {
        e['keluar'] = tr('Check-out harus setelah check-in.', 'Check-out must be after check-in.');
      }
    }
    if (jumlah == null || jumlah < 1) {
      e['jumlah'] = tr('Isi angka bulat, minimal 1.', 'Enter a whole number, at least 1.');
    } else if (x.jenis == Jenis.wisata && jumlah > x.stok) {
      e['jumlah'] = x.stok > 0 ? tr('Stok tersisa ${x.stok} tiket.', 'Only ${x.stok} tickets left.') : tr('Tiket habis.', 'Tickets are sold out.');
    }
    if (e.isEmpty && x.jenis == Jenis.penginapan) {
      final s = kamarSisa(x, tgl, keluar);
      if (jumlah! > s) e['jumlah'] = s > 0 ? tr('Tersisa $s kamar pada tanggal itu.', 'Only $s rooms left on those dates.') : tr('Kamar penuh pada tanggal itu.', 'Fully booked on those dates.');
    }
    if (!e.containsKey('tgl') && x.jenis == Jenis.guide && pesanan.any((p) => p.itemId == x.id && p.aktif && p.tgl == tgl)) {
      e['tgl'] = tr('Pemandu sudah dipesan pada tanggal itu.', 'This guide is already booked on that date.');
    }
    return e;
  }

  /// Membuat pesanan. Bila ada isian salah, [galat] terisi dan hasilnya null.
  Pesanan? pesan(Item x, {required int? jumlah, required String tgl, String keluar = '', String catatan = '', Map<String, String>? galat}) {
    if (peran != Peran.wisatawan) return null;
    final e = periksa(x, jumlah, tgl, keluar);
    if (e.isNotEmpty) {
      galat?.addAll(e);
      return null;
    }
    final p = _pesan(x, _masuk!, jumlah!, tgl, keluar, catatan);
    _selesai();
    return p;
  }

  Pesanan _pesan(Item x, int uid, int jumlah, String tgl, String keluar, String catatan) {
    final k = x.jenis == Jenis.penginapan ? keluar : '';
    final p = Pesanan(id: ++_no, jenis: x.jenis, itemId: x.id, akunId: uid, nama: x.nama, lokasi: x.lokasi, harga: x.harga, jumlah: jumlah, tgl: tgl, keluar: k, catatan: catatan.trim(), total: hitung(x, jumlah, tgl, k), kode: '${x.jenis.awalan}-${_acak(8)}', mulai: _jam().millisecondsSinceEpoch);
    if (x.jenis == Jenis.wisata) x.stok -= jumlah;
    pesanan.insert(0, p);
    return p;
  }

  Duration sisaWaktu(Pesanan p) {
    final d = DateTime.fromMillisecondsSinceEpoch(p.mulai).add(batasBayar).difference(_jam());
    return d.isNegative ? Duration.zero : d;
  }

  void _batal(Pesanan p, {bool waktu = false}) {
    if (!p.aktif) return;
    p
      ..status = StatusPesanan.batal
      ..alasan = ''
      ..waktuHabis = waktu;
    if (p.jenis == Jenis.wisata) cari(p.itemId)?.stok += p.jumlah;
  }

  /// Batalkan pesanan yang tidak dibayar dalam 24 jam.
  void periksaWaktu() {
    final habis = pesanan.where((p) => p.status == StatusPesanan.belum && sisaWaktu(p) == Duration.zero).toList();
    for (final p in habis) {
      _batal(p, waktu: true);
    }
    if (habis.isNotEmpty) _selesai();
  }

  bool batalkan(Pesanan p) {
    if (p.akunId != _masuk || p.status != StatusPesanan.belum) return false;
    _batal(p);
    _selesai();
    return true;
  }

  bool kirimBukti(Pesanan p, String foto, String metode) {
    periksaWaktu();
    if (p.akunId != _masuk || p.status != StatusPesanan.belum || foto.isEmpty) return false;
    p
      ..bukti = foto
      ..metode = metode
      ..alasan = ''
      ..status = StatusPesanan.tunggu;
    _selesai();
    return true;
  }

  // ---------- Admin ----------
  bool get _admin => peran == Peran.admin;

  bool konfirmasi(Pesanan p) {
    if (!_admin || p.status != StatusPesanan.tunggu || p.bukti.isEmpty) return false;
    p.status = StatusPesanan.lunas;
    _selesai();
    return true;
  }

  bool tolak(Pesanan p, String alasan) {
    if (!_admin || p.status != StatusPesanan.tunggu || alasan.trim().isEmpty) return false;
    p
      ..status = StatusPesanan.belum
      ..alasan = alasan.trim()
      ..bukti = ''
      ..mulai = _jam().millisecondsSinceEpoch;
    _selesai();
    return true;
  }

  void putuskanAkun(Akun a, bool setuju) {
    if (!_admin || a.status != StatusAkun.menunggu) return;
    a.status = setuju ? StatusAkun.aktif : StatusAkun.ditolak;
    _selesai();
  }

  void tetapkan(Item x, Akun a) {
    if (!_admin || a.peran.kelola != x.jenis || a.status != StatusAkun.aktif) return;
    x.pemilik = a.id;
    _selesai();
  }

  int jumlahStatus(StatusPesanan s) => pesanan.where((p) => p.status == s).length;
  int pendapatan([Jenis? j]) => pesanan.where((p) => p.status == StatusPesanan.lunas && (j == null || p.jenis == j)).fold(0, (a, p) => a + p.total);

  // ---------- Pengelola ----------
  /// Simpan data baru ([x] null) atau perubahan. Mengembalikan isian yang salah.
  Map<String, String> simpanItem(Item? x, Map<String, String> f) {
    final j = peran?.kelola, e = <String, String>{};
    if (j == null || (x != null && x.pemilik != _masuk)) return {'nama': tr('Data ini bukan milik Anda.', 'This entry is not yours.')};
    void wajib(String k) {
      if ((f[k] ?? '').trim().isEmpty) e[k] = tr('Wajib diisi.', 'Required.');
    }

    int angka(String k, int min) {
      final n = int.tryParse((f[k] ?? '').trim());
      if (n == null || n < min) e[k] = tr('Isi angka bulat, minimal $min.', 'Enter a whole number, at least $min.');
      return n ?? 0;
    }

    wajib('nama');
    final harga = angka('harga', 1);
    var stok = 0, kamar = 0;
    if (j == Jenis.guide) {
      ['bahasa', 'kontak', 'pengalaman'].forEach(wajib);
    } else {
      wajib('lokasi');
    }
    if (j == Jenis.wisata) stok = angka('stok', 0);
    if (j == Jenis.penginapan) {
      kamar = angka('kamar', 1);
      if (x != null && !e.containsKey('kamar') && kamar < _puncakKamar(x)) e['kamar'] = tr('Sudah ada ${_puncakKamar(x)} kamar yang dipesan.', '${_puncakKamar(x)} rooms are already booked.');
    }
    if (e.isNotEmpty) return e;
    String t(String k) => (f[k] ?? '').trim();
    final y = x ?? Item(id: ++_no, jenis: j, nama: '', harga: 0, pemilik: _masuk);
    y
      ..nama = t('nama')
      ..harga = harga
      ..stok = stok
      ..kamar = kamar
      ..lokasi = t('lokasi')
      ..fasilitas = t('fasilitas')
      ..bahasa = t('bahasa')
      ..kontak = t('kontak')
      ..pengalaman = t('pengalaman')
      ..deskripsi = t('deskripsi')
      ..foto = t('foto');
    if (x == null) item.insert(0, y);
    _selesai();
    return e;
  }

  bool hapusItem(Item x) {
    if (x.pemilik != _masuk || pesananAktif(x) > 0) return false;
    item.remove(x);
    _selesai();
    return true;
  }

  // ---------- Simpan dan muat ----------
  void _selesai() {
    notifyListeners();
    penyimpan.tulis(jsonEncode({'no': _no, 'masuk': _masuk, 'en': Bahasa.en, 'akun': akun, 'item': item, 'pesanan': pesanan}));
  }

  Future<void> muat() async {
    final s = await penyimpan.baca();
    if (s == null) {
      isiContoh();
    } else {
      try {
        final j = jsonDecode(s) as Map<String, dynamic>;
        List<Map<String, dynamic>> d(String k) => (j[k] as List).cast<Map<String, dynamic>>();
        akun
          ..clear()
          ..addAll(d('akun').map(Akun.dari));
        item
          ..clear()
          ..addAll(d('item').map(Item.dari));
        pesanan
          ..clear()
          ..addAll(d('pesanan').map(Pesanan.dari));
        _no = j['no'];
        _masuk = j['masuk'];
        Bahasa.en = j['en'] == true;
      } catch (e) {
        debugPrint('Data tersimpan rusak, memakai data contoh: $e');
        isiContoh();
      }
    }
    periksaWaktu();
  }

  Akun _buatAkun(String nama, String email, String sandi, Peran p, [StatusAkun s = StatusAkun.aktif, String hp = '']) {
    final g = _acak(12);
    final a = Akun(id: ++_no, nama: nama, email: email, hp: hp, garam: g, hash: _hash(sandi, g), peran: p, status: s);
    akun.add(a);
    return a;
  }

  /// Data contoh dari database/seeders repo web. Jumlah kamar adalah contoh.
  void isiContoh() {
    akun.clear();
    item.clear();
    pesanan.clear();
    _no = 0;
    _masuk = null;
    tab = 0;
    const s = 'demo1234';
    final budi = _buatAkun('Budi Santoso', 'wisatawan@demo.com', s, Peran.wisatawan);
    final sari = _buatAkun('Sari Dewi', 'sari@demo.com', s, Peran.wisatawan);
    final rudi = _buatAkun('Rudi Hermawan', 'pemilik@demo.com', s, Peran.pemilikWisata);
    final yuni = _buatAkun('Yuni Astuti', 'penginapan@demo.com', s, Peran.pemilikPenginapan);
    final dedi = _buatAkun('Dedi Suryana', 'guide@demo.com', s, Peran.tourGuide);
    _buatAkun('Admin', 'admin@demo.com', s, Peran.admin);
    _buatAkun('Asep Nugraha', 'asep@demo.com', s, Peran.pemilikPenginapan, StatusAkun.menunggu);
    _buatAkun('Maya Puspita', 'maya@demo.com', s, Peran.pemilikWisata, StatusAkun.menunggu);
    Item w(String n, String l, int h, String d, String f, int? p) => Item(id: ++_no, jenis: Jenis.wisata, nama: n, lokasi: l, harga: h, stok: 100, deskripsi: d, foto: 'assets/foto/$f.jpg', pemilik: p);
    Item p(String n, String l, int h, int k, String fs, String d, String f, int? o) => Item(id: ++_no, jenis: Jenis.penginapan, nama: n, lokasi: l, harga: h, kamar: k, fasilitas: fs, deskripsi: d, foto: f.isEmpty ? '' : 'assets/foto/$f.jpg', pemilik: o);
    Item g(String n, String b, String k, int h, String a, String d, int? o) => Item(id: ++_no, jenis: Jenis.guide, nama: n, bahasa: b, kontak: k, harga: h, pengalaman: a, deskripsi: d, pemilik: o);
    final papandayan = w('Gunung Papandayan', 'Cisurupan, Garut', 35000, 'Wisata gunung populer dengan pemandangan indah.', 'papandayan', rudi.id);
    final santolo = w('Pantai Santolo', 'Pameungpeuk, Garut', 20000, 'Pantai indah dengan pasir putih.', 'santolo', rudi.id);
    final cipanas = p('Hotel Cipanas Garut', 'Tarogong Kaler, Garut', 375000, 15, 'Kolam air panas, WiFi, parkir, restoran', 'Penginapan nyaman dekat kawasan wisata Cipanas Garut.', 'cipanas', yuni.id);
    final rina = g('Rina Mulyani', 'Indonesia, Sunda', '081234567890', 150000, '3 Tahun', 'Tour guide ramah untuk wisata alam dan budaya Garut.', null);
    final tika = g('Tika Lestari', 'Indonesia, Inggris', '083812345678', 200000, '4 Tahun', 'Cocok untuk wisatawan lokal maupun mancanegara.', null);
    item.addAll([
      papandayan,
      santolo,
      w('Situ Bagendit', 'Banyuresmi, Garut', 15000, 'Danau wisata terkenal di Garut.', 'bagendit', null),
      cipanas,
      p('Villa Darajat Pass', 'Samarang, Garut', 500000, 8, 'Villa keluarga, pemandangan alam, kolam renang', 'Villa dengan suasana pegunungan dan udara sejuk.', 'darajat', yuni.id),
      p('Santolo Beach Inn', 'Pameungpeuk, Garut', 300000, 20, 'Dekat pantai, kamar AC, parkir', 'Penginapan dekat Pantai Santolo untuk liburan keluarga.', '', null),
      rina,
      g('Dedi Suryana', 'Indonesia, Sunda', '082112345678', 175000, '5 Tahun', 'Berpengalaman mendampingi wisatawan ke Papandayan dan Darajat.', dedi.id),
      tika,
    ]);
    void bayar(Pesanan o, StatusPesanan st, [String m = 'Transfer Bank']) => o
      ..status = st
      ..metode = m
      ..bukti = strukContoh;
    _batal(_pesan(santolo, budi.id, 1, hari(-6), '', ''), waktu: true);
    bayar(_pesan(tika, sari.id, 2, hari(4), '', ''), StatusPesanan.lunas);
    bayar(_pesan(papandayan, sari.id, 3, hari(5), '', ''), StatusPesanan.tunggu, 'E-Wallet');
    _pesan(rina, budi.id, 3, hari(6), '', '').mulai -= const Duration(hours: 6).inMilliseconds;
    bayar(_pesan(cipanas, budi.id, 1, hari(2), hari(4), ''), StatusPesanan.tunggu);
    bayar(_pesan(papandayan, budi.id, 2, hari(2), '', ''), StatusPesanan.lunas);
    _selesai();
  }

  static final _r = Random.secure();
  static String _acak(int n) {
    const h = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    return List.generate(n, (_) => h[_r.nextInt(h.length)]).join();
  }

  static String _hash(String sandi, String garam) => sha256.convert(utf8.encode('$garam:$sandi')).toString();
}

/// Memberi akses ke [Gudang] dan menggambar ulang layar saat data berubah.
class Lingkup extends InheritedNotifier<Gudang> {
  const Lingkup({super.key, required Gudang gudang, required super.child}) : super(notifier: gudang);
  static Gudang of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<Lingkup>()!.notifier!;
  static Gudang baca(BuildContext c) => c.getInheritedWidgetOfExactType<Lingkup>()!.notifier!;
}
