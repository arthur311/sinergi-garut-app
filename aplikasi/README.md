# Sinergi Garut (uji coba)

Aplikasi Flutter untuk mencoba alur Sinergi Pariwisata Garut. Tidak memakai server: semua data tersimpan di HP.

    flutter pub get
    flutter test
    flutter run

APK dibangun otomatis oleh GitHub Actions setiap ada perubahan di branch `flutter`
(tab Actions > pilih proses terbaru > Artifacts > `sinergi-garut-uji-apk`).

- `lib/inti/gudang.dart`: semua data dan aturan bisnis. Saat server sudah ada, bagian ini yang diganti dengan panggilan API.
- `lib/layar/`: layar per peran.
- `android/app/uji-coba.p12`: kunci tanda tangan khusus uji coba. Buat kunci baru yang dirahasiakan untuk rilis.
