import 'bahasa.dart';

enum Jenis { wisata, penginapan, guide }

enum Peran { wisatawan, pemilikWisata, pemilikPenginapan, tourGuide, admin }

enum StatusPesanan { belum, tunggu, lunas, batal }

enum StatusAkun { aktif, menunggu, ditolak }

T _enum<T extends Enum>(List<T> v, Object? n) => v.firstWhere((e) => e.name == n, orElse: () => v.first);

extension NamaPeran on Peran {
  String get nama => switch (this) {
        Peran.wisatawan => tr('Wisatawan', 'Traveler'),
        Peran.pemilikWisata => tr('Pemilik Wisata', 'Attraction Owner'),
        Peran.pemilikPenginapan => tr('Pemilik Penginapan', 'Lodging Owner'),
        Peran.tourGuide => 'Tour Guide',
        Peran.admin => 'Admin',
      };

  /// Jenis data yang dikelola peran ini, bila ada.
  Jenis? get kelola => switch (this) {
        Peran.pemilikWisata => Jenis.wisata,
        Peran.pemilikPenginapan => Jenis.penginapan,
        Peran.tourGuide => Jenis.guide,
        _ => null,
      };
}

extension NamaJenis on Jenis {
  String get nama => switch (this) {
        Jenis.wisata => tr('Tiket wisata', 'Attraction ticket'),
        Jenis.penginapan => tr('Penginapan', 'Lodging'),
        Jenis.guide => 'Tour guide',
      };
  String get satuan => switch (this) {
        Jenis.wisata => tr('tiket', 'ticket'),
        Jenis.penginapan => tr('malam', 'night'),
        Jenis.guide => tr('orang', 'person'),
      };
  String get awalan => switch (this) { Jenis.wisata => 'ETK', Jenis.penginapan => 'HTL', Jenis.guide => 'GDE' };
}

extension NamaStatus on StatusPesanan {
  String get nama => switch (this) {
        StatusPesanan.belum => tr('Belum Dibayar', 'Unpaid'),
        StatusPesanan.tunggu => tr('Menunggu Konfirmasi', 'Awaiting Confirmation'),
        StatusPesanan.lunas => tr('Lunas', 'Paid'),
        StatusPesanan.batal => tr('Dibatalkan', 'Cancelled'),
      };
}

class Akun {
  Akun({required this.id, required this.nama, required this.email, this.hp = '', required this.garam, required this.hash, required this.peran, this.status = StatusAkun.aktif});
  final int id;
  String nama, email, hp, garam, hash;
  final Peran peran;
  StatusAkun status;

  Map<String, dynamic> toJson() => {'id': id, 'nama': nama, 'email': email, 'hp': hp, 'garam': garam, 'hash': hash, 'peran': peran.name, 'status': status.name};
  factory Akun.dari(Map<String, dynamic> j) => Akun(
      id: j['id'], nama: j['nama'], email: j['email'], hp: j['hp'] ?? '', garam: j['garam'], hash: j['hash'], peran: _enum(Peran.values, j['peran']), status: _enum(StatusAkun.values, j['status']));
}

/// Satu wisata, penginapan, atau pemandu.
class Item {
  Item({required this.id, required this.jenis, required this.nama, required this.harga, this.lokasi = '', this.stok = 0, this.kamar = 0, this.fasilitas = '', this.bahasa = '', this.kontak = '', this.pengalaman = '', this.deskripsi = '', this.foto = '', this.pemilik});
  final int id;
  final Jenis jenis;
  String nama, lokasi, fasilitas, bahasa, kontak, pengalaman, deskripsi, foto;
  int harga, stok, kamar;
  int? pemilik;

  bool cocok(String kata) => [nama, lokasi, fasilitas, bahasa, deskripsi].join(' ').toLowerCase().contains(kata.trim().toLowerCase());

  Map<String, dynamic> toJson() => {
        'id': id, 'jenis': jenis.name, 'nama': nama, 'harga': harga, 'lokasi': lokasi, 'stok': stok, 'kamar': kamar, 'fasilitas': fasilitas,
        'bahasa': bahasa, 'kontak': kontak, 'pengalaman': pengalaman, 'deskripsi': deskripsi, 'foto': foto, 'pemilik': pemilik,
      };
  factory Item.dari(Map<String, dynamic> j) => Item(
      id: j['id'], jenis: _enum(Jenis.values, j['jenis']), nama: j['nama'], harga: j['harga'], lokasi: j['lokasi'], stok: j['stok'], kamar: j['kamar'], fasilitas: j['fasilitas'],
      bahasa: j['bahasa'], kontak: j['kontak'], pengalaman: j['pengalaman'], deskripsi: j['deskripsi'], foto: j['foto'], pemilik: j['pemilik']);
}

class Pesanan {
  Pesanan({required this.id, required this.jenis, required this.itemId, required this.akunId, required this.nama, this.lokasi = '', required this.harga, required this.jumlah, required this.tgl, this.keluar = '', this.catatan = '', required this.total, this.status = StatusPesanan.belum, this.metode = '', this.bukti = '', this.alasan = '', this.waktuHabis = false, required this.kode, required this.mulai});
  final int id, itemId, akunId, harga, jumlah, total;
  final Jenis jenis;
  final String nama, lokasi, tgl, keluar, catatan, kode;
  StatusPesanan status;
  String metode, bukti, alasan;
  bool waktuHabis;

  /// Awal hitungan 24 jam (milidetik).
  int mulai;

  bool get aktif => status != StatusPesanan.batal;
  int get malam => keluar.isEmpty ? 0 : selisihHari(tgl, keluar);

  String get rincian => switch (jenis) {
        Jenis.wisata => '$jumlah ${tr('tiket', jumlah > 1 ? 'tickets' : 'ticket')}, ${tanggal(tgl)}',
        Jenis.penginapan => '${tanggal(tgl)} - ${tanggal(keluar)}, $jumlah ${tr('kamar', jumlah > 1 ? 'rooms' : 'room')}',
        Jenis.guide => '${tanggal(tgl)}, $jumlah ${tr('orang', jumlah > 1 ? 'people' : 'person')}',
      };

  /// Pasangan label dan isi untuk detail, e-tiket, dan PDF.
  List<(String, String)> get isi => [
        (switch (jenis) { Jenis.wisata => tr('Tanggal kunjungan', 'Visit date'), Jenis.guide => tr('Tanggal tur', 'Tour date'), Jenis.penginapan => 'Check-in' }, tanggal(tgl)),
        if (jenis == Jenis.penginapan) ('Check-out', tanggal(keluar)),
        if (jenis == Jenis.penginapan) (tr('Lama', 'Nights'), '$malam ${tr('malam', malam > 1 ? 'nights' : 'night')}'),
        (switch (jenis) { Jenis.wisata => tr('Jumlah tiket', 'Tickets'), Jenis.guide => tr('Jumlah orang', 'People'), Jenis.penginapan => tr('Jumlah kamar', 'Rooms') }, '$jumlah'),
        if (lokasi.isNotEmpty) (tr('Lokasi', 'Location'), lokasi),
        if (catatan.isNotEmpty) (tr('Catatan', 'Notes'), catatan),
      ];

  Map<String, dynamic> toJson() => {
        'id': id, 'jenis': jenis.name, 'itemId': itemId, 'akunId': akunId, 'nama': nama, 'lokasi': lokasi, 'harga': harga, 'jumlah': jumlah, 'tgl': tgl, 'keluar': keluar, 'catatan': catatan,
        'total': total, 'status': status.name, 'metode': metode, 'bukti': bukti, 'alasan': alasan, 'waktuHabis': waktuHabis, 'kode': kode, 'mulai': mulai,
      };
  factory Pesanan.dari(Map<String, dynamic> j) => Pesanan(
      id: j['id'], jenis: _enum(Jenis.values, j['jenis']), itemId: j['itemId'], akunId: j['akunId'], nama: j['nama'], lokasi: j['lokasi'], harga: j['harga'], jumlah: j['jumlah'], tgl: j['tgl'], keluar: j['keluar'],
      catatan: j['catatan'], total: j['total'], status: _enum(StatusPesanan.values, j['status']), metode: j['metode'], bukti: j['bukti'], alasan: j['alasan'], waktuHabis: j['waktuHabis'], kode: j['kode'], mulai: j['mulai']);
}
