import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Memakai huruf dan ikon asli supaya ukuran teks di pengujian sama seperti di HP.
Future<void> testExecutable(FutureOr<void> Function() main) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final akar = Platform.environment['FLUTTER_ROOT'];
  final d = '$akar/bin/cache/artifacts/material_fonts';
  Future<void> huruf(String nama, List<String> f) async {
    final l = FontLoader(nama);
    for (final x in f) {
      l.addFont(File('$d/$x').readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await l.load();
  }

  await huruf('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf']);
  await huruf('MaterialIcons', ['MaterialIcons-Regular.otf']);
  await main();
}
