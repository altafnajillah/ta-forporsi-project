<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\ForecastingResult;

class ForecastingResultSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        for ($i = 1; $i <= 4; $i++) {
            $school = \App\Models\School::find($i);
            for ($d = 0; $d <= 10; $d++) {
                ForecastingResult::create([
                    'school_id' => $i,
                    'tanggal_prediksi' => now()->subDays($d),
                    'nilai_prediksi' => rand($school->jumlah_siswa_total * 0.8 , $school->jumlah_siswa_total),
                ]);
            }
        }
    }
}
