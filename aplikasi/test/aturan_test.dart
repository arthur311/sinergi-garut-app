import 'package:flutter_test/flutter_test.dart';
import 'package:sinergi_garut/inti/bahasa.dart';
import 'package:sinergi_garut/inti/gudang.dart';
import 'package:sinergi_garut/inti/model.dart';
import 'package:sinergi_garut/layar/pesanan.dart';

import 'bantu.dart';

Item cari(Gudang g, String n) => g.item.firstWhere((x) => x.nama.startsWith(n));

void main() {
  void akun(Gudang g, String e) => expect(g.masuk('$e@demo.com', 'demo1234'), isNull);

  test('rupiah dan tanggal', () {
    Bahasa.en = false;
    expect(rupiah(35000), 'Rp35.000');
    expect(rupiah(12750000), 'Rp12.750.000');
    expect(tanggal('2026-08-05'), '5 Agu 2026');
    expect(selisihHari('2026-12-30', '2027-01-02'), 3);
    expect(tambahHari('2028-02-28', 1), '2028-02-29');
  });

  test('isian salah ditolak dan tidak membuat pesanan', () async {
    final (g, _, _) = await gudangBaru();
    akun(g, 'wisatawan');
    final n = g.pesanan.length;
    void salah(String item, String kunci, {int? jumlah = 1, String tgl = '2026-12-25', String keluar = '2026-12-26'}) {
      final e = <String, String>{};
      expect(g.pesan(cari(g, item), jumlah: jumlah, tgl: tgl, keluar: keluar, galat: e), isNull);
      expect(e, contains(kunci), reason: '$item $jumlah $tgl');
    }

    for (final j in [0, -5, null, 101]) {
      salah('Gunung', 'jumlah', jumlah: j);
    }
    for (final i in ['Gunung', 'Hotel', 'Dedi']) {
      salah(i, 'tgl', tgl: '2026-12-20');
      salah(i, 'tgl', tgl: '');
    }
    salah('Hotel', 'keluar', keluar: '2026-12-25');
    salah('Hotel', 'jumlah', jumlah: 16);
    salah('Rina', 'tgl', tgl: '2026-12-27');
    expect(g.pesanan.length, n);
  });

  test('stok berkurang, kembali saat batal, dan batal otomatis setelah 24 jam', () async {
    final (g, j, _) = await gudangBaru();
    akun(g, 'wisatawan');
    final x = cari(g, 'Pantai'), a = x.stok;
    final p = g.pesan(x, jumlah: 4, tgl: '2026-12-25')!;
    expect(p.total, 80000);
    expect(x.stok, a - 4);
    expect(g.batalkan(p), isTrue);
    expect(x.stok, a);
    expect(g.batalkan(p), isFalse);
    expect(x.stok, a);
    final q = g.pesan(x, jumlah: 3, tgl: '2026-12-25')!, tunggu = g.jumlahStatus(StatusPesanan.tunggu);
    j.kini = j.kini.add(const Duration(hours: 23, minutes: 59));
    g.periksaWaktu();
    expect(q.status, StatusPesanan.belum);
    j.kini = j.kini.add(const Duration(minutes: 1));
    expect(g.kirimBukti(q, fotoUji, 'E-Wallet'), isFalse);
    expect(q.status, StatusPesanan.batal);
    expect(q.waktuHabis, isTrue);
    expect(x.stok, a);
    expect(g.jumlahStatus(StatusPesanan.tunggu), tunggu);
  });

  test('kamar dihitung per malam', () async {
    final (g, _, _) = await gudangBaru();
    akun(g, 'wisatawan');
    final x = cari(g, 'Villa');
    expect(g.pesan(x, jumlah: 6, tgl: '2027-01-10', keluar: '2027-01-12')!.total, 6000000);
    expect(g.kamarSisa(x, '2027-01-11', '2027-01-13'), 2);
    expect(g.pesan(x, jumlah: 3, tgl: '2027-01-11', keluar: '2027-01-13'), isNull);
    expect(g.pesan(x, jumlah: 8, tgl: '2027-01-12', keluar: '2027-01-13'), isNotNull);
  });

  test('pemandu satu pesanan per tanggal, bebas lagi setelah batal', () async {
    final (g, _, _) = await gudangBaru();
    akun(g, 'wisatawan');
    final x = cari(g, 'Dedi'), p = g.pesan(x, jumlah: 2, tgl: '2027-01-05')!;
    expect(g.pesan(x, jumlah: 1, tgl: '2027-01-05'), isNull);
    g.batalkan(p);
    expect(g.pesan(x, jumlah: 1, tgl: '2027-01-05'), isNotNull);
  });

  test('hak akses: hanya admin mengonfirmasi, hanya pemilik mengubah', () async {
    final (g, j, _) = await gudangBaru();
    akun(g, 'wisatawan');
    final p = g.pesanan.firstWhere((p) => p.status == StatusPesanan.tunggu && p.akunId == g.aku!.id);
    expect(g.konfirmasi(p), isFalse);
    final sari = g.pesanan.firstWhere((o) => o.akunId != g.aku!.id);
    expect(g.batalkan(sari), isFalse);
    akun(g, 'pemilik');
    expect(g.pesan(cari(g, 'Situ'), jumlah: 1, tgl: '2027-01-05'), isNull);
    expect(g.simpanItem(cari(g, 'Situ'), {'nama': 'X', 'harga': '1', 'lokasi': 'Y', 'stok': '1'}), isNotEmpty);
    expect(g.hapusItem(cari(g, 'Situ')), isFalse);
    expect(g.hapusItem(cari(g, 'Gunung')), isFalse, reason: 'masih ada pesanan aktif');
    akun(g, 'admin');
    j.kini = j.kini.add(const Duration(hours: 5));
    expect(g.tolak(p, '  '), isFalse);
    expect(g.tolak(p, 'Buram'), isTrue);
    expect(g.sisaWaktu(p), batasBayar, reason: 'hitungan 24 jam dimulai lagi');
    expect(g.konfirmasi(p), isFalse, reason: 'belum ada bukti');
  });

  test('rekomendasi: anggaran, satu fasilitas, urut termurah', () async {
    final (g, _, _) = await gudangBaru();
    List<String> r(int a, [String? f]) => g.rekomendasi(a, f).map((x) => x.nama.split(' ').first).toList();
    expect(r(400000), ['Santolo', 'Hotel']);
    expect(r(400000, 'wifi'), ['Hotel']);
    expect(r(900000, 'ac'), ['Santolo']);
    expect(r(900000, 'kolam_renang'), ['Villa'], reason: 'kolam air panas bukan kolam renang');
    expect(r(100), isEmpty);
  });

  test('pendaftaran, persetujuan, kata sandi', () async {
    final (g, _, m) = await gudangBaru();
    expect(g.daftar(nama: '', email: 'x', hp: '1', sandi: 'abc', peran: Peran.admin).keys, containsAll(['nama', 'email', 'hp', 'sandi', 'peran']));
    expect(g.daftar(nama: 'A', email: 'SARI@demo.com', hp: '081200001111', sandi: 'rahasia123', peran: Peran.wisatawan), contains('email'));
    expect(g.daftar(nama: 'Baru', email: 'baru@x.id', hp: '081200001111', sandi: 'rahasia123', peran: Peran.tourGuide), isEmpty);
    expect(g.aku, isNull);
    expect(g.masuk('baru@x.id', 'rahasia123'), contains('belum disetujui'));
    akun(g, 'admin');
    g.putuskanAkun(g.akun.last, true);
    g.putuskanAkun(g.akun.firstWhere((a) => a.email == 'maya@demo.com'), false);
    expect(g.masuk('maya@demo.com', 'demo1234'), contains('ditolak'));
    expect(g.masuk('baru@x.id', 'rahasia123'), isNull);
    expect(g.gantiSandi('salah', 'abc', 'x').keys, containsAll(['lama', 'baru', 'ulang']));
    expect(g.gantiSandi('rahasia123', 'sandibaru1', 'sandibaru1'), isEmpty);
    expect(g.masuk('baru@x.id', 'rahasia123'), isNotNull);
    expect(g.masuk('baru@x.id', 'sandibaru1'), isNull);
    expect(m.isi, isNot(contains('sandibaru1')), reason: 'kata sandi tidak disimpan apa adanya');
  });

  test('data tetap ada setelah aplikasi dibuka lagi; data rusak tidak membuat macet', () async {
    final (g, j, m) = await gudangBaru();
    akun(g, 'wisatawan');
    final p = g.pesan(cari(g, 'Gunung'), jumlah: 2, tgl: '2026-12-30')!;
    g.kirimBukti(p, fotoUji, 'E-Wallet');
    final h = Gudang(penyimpan: m, jam: () => j.kini);
    await h.muat();
    expect(h.aku?.nama, 'Budi Santoso');
    expect(h.lihat(p.id)!.toJson(), p.toJson());
    expect(cari(h, 'Gunung').stok, cari(g, 'Gunung').stok);
    m.isi = '{rusak';
    await h.muat();
    expect(h.item, hasLength(9));
  });

  test('PDF e-tiket terbentuk, termasuk nama dengan huruf di luar Latin', () async {
    final (g, _, _) = await gudangBaru();
    for (final p in g.pesanan.where((p) => p.status == StatusPesanan.lunas)) {
      final b = await buatPdf(p, 'Budi 山 Santoso');
      expect(String.fromCharCodes(b.take(5)), '%PDF-');
    }
  });
}
