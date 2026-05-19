<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\School;
use App\Models\ForecastConfig;
use App\Services\ForecastingService;
use Illuminate\Http\Request;

class ForecastingController extends Controller
{
    public function getBySchool(Request $request)
    {
        $user = $request->user();

        $config = ForecastConfig::where('id', 1)->first();
        $value = $config->value;
        $buffer = $config->buffer_percentage;

        $first_attendances = Attendance::where('school_id', $user->school_id)->orderBy('tanggal', 'desc')->limit($value)->get();
        $first_forecast = app(ForecastingService::class)->getH1Forecast($user->school);

        $second_forecast = app(ForecastingService::class)->calculateH2Forecast($user->school, $first_forecast);

        return response()->json([
            'config' => [
                'value' => $value,
                'buffer' => $buffer,
            ],
            'attendances' => $first_attendances,
            'forecast' => [
                'first' => $first_forecast,
                'second' => $second_forecast,
            ],
        ]);
    }

    public function getBySppg(Request $request)
    {
        $user = $request->user();

        $config = ForecastConfig::where('id', 1)->first();
        $value = $config->value;
        $buffer = $config->buffer_percentage;

        $schools = School::where('sppg_id', $user->sppg_id)->get();

        $results = [];
        $total_first_forecast = 0;
        $total_second_forecast = 0;
        $total_attendances_per_day = [];

        foreach ($schools as $school) {
            $first_attendances = Attendance::where('school_id', $school->id)->orderBy('tanggal', 'desc')->limit($value)->get();
            $first_forecast = app(ForecastingService::class)->getH1Forecast($school);

            $second_forecast = app(ForecastingService::class)->calculateH2Forecast($school, $first_forecast);

            $total_first_forecast += $first_forecast;
            $total_second_forecast += $second_forecast;

            foreach ($first_attendances as $attendance) {
                $date = date('Y-m-d', strtotime($attendance->tanggal));
                if (!isset($total_attendances_per_day[$date])) {
                    $total_attendances_per_day[$date] = 0;
                }
                $total_attendances_per_day[$date] += $attendance->jumlah_hadir;
            }

            $results[] = [
                'school' => $school,
                'attendances' => $first_attendances,
                'forecast' => [
                    'first' => $first_forecast,
                    'second' => $second_forecast,
                ],
            ];
        }

        krsort($total_attendances_per_day);
        
        $formatted_attendances_per_day = [];
        foreach ($total_attendances_per_day as $date => $total) {
            $formatted_attendances_per_day[] = [
                'tanggal' => $date,
                'total_hadir' => $total,
            ];
        }

        return response()->json([
            'config' => [
                'value' => $value,
                'buffer' => $buffer,
            ],
            'summary' => [
                'total_first_forecast' => $total_first_forecast,
                'total_second_forecast' => $total_second_forecast,
                'total_attendances_per_day' => $formatted_attendances_per_day,
            ],
            'results' => $results,
        ]);
    }

}
