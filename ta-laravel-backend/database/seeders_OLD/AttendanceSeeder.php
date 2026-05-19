<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Attendance;
use App\Models\ForecastConfig;
use App\Models\ForecastingResult;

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
        
        for ($i = 1; $i <= 4; $i++) {
            $school = \App\Models\School::find($i);
            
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
                
                $forecast = $this->calculateForecast($attendances, $config->buffer_percentage, $school->jumlah_siswa_total);
                
                ForecastingResult::create([
                    'school_id' => $i,
                    'tanggal_prediksi' => $currentDate->copy(), 
                    'nilai_prediksi' => $forecast,
                ]);
            }
        }
    }

    private function calculateForecast($attendances, $buffer, $total_students)
    {
        $average_attendance = ceil($attendances->avg('jumlah_hadir'));
        $buffer_value = ceil($average_attendance * $buffer / 100);
        $forecast = $average_attendance + $buffer_value;

        if ($total_students < $forecast) {
            $forecast = $total_students;
        }

        return $forecast;
    }
}
