# Project Tugas Akhir

Ini adalah repository utama untuk Project Tugas Akhir yang terdiri dari dua bagian:
1. **Backend**: Menggunakan framework Laravel.
2. **Frontend**: Menggunakan framework Flutter (Mendukung Web, iOS, dll).

## Panduan Menjalankan Aplikasi

Berikut adalah panduan singkat untuk menjalankan kedua aplikasi. Untuk detail lebih lanjut, silakan lihat `README.md` di masing-masing folder.

### 1. Menjalankan Laravel Backend
1. Masuk ke folder backend: `cd ta-laravel-backend`
2. Pastikan dependencies sudah terinstall: `composer install`
3. Salin `.env.example` ke `.env` dan sesuaikan konfigurasi database.
4. Generate application key: `php artisan key:generate`
5. Jalankan migrasi database: `php artisan migrate --seed` (pastikan DBMS MySQL sudah berjalan)
6. Jalankan server: `php artisan serve` (Biasanya berjalan di `http://localhost:8000`)

### 2. Menjalankan Flutter Frontend
1. Masuk ke folder frontend: `cd ta_flutter_frontend`
2. Dapatkan dependencies: `flutter pub get`
3. **Catatan Penting Konfigurasi BaseUrl**: Ubah `baseUrl` di kode aplikasi Anda tergantung platform yang dituju. Gunakan `localhost` untuk target Web dan iOS, `ngrok` untuk public URL, serta sesuaikan untuk target platform lainnya (misalnya IP lokal emulator Android `10.0.2.2`).
4. **Menjalankan versi Web**:
   Untuk menjalankan aplikasi Flutter versi web, **wajib** menggunakan port 8080. Gunakan perintah berikut:
   ```bash
   flutter run -d chrome --web-port=8080
   ```
5. **Menjalankan versi platform lain (iOS/Android)**:
   ```bash
   flutter run
   ```

## Akun Uji Coba (Dari Seeder)

Berikut adalah daftar akun yang dapat digunakan untuk login setelah Anda menjalankan `php artisan migrate --seed`:

**Semua akun menggunakan password yang sama:** `password`

### Admin Pemerintah
- Email: `sudo@mail.com`

### Admin SPPG
- Email: `sppg1@mail.com` (SPPG Tinambung 1)
- Email: `sppg2@mail.com` (SPPG Tinambung 2)

### Admin Sekolah
- Email: `sd1@mail.com` (SD 1 Tinambung)
- Email: `sd2@mail.com` (SD 2 Tinambung)
- Email: `sd3@mail.com` (SD 3 Tinambung)
- Email: `smp1@mail.com` (SMP 1 Tinambung)
- Email: `smp2@mail.com` (SMP 2 Tinambung)
- Email: `sma1@mail.com` (SMA 1 Tinambung)
- Email: `mts1@mail.com` (Admin MTs 1 - Test Data)
