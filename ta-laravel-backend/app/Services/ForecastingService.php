<?php

namespace App\Services;

use App\Models\ForecastConfig;
use App\Models\ForecastingResult;
use App\Models\Attendance;
use App\Models\School;
use Carbon\Carbon;

class ForecastingService
{
    /**
     * Menghitung nilai peramalan menggunakan metode Moving Average + Buffer
     */
    public function calculateMovingAverage($attendances, $buffer, $total_students)
    {
        if ($attendances->isEmpty()) {
            return 0;
        }

        $average_attendance = ($attendances->avg('jumlah_hadir'));
        $buffer_value = $average_attendance * $buffer / 100;
        $forecast = round($average_attendance + $buffer_value);

        if ($total_students < $forecast) {
            $forecast = $total_students;
        }

        return $forecast;
    }

    /**
     * Mendapatkan H+1 (Diambil dari DB jika ada, atau dihitung otomatis sebagai fallback)
     */
    public function getH1Forecast(School $school, $date = null)
    {
        $date = $date ?? Carbon::today('Asia/Makassar')->format('Y-m-d');
        
        $result = ForecastingResult::where('school_id', $school->id)
            ->where('tanggal_prediksi', $date)
            ->first();

        if ($result) {
            return (int) $result->nilai_prediksi;
        }

        // Fallback jika peramalan belum disimpan (misal: cron belum jalan)
        $config = ForecastConfig::first();
        if (!$config) return 0;

        $attendances = Attendance::where('school_id', $school->id)
            ->orderBy('tanggal', 'desc')
            ->limit($config->value)
            ->get();
        
        return $this->calculateMovingAverage($attendances, $config->buffer_percentage, $school->jumlah_siswa_total);
    }

    /**
     * Menghitung dan menyimpan H+1 ke database (digunakan setelah data kehadiran dimasukkan)
     */
    public function generateAndSaveForecast(School $school, $date)
    {
        $config = ForecastConfig::first();
        if (!$config) return 0;

        $attendances = Attendance::where('school_id', $school->id)
            ->orderBy('tanggal', 'desc')
            ->limit($config->value)
            ->get();
        
        $forecast = $this->calculateMovingAverage($attendances, $config->buffer_percentage, $school->jumlah_siswa_total);

        ForecastingResult::updateOrCreate(
            ['school_id' => $school->id, 'tanggal_prediksi' => Carbon::parse($date)->addDay()->format('Y-m-d')],
            ['nilai_prediksi' => $forecast]
        );

        return $forecast;
    }

    /**
     * Menghitung H+2 (Proyeksi perpanjangan, tidak disimpan di DB)
     */
    public function calculateH2Forecast(School $school, $h1_forecast)
    {
        $config = ForecastConfig::first();
        if (!$config) return 0;

        $attendances = Attendance::where('school_id', $school->id)
            ->orderBy('tanggal', 'desc')
            ->limit($config->value - 1)
            ->get();
        
        $attendances->prepend((object)['jumlah_hadir' => $h1_forecast]);

        return $this->calculateMovingAverage($attendances, $config->buffer_percentage, $school->jumlah_siswa_total);
    }
}
