import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'inti/gudang.dart';

class _DiHp implements Penyimpan {
  _DiHp(this._p);
  final SharedPreferences _p;
  @override
  Future<String?> baca() async => _p.getString('data');
  @override
  Future<void> tulis(String isi) => _p.setString('data', isi);
}

/// Foto diperkecil oleh pemilih foto, lalu disalin supaya tidak ikut terhapus dari cache.
Future<String?> _ambilFoto() async {
  final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1280, maxHeight: 1280, imageQuality: 80);
  if (x == null) return null;
  final d = Directory('${(await getApplicationDocumentsDirectory()).path}/foto');
  await d.create(recursive: true);
  final tujuan = '${d.path}/${DateTime.now().microsecondsSinceEpoch}.jpg';
  await File(x.path).copy(tujuan);
  return tujuan;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final g = Gudang(penyimpan: _DiHp(await SharedPreferences.getInstance()), ambilFoto: _ambilFoto);
  await g.muat();
  runApp(Aplikasi(g));
}
