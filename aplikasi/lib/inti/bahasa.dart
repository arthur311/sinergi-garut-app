/// Dua bahasa: Indonesia (bawaan) dan Inggris.
class Bahasa {
  static bool en = false;
}

String tr(String id, String en) => Bahasa.en ? en : id;

String rupiah(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${n < 0 ? '-' : ''}Rp$b';
}

const _bulan = [
  ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'],
  ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
];

/// '2026-12-21' menjadi '21 Des 2026'.
String tanggal(String iso) {
  if (iso.isEmpty) return '';
  final p = iso.split('-').map(int.parse).toList();
  return '${p[2]} ${_bulan[Bahasa.en ? 1 : 0][p[1] - 1]} ${p[0]}';
}

String isoTanggal(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dariIso(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

int selisihHari(String a, String b) => dariIso(b).difference(dariIso(a)).inDays;

String tambahHari(String iso, int n) => isoTanggal(dariIso(iso).add(Duration(days: n)));
