# Laravel Backend

Bagian ini berisi source code backend yang dibangun menggunakan Laravel.

## Langkah-langkah Menjalankan Aplikasi

1. Clone repository ini dan masuk ke folder `ta-laravel-backend`.
2. Install semua dependencies menggunakan Composer:
   ```bash
   composer install
   ```
3. Buat file environment dengan menyalin `.env.example`:
   ```bash
   cp .env.example .env
   ```
4. Sesuaikan konfigurasi pada file `.env`, terutama bagian koneksi database (`DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`, dll).
5. Generate application key:
   ```bash
   php artisan key:generate
   ```
6. Jalankan migrasi dan seeder jika ada untuk membangun skema database (pastikan DBMS MySQL sudah berjalan):
   ```bash
   php artisan migrate --seed
   ```
7. Jalankan server lokal:
   ```bash
   php artisan serve
   ```
   Aplikasi backend biasanya akan dapat diakses melalui `http://localhost:8000` atau `http://127.0.0.1:8000`.

**Catatan Integrasi Frontend**:
Saat menghubungkan frontend (Flutter), pastikan URL yang mengarah ke API Laravel ini sudah benar (tergantung dari perangkat yang digunakan, misalnya `localhost` untuk web dan iOS, `ngrok` untuk public URL, serta sesuaikan untuk target platform lainnya (misalnya IP lokal emulator Android `10.0.2.2`).
