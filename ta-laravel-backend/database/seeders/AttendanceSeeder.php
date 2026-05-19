<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Attendance;
use App\Models\ForecastConfig;
use App\Models\ForecastingResult;
use App\Services\ForecastingService;
use App\Models\School;
use Carbon\Carbon;

class AttendanceSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */

    // public function run(): void
    // {
    //     $config = ForecastConfig::where('id', 1)->first();
        
    //     for ($i = 1; $i <= 4; $i++) {
    //         $school = \App\Models\School::find($i);
            
    //         for ($d = 1; $d <= 10; $d++) {
    //             $currentDate = now('Asia/Makassar')->subDays(10 - $d); 
    //             $isToday = ($d === 10);
                
    //             if (!$isToday) {
    //                 Attendance::create([
    //                     'school_id' => $i,
    //                     'tanggal' => $currentDate,
    //                     'jumlah_hadir' => rand((int)($school->jumlah_siswa_total * 0.8), $school->jumlah_siswa_total),
    //                     'keterangan' => 'Harian',
    //                 ]);
    //             }

    //             if ($d < 3) {
    //                 continue;
    //             }

    //             $attendances = Attendance::where('school_id', $i)
    //                 ->where('tanggal', '<=', $currentDate) 
    //                 ->orderBy('tanggal', 'desc')
    //                 ->limit($config->value)
    //                 ->get();
                
    //             $forecast = $this->calculateForecast($attendances, $config->buffer_percentage, $school->jumlah_siswa_total);
                
    //             ForecastingResult::create([
    //                 'school_id' => $i,
    //                 'tanggal_prediksi' => $currentDate->copy(), 
    //                 'nilai_prediksi' => $forecast,
    //             ]);
    //         }
    //     }
    // }

public function run(): void
{
    $config = ForecastConfig::where('id', 1)->first();
    $service = new ForecastingService(); // Pastikan namespace service ini sudah di-import di atas kelas
    
    // 1. Kumpulkan 10 hari kerja terakhir (mengabaikan Sabtu dan Minggu)
    $validDates = [];
    $tempDate = now('Asia/Makassar');
    
    while (count($validDates) < 10) {
        if (!$tempDate->isWeekend()) {
            $validDates[] = $tempDate->copy();
        }
        $tempDate->subDay(); // Mundur 1 hari
    }
    
    // 2. Balikkan urutan array agar dimulai dari hari paling lampau ke hari ini
    $validDates = array_reverse($validDates);
    
    for ($i = 1; $i <= 6; $i++) {
        $school = School::find($i);

        // Skip if school_id is 7 (Test Data)
        if ($i === 7) {
            continue;   
        }
        
        // 3. Looping menggunakan array tanggal yang sudah divalidasi
        foreach ($validDates as $index => $currentDate) {
            // Index 9 adalah elemen ke-10 (mewakili $d = 10 / hari terakhir pada kode lama)
            $isLastDay = ($index === 9);
            
            if (!$isLastDay) {
                Attendance::create([
                    'school_id' => $i,
                    'tanggal' => $currentDate->format('Y-m-d'), // Simpan sebagai string format tanggal
                    'jumlah_hadir' => rand((int)($school->jumlah_siswa_total * 0.8), $school->jumlah_siswa_total),
                    'keterangan' => 'Harian',
                ]);
            }

            // Lewati 2 hari pertama untuk proses forecasting (sama dengan $d < 3)
            if ($index < 2) {
                continue;
            }

            $attendances = Attendance::where('school_id', $i)
                ->where('tanggal', '<=', $currentDate->format('Y-m-d')) 
                ->orderBy('tanggal', 'desc')
                ->limit($config->value)
                ->get();
            
            $forecast = $service->calculateMovingAverage($attendances, $config->buffer_percentage, $school->jumlah_siswa_total);
            
            ForecastingResult::create([
                'school_id' => $i,
                'tanggal_prediksi' => $currentDate->copy(), 
                'nilai_prediksi' => $forecast,
            ]);
        }
    }

    // ==========================================
    // SEEDING DATA TESTING (SCHOOL ID 7)
    // ==========================================
    
    $testData = [
        ['school_id' => 7, 'tanggal' => '2026-02-02', 'jumlah_hadir' => 571, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-03', 'jumlah_hadir' => 573, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-04', 'jumlah_hadir' => 583, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-05', 'jumlah_hadir' => 586, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-06', 'jumlah_hadir' => 599, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-09', 'jumlah_hadir' => 587, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-10', 'jumlah_hadir' => 571, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-11', 'jumlah_hadir' => 588, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-12', 'jumlah_hadir' => 576, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-13', 'jumlah_hadir' => 589, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-23', 'jumlah_hadir' => 588, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-24', 'jumlah_hadir' => 592, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-25', 'jumlah_hadir' => 598, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-26', 'jumlah_hadir' => 595, 'keterangan' => 'Harian'],
        ['school_id' => 7, 'tanggal' => '2026-02-27', 'jumlah_hadir' => 591, 'keterangan' => 'Harian'],
    ];

    $school7 = School::find(7);

    // Langkah 1: Masukkan 3 attendance awal
    for ($i = 0; $i < 3; $i++) {
        Attendance::create($testData[$i]);
    }

    // Langkah 2: Buat 1 forecasting awal (Prediksi untuk hari ke-4 / index 3)
    // Ambil data yang sudah masuk sesuai periode config (jika dibutuhkan limit)
    $attendances = Attendance::where('school_id', 7)->orderBy('tanggal', 'desc')->limit($config->value)->get();
    
    $forecast = $service->calculateMovingAverage($attendances, $config->buffer_percentage, $school7->jumlah_siswa_total);
    
    ForecastingResult::create([
        'school_id' => 7,
        'tanggal_prediksi' => Carbon::parse($testData[3]['tanggal']), 
        'nilai_prediksi' => $forecast,
    ]);

    // Langkah 3: Perulangan untuk sisa datanya
    // Mulai dari index 3 (data ke-4) sampai habis
    for ($i = 3; $i < count($testData); $i++) {
        
        // Tambah kehadiran 1 hari
        Attendance::create($testData[$i]);

        // Ambil kembali data terbaru setelah ditambahkan
        $attendances = Attendance::where('school_id', 7)->orderBy('tanggal', 'desc')->limit($config->value)->get();
        
        // Tentukan tanggal prediksi selanjutnya
        // Jika masih ada data berikutnya di array, gunakan tanggal tersebut.
        // Jika sudah di elemen terakhir, tambahkan 1 hari (atau 1 hari kerja).
        if (isset($testData[$i + 1])) {
            $nextDate = Carbon::parse($testData[$i + 1]['tanggal']);
        } else {
            $nextDate = Carbon::parse($testData[$i]['tanggal'])->addWeekday(); 
        }

        // Kalkulasi forecasting baru
        $forecast = $service->calculateMovingAverage($attendances, $config->buffer_percentage, $school7->jumlah_siswa_total);
        
        // Simpan hasil forecasting
        ForecastingResult::create([
            'school_id' => 7,
            'tanggal_prediksi' => $nextDate, 
            'nilai_prediksi' => $forecast,
        ]);
    }
}
}
