<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreForecastConfigRequest;
use App\Http\Requests\UpdateForecastConfigRequest;
use App\Http\Resources\AttendanceResource;
use App\Http\Resources\ForecastConfigResource;
use App\Http\Resources\ForecastingResultResource;
use App\Models\Attendance;
use App\Models\ForecastConfig;
use App\Services\ForecastConfigService;
use App\Services\ForecastingResultService;

class ForecastConfigController extends Controller
{
    protected $local;

    protected $forecastConfigService;

    protected $forecastingResultService;

    public function __construct(ForecastConfigService $forecastConfigService, ForecastingResultService $forecastingResultService)
    {
        $this->forecastConfigService = $forecastConfigService;
        $this->forecastingResultService = $forecastingResultService;
    }

    public function index()
    {
        $configs = $this->forecastConfigService->getAll();
        $results = $this->forecastingResultService->getAll();

        $attendances = Attendance::whereIn('school_id', $results->pluck('school_id'))
            ->whereIn('tanggal', $results->pluck('tanggal_prediksi'))
            ->get();

        $combinedResults = $results->map(function ($result) use ($attendances) {
            $attendance = $attendances->first(function ($att) use ($result) {
                return $att->school_id == $result->school_id && $att->tanggal == $result->tanggal_prediksi;
            });

            if ($attendance) {
                $data = (new ForecastingResultResource($result))->resolve();
                $data['attendance'] = (new AttendanceResource($attendance))->resolve();
                return $data;
            }

            return null;
        })->filter()->values();

        return response()->json([
            'success' => true,
            'message' => 'Data Konfigurasi Peramalan berhasil diambil',
            'config' => ForecastConfigResource::collection($configs)->response()->getData(true),
            'results' => [
                'data' => $combinedResults
            ],
        ]);
    }

    public function store(StoreForecastConfigRequest $request)
    {
        $config = $this->forecastConfigService->create($request->validated());

        return response()->json([
            'success' => true,
            'message' => 'Data Konfigurasi Peramalan berhasil dibuat',
            'data' => new ForecastConfigResource($config),
        ], 201);
    }

    public function show(ForecastConfig $forecast_config)
    {
        return response()->json([
            'success' => true,
            'message' => 'Detail Konfigurasi Peramalan',
            'data' => new ForecastConfigResource($forecast_config),
        ]);
    }

    public function update(UpdateForecastConfigRequest $request, ForecastConfig $forecast_config)
    {
        $forecast_config = $this->forecastConfigService->update($forecast_config, $request->validated());
        return response()->json([
            'success' => true,
            'message' => 'Data Konfigurasi Peramalan berhasil diperbarui',
            'data' => new ForecastConfigResource($forecast_config)
        ]);
    }

    public function destroy(ForecastConfig $forecast_config)
    {
        $this->forecastConfigService->delete($forecast_config);

        return response()->json([
            'success' => true,
            'message' => 'Data Konfigurasi Peramalan berhasil dihapus',
            'data' => null,
        ]);
    }
}
