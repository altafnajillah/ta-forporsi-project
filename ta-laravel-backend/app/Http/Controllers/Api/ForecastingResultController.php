<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreForecastingResultRequest;
use App\Http\Requests\UpdateForecastingResultRequest;
use App\Http\Resources\ForecastingResultResource;
use App\Models\ForecastingResult;
use App\Services\ForecastingResultService;
use Illuminate\Http\Request;

class ForecastingResultController extends Controller
{
    protected $local;
    protected $forecastingResultService;

    public function __construct(ForecastingResultService $forecastingResultService)
    {
        $this->forecastingResultService = $forecastingResultService;
    }

    public function index()
    {
        $results = $this->forecastingResultService->getAll();
        return response()->json([
            'success' => true,
            'message' => 'Data Hasil Peramalan berhasil diambil',
            'data' => ForecastingResultResource::collection($results)->response()->getData(true)
        ]);
    }

    public function store(StoreForecastingResultRequest $request)
    {
        $result = $this->forecastingResultService->create($request->validated());
        return response()->json([
            'success' => true,
            'message' => 'Data Hasil Peramalan berhasil dibuat',
            'data' => new ForecastingResultResource($result)
        ], 201);
    }

    public function show(Request $request, ForecastingResult $forecasting_result)
    {
        $forecasting_result->load('school');

        if ($request->user()->role === 'admin_sekolah') {
            if ($request->user()->school_id !== $forecasting_result->school_id) {
                return response()->json([
                    'success' => false,
                    'message' => 'Anda tidak memiliki akses untuk melihat data ini',
                    'data' => null
                ], 403);
            }
        }

        if ($request->user()->role === 'admin_sppg') {
            if ($request->user()->sppg_id !== $forecasting_result->sppg_id) {
                return response()->json([
                    'success' => false,
                    'message' => 'Anda tidak memiliki akses untuk melihat data ini',
                    'data' => null
                ], 403);
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail Hasil Peramalan',
            'data' => new ForecastingResultResource($forecasting_result)
        ]);
    }

    public function update(UpdateForecastingResultRequest $request, ForecastingResult $forecasting_result)
    {
        $forecasting_result = $this->forecastingResultService->update($forecasting_result, $request->validated());
        return response()->json([
            'success' => true,
            'message' => 'Data Hasil Peramalan berhasil diperbarui',
            'data' => new ForecastingResultResource($forecasting_result)
        ]);
    }

    public function destroy(ForecastingResult $forecasting_result)
    {
        $this->forecastingResultService->delete($forecasting_result);
        return response()->json([
            'success' => true,
            'message' => 'Data Hasil Peramalan berhasil dihapus',
            'data' => null
        ]);
    }

    public function getBySchool(Request $request)
    {
        $user = $request->user(); // atau auth()->user()

        $results = $this->forecastingResultService->getBySchool($user);

        return response()->json([
            'success' => true,
            'message' => 'Data Hasil Peramalan berdasarkan sekolah',
            'data' => ForecastingResultResource::collection($results)->response()->getData(true)
        ]);
    }

    public function getBySppg(Request $request)
    {
        $user = $request->user();

        $results = $this->forecastingResultService->getBySppg($user);

        return response()->json([
            'success' => true,
            'message' => 'Data Hasil Peramalan berdasarkan sppg',
            'data' => ForecastingResultResource::collection($results)->response()->getData(true)
        ]);
    }
}
