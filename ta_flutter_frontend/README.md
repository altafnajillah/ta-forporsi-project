# Flutter Frontend

Bagian ini berisi source code aplikasi klien (mobile/web) yang dibangun menggunakan Flutter.

## Langkah-langkah Menjalankan Aplikasi

1. Masuk ke folder `ta_flutter_frontend`.
2. Pastikan Flutter SDK sudah terpasang dengan benar di sistem Anda.
3. Unduh semua dependencies:
   ```bash
   flutter pub get
   ```

### Konfigurasi BaseUrl (Penting)
Sebelum menjalankan aplikasi, Anda harus mengubah konfigurasi `baseUrl` untuk API backend tergantung pada platform yang akan Anda jalankan:
- Gunakan `localhost` atau `127.0.0.1` jika Anda menjalankan aplikasi di **Web** atau emulator **iOS**.
- Gunakan IP khusus emulator atau IP lokal jaringan Wi-Fi Anda jika menjalankan di emulator Android (biasanya `10.0.2.2`) atau perangkat fisik.
- Untuk public acces, gunakan `ngrok`.

### Menjalankan Aplikasi

#### 1. Versi Web
Untuk menjalankan aplikasi Flutter versi web, **wajib menggunakan port 8080**. Jalankan perintah berikut di terminal:
```bash
flutter run -d chrome --web-port=8080
```

#### 2. Versi Mobile (Android / iOS)
Pilih device/emulator yang tersedia lalu jalankan:
```bash
flutter run
```
