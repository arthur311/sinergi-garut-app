import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../inti/bahasa.dart';
import '../inti/gudang.dart';
import '../inti/model.dart';
import '../inti/tema.dart';
import 'akun.dart';
import 'umum.dart';

String namaMetode(String m) => m == 'Transfer Bank' ? tr('Transfer Bank', 'Bank transfer') : m;

String _sisa(Gudang g, Pesanan p) {
  final d = g.sisaWaktu(p);
  return tr('${d.inHours} jam ${d.inMinutes % 60} menit', '${d.inHours} h ${d.inMinutes % 60} min');
}

class HalamanPesanan extends StatefulWidget {
  const HalamanPesanan({super.key});
  @override
  State<HalamanPesanan> createState() => _HalamanPesananState();
}

class _HalamanPesananState extends State<HalamanPesanan> {
  String _s = 'semua';
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), semua = g.pesananku, d = semua.where((p) => _s == 'semua' || p.status.name == _s).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('Pesanan saya', 'My bookings'))),
      body: g.aku == null
          ? Kosong(Icons.lock_outline, tr('Masuk untuk melihat pesanan', 'Sign in to see bookings'), tr('Pesanan, pembayaran, dan e-tiket Anda ada di sini.', 'Your bookings, payments and e-tickets are here.'), aksi: FilledButton(onPressed: () => buka(context, const HalamanMasuk()), child: Text(tr('Masuk', 'Sign in'))))
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Kapsul(pilihan: [('semua', tr('Semua', 'All')), for (final s in StatusPesanan.values) (s.name, s.nama)], nilai: _s, onPilih: (k) => setState(() => _s = k)),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 20), children: [
                  if (d.isEmpty)
                    semua.isEmpty
                        ? Kosong(Icons.receipt_long_outlined, tr('Belum ada pesanan', 'No bookings yet'), tr('Pesan tiket, penginapan, atau pemandu.', 'Book a ticket, lodging or a guide.'), aksi: FilledButton(onPressed: () => g.bukaTab(1), child: Text(tr('Mulai jelajah', 'Start exploring'))))
                        : Kosong(Icons.receipt_long_outlined, tr('Tidak ada pesanan di sini', 'No bookings here'), tr('Pilih status lain.', 'Choose another status.')),
                  for (final p in d) Padding(padding: const EdgeInsets.only(bottom: 12), child: _Kartu(p)),
                ]),
              ),
            ]),
    );
  }
}

/// Bagian atas kartu pesanan, dipakai juga oleh admin dan pengelola.
class KepalaPesanan extends StatelessWidget {
  const KepalaPesanan(this.p, {super.key, this.judul});
  final Pesanan p;
  final String? judul;
  @override
  Widget build(BuildContext context) => Wrap(alignment: WrapAlignment.spaceBetween, spacing: 10, runSpacing: 6, children: [Text(judul ?? p.nama, style: tebal), Lencana.pesanan(p.status)]);
}

class _Kartu extends StatelessWidget {
  const _Kartu(this.p);
  final Pesanan p;
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context);
    return Kartu(
      key: Key('pesanan-${p.id}'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        KepalaPesanan(p),
        Baris(ikonJenis(p.jenis), p.jenis.nama),
        Baris(Icons.calendar_today_outlined, p.rincian),
        if (p.status == StatusPesanan.belum) Baris(Icons.schedule, '${tr('Bayar dalam', 'Pay within')} ${_sisa(g, p)}'),
        if (p.alasan.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Kotak(p.alasan, judul: tr('Bukti ditolak', 'Proof rejected'), nada: Nada.galat)),
        const SizedBox(height: 8),
        Text(rupiah(p.total), style: uang),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => buka(context, HalamanRinci(p.id)), child: Text(tr('Lihat detail', 'View details'), textAlign: TextAlign.center))),
          if (p.status == StatusPesanan.belum) ...[const SizedBox(width: 10), Expanded(child: FilledButton(key: Key('bayar-${p.id}'), onPressed: () => buka(context, HalamanBayar(p.id)), child: Text(tr('Bayar sekarang', 'Pay now'), textAlign: TextAlign.center)))],
          if (p.status == StatusPesanan.lunas) ...[const SizedBox(width: 10), Expanded(child: FilledButton(key: Key('tiket-${p.id}'), onPressed: () => buka(context, HalamanTiket(p.id)), child: Text(p.jenis == Jenis.wisata ? tr('E-tiket', 'E-ticket') : tr('Bukti booking', 'Booking proof'), textAlign: TextAlign.center)))],
        ]),
      ]),
    );
  }
}

Pesanan? _milikku(Gudang g, int id) {
  final p = g.lihat(id);
  return p != null && p.akunId == g.aku?.id ? p : null;
}

Future<void> _batalkan(BuildContext c, Gudang g, Pesanan p) async {
  if (!await tanya(c, tr('Batalkan pesanan?', 'Cancel this booking?'), '${p.nama}, ${p.rincian}', tr('Ya, batalkan', 'Yes, cancel')) || !c.mounted) return;
  if (g.batalkan(p)) {
    kilat(c, tr('Pesanan dibatalkan.', 'Booking cancelled.'));
    Navigator.of(c).popUntil((r) => r.isFirst);
  }
}

class HalamanRinci extends StatelessWidget {
  const HalamanRinci(this.id, {super.key});
  final int id;
  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), p = _milikku(g, id);
    if (p == null) return const TidakAda();
    const j = SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Detail pesanan', 'Booking details'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Kartu(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            KepalaPesanan(p),
            Baris(ikonJenis(p.jenis), p.jenis.nama),
            const SizedBox(height: 8),
            KunciIsi(tr('Kode pesanan', 'Booking code'), p.kode),
            for (final (k, v) in p.isi) KunciIsi(k, v),
            if (p.metode.isNotEmpty) KunciIsi(tr('Metode', 'Method'), namaMetode(p.metode)),
            KunciIsi('Total', rupiah(p.total)),
          ]),
        ),
        if (p.alasan.isNotEmpty) ...[j, Kotak(p.alasan, judul: tr('Bukti ditolak', 'Proof rejected'), nada: Nada.galat)],
        if (p.status == StatusPesanan.tunggu) ...[j, Kotak(tr('Bukti sudah dikirim. Admin akan memeriksanya.', 'Proof sent. An admin will review it.'), nada: Nada.awas)],
        if (p.status == StatusPesanan.batal) ...[j, Kotak(p.waktuHabis ? tr('Dibatalkan otomatis karena tidak dibayar dalam 24 jam.', 'Cancelled automatically because it was not paid within 24 hours.') : tr('Anda membatalkan pesanan ini.', 'You cancelled this booking.'))],
        if (p.bukti.isNotEmpty) ...[j, OutlinedButton.icon(onPressed: () => buka(context, HalamanFoto(p.bukti)), icon: const Icon(Icons.image_outlined), label: Text(tr('Lihat bukti pembayaran', 'View payment proof')))],
        if (p.status == StatusPesanan.belum) ...[
          j,
          FilledButton(onPressed: () => buka(context, HalamanBayar(p.id)), child: Text(tr('Bayar sekarang', 'Pay now'))),
          j,
          OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: merah, side: const BorderSide(color: merah, width: 1.5)), onPressed: () => _batalkan(context, g, p), child: Text(tr('Batalkan pesanan', 'Cancel booking'))),
        ],
        if (p.status == StatusPesanan.lunas) ...[j, FilledButton(onPressed: () => buka(context, HalamanTiket(p.id)), child: Text(p.jenis == Jenis.wisata ? tr('Buka e-tiket', 'Open e-ticket') : tr('Buka bukti booking', 'Open booking proof')))],
      ]),
    );
  }
}

class HalamanBayar extends StatefulWidget {
  const HalamanBayar(this.id, {super.key});
  final int id;
  @override
  State<HalamanBayar> createState() => _HalamanBayarState();
}

class _HalamanBayarState extends State<HalamanBayar> {
  String _foto = '', _metode = 'Transfer Bank';
  String? _galat;

  void _kirim(Gudang g, Pesanan p) {
    if (_foto.isEmpty) return setState(() => _galat = tr('Pilih foto bukti pembayaran dulu.', 'Choose a payment proof photo first.'));
    final ok = g.kirimBukti(p, _foto, _metode);
    kilat(context, ok ? tr('Bukti terkirim. Menunggu konfirmasi admin.', 'Proof sent. Awaiting admin confirmation.') : tr('Pesanan ini tidak bisa dibayar lagi.', 'This booking can no longer be paid.'));
    Navigator.of(context).popUntil((r) => r.isFirst);
    g.bukaTab(2);
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), p = _milikku(g, widget.id);
    if (p == null) return const TidakAda();
    if (p.status != StatusPesanan.belum) return HalamanRinci(p.id);
    const j = SizedBox(height: 14);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Pembayaran', 'Payment'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (p.alasan.isNotEmpty) ...[Kotak('${p.alasan}\n${tr('Unggah bukti baru di bawah.', 'Upload a new proof below.')}', judul: tr('Bukti sebelumnya ditolak', 'Your previous proof was rejected'), nada: Nada.galat), j],
        Kartu(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p.nama, style: tebal), Baris(ikonJenis(p.jenis), p.rincian), Baris(Icons.schedule, '${tr('Sisa waktu bayar', 'Time left to pay')}: ${_sisa(g, p)}')])),
        j,
        TotalHarga(label: tr('Total pembayaran', 'Total payment'), nilai: p.total),
        j,
        LabelIsian(tr('Metode pembayaran', 'Payment method')),
        DropdownButtonFormField<String>(
          initialValue: _metode,
          isExpanded: true,
          items: [for (final m in const ['Transfer Bank', 'E-Wallet']) DropdownMenuItem(value: m, child: Text(namaMetode(m)))],
          onChanged: (m) => _metode = m ?? _metode,
        ),
        j,
        Kotak(tr('BCA 1234567890\na.n. Sinergi Pariwisata Garut', 'BCA 1234567890\nAccount name: Sinergi Pariwisata Garut'), judul: tr('Rekening tujuan', 'Destination account')),
        j,
        Kotak(tr('Nomor rekening ini hanya contoh. Jangan transfer.', 'This account number is only a sample. Do not transfer.'), nada: Nada.awas),
        j,
        LabelIsian(tr('Bukti pembayaran', 'Payment proof')),
        PilihFoto(
          foto: _foto,
          galat: _galat,
          onUbah: (f) => setState(() {
            _foto = f;
            _galat = null;
          }),
        ),
        if (_foto.isEmpty) ...[
          const SizedBox(height: 10),
          OutlinedButton(
              key: const Key('struk'),
              onPressed: () => setState(() {
                    _foto = strukContoh;
                    _galat = null;
                  }),
              child: Text(tr('Pakai struk contoh', 'Use sample receipt'))),
        ],
        j,
        FilledButton(key: const Key('kirim'), onPressed: () => _kirim(g, p), child: Text(tr('Kirim bukti pembayaran', 'Send payment proof'))),
        const SizedBox(height: 10),
        OutlinedButton(key: const Key('batalkan'), style: OutlinedButton.styleFrom(foregroundColor: merah, side: const BorderSide(color: merah, width: 1.5)), onPressed: () => _batalkan(context, g, p), child: Text(tr('Batalkan pesanan', 'Cancel booking'))),
      ]),
    );
  }
}

class HalamanFoto extends StatelessWidget {
  const HalamanFoto(this.foto, {super.key});
  final String foto;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0C130E),
        appBar: AppBar(title: Text(tr('Bukti pembayaran', 'Payment proof'))),
        body: SafeArea(child: InteractiveViewer(maxScale: 5, child: Center(child: Gambar(foto, fit: BoxFit.contain)))),
      );
}

String judulTiket(Pesanan p) => switch (p.jenis) { Jenis.wisata => tr('Tiket masuk', 'Entry ticket'), Jenis.penginapan => tr('Bukti booking penginapan', 'Lodging booking proof'), Jenis.guide => tr('Bukti booking tour guide', 'Tour guide booking proof') };

/// Membuat PDF e-tiket atau bukti booking.
Future<Uint8List> buatPdf(Pesanan p, String pemesan) async {
  // Huruf bawaan PDF hanya mengenal Latin-1; huruf lain diganti tanda tanya.
  String a(String s) => String.fromCharCodes(s.runes.map((r) => r < 256 ? r : 63));
  final d = pw.Document(title: p.kode);
  const h = PdfColor.fromInt(0xFF005A2D);
  d.addPage(pw.Page(
    pageFormat: PdfPageFormat.a5,
    build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
      pw.Container(
        color: h,
        padding: const pw.EdgeInsets.all(18),
        child: pw.Column(children: [pw.Text(a(judulTiket(p)), style: const pw.TextStyle(color: PdfColors.white)), pw.SizedBox(height: 4), pw.Text(a(p.nama), textAlign: pw.TextAlign.center, style: pw.TextStyle(color: PdfColors.white, fontSize: 20, fontWeight: pw.FontWeight.bold))]),
      ),
      pw.SizedBox(height: 18),
      pw.Center(child: pw.Text(p.kode, style: pw.TextStyle(fontSize: 24, letterSpacing: 2, fontWeight: pw.FontWeight.bold))),
      pw.Center(child: pw.Text(a(p.status.nama), style: const pw.TextStyle(color: h))),
      pw.SizedBox(height: 14),
      for (final (k, v) in [(tr('Nama pemesan', 'Booked by'), pemesan), ...p.isi, (tr('Total bayar', 'Total paid'), rupiah(p.total))])
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 7),
          decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
          child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [pw.Expanded(child: pw.Text(a(k), style: const pw.TextStyle(color: PdfColors.grey700))), pw.Expanded(child: pw.Text(a(v), textAlign: pw.TextAlign.right))]),
        ),
      pw.Spacer(),
      pw.Text(tr('Dibuat oleh aplikasi uji coba. Tidak berlaku sebagai tiket resmi.', 'Made by a trial app. Not valid as an official ticket.'), textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
    ]),
  ));
  return d.save();
}

class HalamanTiket extends StatelessWidget {
  const HalamanTiket(this.id, {super.key});
  final int id;

  Future<void> _pdf(BuildContext c, Pesanan p, String nama, bool bagi) async {
    try {
      final b = await buatPdf(p, nama);
      if (bagi) {
        await Printing.sharePdf(bytes: b, filename: '${p.kode}.pdf');
      } else {
        await Printing.layoutPdf(onLayout: (_) => b, name: p.kode);
      }
    } catch (_) {
      if (c.mounted) kilat(c, tr('PDF tidak bisa dibuat di HP ini.', 'The PDF could not be created on this phone.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), p = _milikku(g, id);
    if (p == null || p.status != StatusPesanan.lunas) return const TidakAda();
    final nama = g.aku!.nama;
    return Scaffold(
      appBar: AppBar(title: Text(p.jenis == Jenis.wisata ? tr('E-tiket', 'E-ticket') : tr('Bukti booking', 'Booking proof'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Kartu(
          isi: EdgeInsets.zero,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              color: hijau,
              padding: const EdgeInsets.all(20),
              child: Column(children: [Text(judulTiket(p), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13)), Text(p.nama, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800))]),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                Text(tr('Kode', 'Code'), style: redup),
                FittedBox(child: Text(p.kode, key: const Key('kode'), style: const TextStyle(fontSize: 26, letterSpacing: 2, fontWeight: FontWeight.w800))),
                const SizedBox(height: 8),
                Lencana.pesanan(p.status),
                const SizedBox(height: 14),
                KunciIsi(tr('Nama pemesan', 'Booked by'), nama),
                for (final (k, v) in p.isi) KunciIsi(k, v),
                KunciIsi(tr('Total bayar', 'Total paid'), rupiah(p.total)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(key: const Key('pdf'), onPressed: () => _pdf(context, p, nama, false), icon: const Icon(Icons.picture_as_pdf_outlined), label: Text(tr('Simpan PDF', 'Save PDF'))),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: () => _pdf(context, p, nama, true), icon: const Icon(Icons.share_outlined), label: Text(tr('Bagikan', 'Share'))),
      ]),
    );
  }
}
