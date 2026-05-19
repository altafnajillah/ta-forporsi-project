<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\School;
use App\Models\Attendance;
use App\Models\ForecastConfig;
use App\Models\ForecastingResult;
use App\Services\ForecastingService;

class CalculateDailyForecasting extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'forecasting:daily';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Calculate and save daily forecasting results for each school';

    /**
     * Execute the console command.
     */
    public function handle(ForecastingService $forecastingService)
    {
        $config = ForecastConfig::find(1);
        if (!$config) {
            $this->error('Forecast configuration not found.');
            return;
        }

        $value = $config->value;
        $buffer = $config->buffer_percentage;

        $schools = School::all();
        $date = now('Asia/Makassar')->format('Y-m-d');

        foreach ($schools as $school) {
            $first_attendances = Attendance::where('school_id', $school->id)
                ->orderBy('tanggal', 'desc')
                ->limit($value)
                ->get();

            if ($first_attendances->count() === 0) {
                continue; // Cannot forecast without attendance data
            }

            $forecast = $forecastingService->calculateMovingAverage($first_attendances, $buffer, $school->jumlah_siswa_total);

            ForecastingResult::updateOrCreate(
                ['school_id' => $school->id, 'tanggal_prediksi' => $date],
                ['nilai_prediksi' => $forecast]
            );
        }

        $this->info("Daily forecasting calculated successfully for $date.");
    }
}
