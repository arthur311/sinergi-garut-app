import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'inti/bahasa.dart';
import 'inti/gudang.dart';
import 'inti/model.dart';
import 'inti/tema.dart';
import 'layar/admin.dart';
import 'layar/akun.dart';
import 'layar/jelajah.dart';
import 'layar/pengelola.dart';
import 'layar/pesanan.dart';

class Aplikasi extends StatelessWidget {
  const Aplikasi(this.gudang, {super.key});
  final Gudang gudang;
  @override
  Widget build(BuildContext context) => Lingkup(
        gudang: gudang,
        child: Builder(builder: (context) {
          Lingkup.of(context);
          return MaterialApp(
            title: 'Sinergi Garut',
            debugShowCheckedModeBanner: false,
            theme: temaApp(),
            locale: Locale(Bahasa.en ? 'en' : 'id'),
            supportedLocales: const [Locale('id'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const Kerangka(),
          );
        }),
      );
}

typedef _Tab = (IconData, String, Widget, int);

/// Halaman utama dengan navigasi bawah sesuai peran.
class Kerangka extends StatefulWidget {
  const Kerangka({super.key});
  @override
  State<Kerangka> createState() => _KerangkaState();
}

class _KerangkaState extends State<Kerangka> with WidgetsBindingObserver {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _t = Timer.periodic(const Duration(seconds: 30), (_) => _segarkan());
  }

  void _segarkan() {
    if (!mounted) return;
    Lingkup.baca(context).periksaWaktu();
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _segarkan();
  }

  @override
  void dispose() {
    _t?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  List<_Tab> _tab(Gudang g) => switch (g.peran) {
        Peran.admin => [
            (Icons.dashboard_outlined, tr('Ringkasan', 'Overview'), const HalamanRingkasan(), 0),
            (Icons.receipt_long_outlined, tr('Konfirmasi', 'Confirm'), const HalamanKonfirmasi(), g.jumlahStatus(StatusPesanan.tunggu)),
            (Icons.groups_outlined, tr('Pengelola', 'Managers'), const HalamanPengelola(), g.akun.where((a) => a.status == StatusAkun.menunggu).length),
            (Icons.person_outline, tr('Akun', 'Account'), const HalamanAkun(), 0),
          ],
        Peran.pemilikWisata || Peran.pemilikPenginapan || Peran.tourGuide => [
            (Icons.inventory_2_outlined, tr('Data saya', 'My data'), const HalamanData(), 0),
            (Icons.receipt_long_outlined, tr('Pesanan', 'Bookings'), const HalamanMasukan(), 0),
            (Icons.person_outline, tr('Akun', 'Account'), const HalamanAkun(), 0),
          ],
        _ => [
            (Icons.home_outlined, tr('Beranda', 'Home'), const HalamanBeranda(), 0),
            (Icons.map_outlined, tr('Jelajah', 'Explore'), const HalamanJelajah(), 0),
            (Icons.receipt_long_outlined, tr('Pesanan', 'Bookings'), const HalamanPesanan(), 0),
            (Icons.person_outline, tr('Akun', 'Account'), const HalamanAkun(), 0),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final g = Lingkup.of(context), t = _tab(g), i = g.tab.clamp(0, t.length - 1);
    return PopScope(
      canPop: i == 0,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) g.bukaTab(0);
      },
      child: Scaffold(
        body: KeyedSubtree(key: ValueKey('${g.aku?.id}-$i'), child: t[i].$3),
        bottomNavigationBar: NavigationBar(
          selectedIndex: i,
          onDestinationSelected: g.bukaTab,
          destinations: [for (final (ikon, nama, _, n) in t) NavigationDestination(icon: Badge(isLabelVisible: n > 0, label: Text('$n'), child: Icon(ikon)), label: nama)],
        ),
      ),
    );
  }
}
