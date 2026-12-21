import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinergi_garut/inti/bahasa.dart';
import 'package:sinergi_garut/inti/model.dart';

import 'bantu.dart';

void main() {
  for (final (tabel, nama, total, judul) in [('Wisata', 'Gunung Papandayan', 'Rp70.000', 'Tiket masuk'), ('Penginapan', 'Villa Darajat Pass', 'Rp1.000.000', 'Bukti booking penginapan'), ('Tour Guide', 'Dedi Suryana', 'Rp350.000', 'Bukti booking tour guide')]) {
    testWidgets('alur penuh $nama', (t) async {
      final g = await mulai(t);
      await masuk(t, g, 'wisatawan@demo.com');
      await tab(t, 1);
      await ketuk(t, find.descendant(of: find.byType(SegmentedButton<Jenis>), matching: find.text(tabel)));
      await ketuk(t, find.text(nama));
      await ketuk(t, k('tambah'));
      expect((t.widget(k('total')) as Text).data, total);
      await ketuk(t, k('pesan'));
      final p = g.pesanan.first;
      expect(p.nama, nama);
      await ketuk(t, k('kirim'));
      expect(find.text('Pilih foto bukti pembayaran dulu.'), findsOneWidget);
      await ketuk(t, k('pilih-foto'));
      await ketuk(t, k('kirim'));
      expect(p.status, StatusPesanan.tunggu);
      expect(p.bukti, fotoUji);
      expect(find.byType(NavigationBar), findsOneWidget);

      await masuk(t, g, 'admin@demo.com');
      await tab(t, 1);
      await ketuk(t, k('tolak-${p.id}'));
      await ketuk(t, k('kirim-tolak'));
      expect(find.text('Isi alasan penolakan.'), findsOneWidget);
      await isi(t, 'alasan', 'Foto buram');
      await ketuk(t, k('kirim-tolak'));
      expect(p.status, StatusPesanan.belum);

      await masuk(t, g, 'wisatawan@demo.com');
      await tab(t, 2);
      expect(find.text('Foto buram'), findsOneWidget);
      await ketuk(t, k('bayar-${p.id}'));
      await ketuk(t, k('struk'));
      await ketuk(t, k('kirim'));

      await masuk(t, g, 'admin@demo.com');
      final uang = g.pendapatan();
      await tab(t, 1);
      await ketuk(t, k('lunas-${p.id}'));
      expect(g.pendapatan(), uang + p.total);

      await masuk(t, g, 'wisatawan@demo.com');
      await tab(t, 2);
      await ketuk(t, k('tiket-${p.id}'));
      expect(find.text(judul), findsOneWidget);
      expect(find.text(p.kode), findsOneWidget);
      expect(find.text(total), findsOneWidget);
    });
  }

  testWidgets('tamu diajak masuk, lalu kembali ke halaman yang sama', (t) async {
    final g = await mulai(t);
    await tab(t, 2);
    expect(find.text('Masuk untuk melihat pesanan'), findsOneWidget);
    await tab(t, 1);
    await ketuk(t, find.text('Pantai Santolo'));
    expect(k('pesan'), findsNothing);
    await ketuk(t, k('masuk-dulu'));
    await isi(t, 'email', 'wisatawan@demo.com');
    await isi(t, 'sandi', 'salah');
    await ketuk(t, k('masuk'));
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
    await isi(t, 'sandi', 'demo1234');
    await ketuk(t, k('masuk'));
    expect(g.peran, Peran.wisatawan);
    await t.ensureVisible(k('pesan'));
    expect(find.text('Pantai Santolo'), findsWidgets);
  });

  testWidgets('pencarian huruf demi huruf, buka hasil, tombol Kembali Android', (t) async {
    await mulai(t);
    await ketuk(t, k('buka-cari'));
    for (final s in ['s', 'sa', 'san', 'sant', 'santolo']) {
      await isi(t, 'cari', s);
    }
    expect(find.text('Pantai Santolo'), findsOneWidget);
    await ketuk(t, find.text('Santolo Beach Inn'));
    expect(find.text('Rp300.000 / malam', findRichText: true), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(k('isi-cari'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tab(t, 3);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(k('buka-cari'), findsOneWidget, reason: 'Kembali dari tab lain menuju Beranda');
  });

  testWidgets('pengelola tambah, ubah, hapus dan wisatawan melihatnya', (t) async {
    final g = await mulai(t);
    await masuk(t, g, 'penginapan@demo.com');
    await ketuk(t, k('tambah-data'));
    await ketuk(t, k('simpan'));
    expect(find.text('Wajib diisi.'), findsNWidgets(2));
    await isi(t, 'nama', 'Losmen Uji');
    await isi(t, 'lokasi', 'Garut Kota');
    await isi(t, 'harga', '0');
    await isi(t, 'kamar', '4');
    await ketuk(t, k('simpan'));
    expect(find.textContaining('minimal 1'), findsOneWidget);
    await isi(t, 'harga', '90000');
    await ketuk(t, k('pilih-foto'));
    await ketuk(t, k('simpan'));
    final x = g.item.first;
    expect((x.nama, x.harga, x.kamar, x.foto), ('Losmen Uji', 90000, 4, fotoUji));
    await ketuk(t, k('ubah-${x.id}'));
    await isi(t, 'harga', '95000');
    await ketuk(t, k('simpan'));
    await masuk(t, g, 'wisatawan@demo.com');
    g.bukaTab(1, jenis: Jenis.penginapan);
    await t.pumpAndSettle();
    expect(find.text('Rp95.000 / malam', findRichText: true), findsOneWidget);
    await masuk(t, g, 'penginapan@demo.com');
    await ketuk(t, k('hapus-${x.id}'));
    await ketuk(t, k('ya'));
    expect(g.cari(x.id), isNull);
    final cipanas = g.item.firstWhere((x) => x.nama.startsWith('Hotel'));
    await ketuk(t, k('hapus-${cipanas.id}'));
    expect(find.textContaining('pesanan aktif'), findsOneWidget);
    expect(k('ya'), findsNothing);
  });

  testWidgets('admin menyetujui akun dan menetapkan pemilik', (t) async {
    final g = await mulai(t);
    await masuk(t, g, 'admin@demo.com');
    await tab(t, 2);
    await ketuk(t, k('setuju-maya@demo.com'));
    await ketuk(t, k('tolakakun-asep@demo.com'));
    expect(g.akun.where((a) => a.status == StatusAkun.menunggu), isEmpty);
    await ketuk(t, find.textContaining('Tanpa pemilik'));
    final x = g.item.firstWhere((x) => x.nama == 'Situ Bagendit');
    await ketuk(t, k('tetapkan-${x.id}'));
    expect(find.text('Pilih pengelola dulu.'), findsOneWidget);
    await ketuk(t, k('pemilik-${x.id}'));
    await ketuk(t, find.text('Maya Puspita').last);
    await ketuk(t, k('tetapkan-${x.id}'));
    expect(x.pemilik, g.akun.firstWhere((a) => a.nama == 'Maya Puspita').id);
    expect(k('tetapkan-${x.id}'), findsNothing);
  });

  testWidgets('daftar sebagai pengelola lewat layar', (t) async {
    final g = await mulai(t);
    await tab(t, 3);
    await ketuk(t, k('menu-daftar'));
    await ketuk(t, k('daftar'));
    expect(find.text('Isi nama lengkap.'), findsOneWidget);
    await isi(t, 'nama', 'Wati');
    await isi(t, 'email', 'wati@x.id');
    await isi(t, 'hp', '081200001111');
    await isi(t, 'sandi', 'rahasia123');
    await ketuk(t, k('isi-peran'));
    expect(find.text('Admin'), findsNothing);
    await ketuk(t, find.text('Tour Guide').last);
    await ketuk(t, k('daftar'));
    expect(find.textContaining('setelah disetujui admin'), findsOneWidget);
    expect(g.akun.last.status, StatusAkun.menunggu);
  });

  // Kelebihan lebar otomatis menggagalkan pengujian. Diulang di HP kecil dengan huruf besar dan bahasa Inggris.
  for (final (nama, l, p, huruf, en) in [('normal', 393.0, 851.0, 1.0, false), ('kecil huruf besar', 320.0, 640.0, 1.4, true)]) {
    testWidgets('semua layar tampil rapi: $nama', (t) async {
      final gambar = Platform.environment['GAMBAR'] == '1' && !en;
      final g = await mulai(t, l: l, p: p, huruf: huruf);
      if (en) g.gantiBahasa(true);
      await t.pumpAndSettle();
      var n = 0;
      Future<void> foto(String s) async {
        await t.pumpAndSettle();
        final teks = t.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? w.textSpan?.toPlainText() ?? '').join('\n');
        if (en) {
          // Isi data (deskripsi, fasilitas) memang berbahasa Indonesia, jadi tidak ikut diperiksa.
          var label = teks;
          for (final x in g.item) {
            for (final d in [x.deskripsi, x.fasilitas, x.pengalaman, x.nama]) {
              if (d.isNotEmpty) label = label.replaceAll(d, '');
            }
          }
          final sisa = RegExp(r'\b(yang|untuk|tidak|belum|sudah|pesanan|bayar|masuk|keluar|daftar|lihat|semua|tanggal|jumlah|menunggu|lunas|simpan|hapus|ubah|tambah|pilih|akun|beranda|jelajah|kembali|bukti|isi|wajib|kata sandi|stok|kode)\b', caseSensitive: false).allMatches(label).map((m) => m[0]);
          expect(sisa, isEmpty, reason: s);
        }
        expect(teks, isNot(matches(RegExp(r'\bnull\b|NaN'))), reason: s);
        if (!gambar) return;
        await t.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await t.pumpAndSettle();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('gambar/${'${++n}'.padLeft(2, '0')}_$s.png'));
      }

      Future<void> kembali() async {
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }

      await foto('tamu');
      await tab(t, 3);
      await foto('akun_tamu');
      await ketuk(t, k('menu-masuk'));
      await foto('masuk');
      await kembali();
      await ketuk(t, k('menu-daftar'));
      await foto('daftar');
      await kembali();
      await masuk(t, g, 'wisatawan@demo.com');
      await foto('beranda');
      for (final j in Jenis.values) {
        g.bukaTab(1, jenis: j);
        await foto('jelajah_${j.name}');
        final x = g.semua(j).first;
        await ketuk(t, find.text(x.nama));
        await foto('detail_${j.name}');
        await t.ensureVisible(k('pesan'));
        await foto('pesan_${j.name}');
        await kembali();
      }
      g.bukaTab(0);
      await t.pumpAndSettle();
      await ketuk(t, find.text(tr('Sesuaikan', 'Customize')));
      await foto('rekomendasi');
      await kembali();
      await tab(t, 2);
      await foto('pesanan');
      final b = g.pesananku.firstWhere((p) => p.status == StatusPesanan.belum), lunas = g.pesananku.firstWhere((p) => p.status == StatusPesanan.lunas);
      await ketuk(t, k('tiket-${lunas.id}'));
      await foto('etiket');
      await kembali();
      await ketuk(t, k('bayar-${b.id}'));
      await foto('bayar');
      await ketuk(t, k('struk'));
      await foto('bayar_bukti');
      await kembali();
      for (final (e, r) in [('pemilik', 'wisata'), ('penginapan', 'penginapan'), ('guide', 'guide')]) {
        await masuk(t, g, '$e@demo.com');
        await foto('data_$r');
        await ketuk(t, k('ubah-${g.dataku.first.id}'));
        await foto('ubah_$r');
        await t.ensureVisible(k('simpan'));
        await foto('ubah_${r}_bawah');
        await kembali();
        await tab(t, 1);
        await foto('masuk_$r');
      }
      await masuk(t, g, 'admin@demo.com');
      await foto('admin');
      await tab(t, 1);
      await foto('admin_konfirmasi');
      await ketuk(t, k('tolak-${g.pesanan.lastWhere((p) => p.status == StatusPesanan.tunggu).id}'));
      await foto('admin_tolak');
      await kembali();
      await tab(t, 2);
      await foto('admin_akun');
      await ketuk(t, find.textContaining(tr('Tanpa pemilik', 'Unassigned')));
      await foto('admin_pemilik');
      await tab(t, 3);
      await foto('akun_admin');
    });
  }

  testWidgets('area sentuh cukup besar dan kontras teks terbaca', (t) async {
    final g = await mulai(t);
    final s = t.ensureSemantics();
    await masuk(t, g, 'wisatawan@demo.com');
    for (var i = 0; i < 4; i++) {
      await tab(t, i);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    }
    s.dispose();
  });
}
