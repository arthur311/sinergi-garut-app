import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinergi_garut/app.dart';
import 'package:sinergi_garut/inti/bahasa.dart';
import 'package:sinergi_garut/inti/gudang.dart';

class Memori implements Penyimpan {
  String? isi;
  @override
  Future<String?> baca() async => isi;
  @override
  Future<void> tulis(String s) async => isi = s;
}

const fotoUji = 'assets/foto/cipanas.jpg';

class Jam {
  DateTime kini = DateTime(2026, 12, 21, 10);
}

Future<(Gudang, Jam, Memori)> gudangBaru() async {
  Bahasa.en = false;
  final j = Jam(), m = Memori();
  final g = Gudang(penyimpan: m, jam: () => j.kini, ambilFoto: () async => fotoUji);
  await g.muat();
  return (g, j, m);
}

void ukuran(WidgetTester t, double l, double p, [double huruf = 1]) {
  // Ketukan yang tertutup elemen lain dianggap gagal, bukan sekadar peringatan.
  WidgetController.hitTestWarningShouldBeFatal = true;
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(l, p);
  t.platformDispatcher.textScaleFactorTestValue = huruf;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<Gudang> mulai(WidgetTester t, {double l = 393, double p = 851, double huruf = 1}) async {
  ukuran(t, l, p, huruf);
  final (g, _, _) = await gudangBaru();
  await t.pumpWidget(Aplikasi(g));
  await t.pumpAndSettle();
  return g;
}

Finder k(String s) => find.byKey(Key(s));

/// Ketuk setelah digulir sampai terlihat. Gagal bila tidak benar-benar bisa diketuk.
Future<void> ketuk(WidgetTester t, Finder f) async {
  await t.pump();
  if (f.evaluate().isEmpty) await t.scrollUntilVisible(f, 200, scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first);
  await t.ensureVisible(f.first);
  await t.pumpAndSettle();
  await t.tap(f.first);
  await t.pumpAndSettle();
}

Future<void> isi(WidgetTester t, String kunci, String teks) async {
  await t.ensureVisible(k('isi-$kunci'));
  await t.enterText(k('isi-$kunci'), teks);
  await t.pumpAndSettle();
}

Future<void> tab(WidgetTester t, int n) => ketuk(t, find.byType(NavigationDestination).at(n));

Future<void> masuk(WidgetTester t, Gudang g, String email) async {
  if (g.aku != null) {
    await ketuk(t, find.byType(NavigationDestination).last);
    await ketuk(t, k('keluar'));
  }
  await ketuk(t, find.byType(NavigationDestination).last);
  await ketuk(t, k('menu-masuk'));
  await ketuk(t, k('demo-$email'));
  await ketuk(t, k('masuk'));
  expect(g.aku?.email, email);
}
