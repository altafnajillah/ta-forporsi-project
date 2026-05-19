<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\SppgController;
use App\Http\Controllers\Api\SchoolController;
use App\Http\Controllers\Api\UserController;
use App\Http\Controllers\Api\MenuController;
use App\Http\Controllers\Api\AttendanceController;
use App\Http\Controllers\Api\ForecastConfigController;
use App\Http\Controllers\Api\PortionRequestController;
use App\Http\Controllers\Api\ForecastingController;
use App\Http\Controllers\Api\ForecastingResultController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\DashboardController;

Route::post('/login', [AuthController::class, 'login']);

Route::get('/health', function () {
    return response()->json([
        'success' => true,
        'message' => 'API berjalan dengan baik',
        'data' => null,
        'status' => 200
    ]);
});

Route::get('/public-menus', [MenuController::class, 'publicIndex']);
Route::get('/public-sppgs', [App\Http\Controllers\Api\SppgController::class, 'publicIndex']);

Route::middleware(['auth:sanctum'])->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/user', function (Request $request) {
        return response()->json([
            'success' => true,
            'message' => 'Informasi user berhasil diambil',
            'data' => $request->user()
        ]);
    });

    Route::put('/profile', [ProfileController::class, 'update']);

    // Admin Pemerintah
    Route::middleware('role:admin_pemerintah')->prefix('pemerintah')->group(function () {
        Route::get('dashboard', [DashboardController::class, 'adminDashboard']);
        Route::apiResource('users', UserController::class);
        Route::apiResource('forecast-configs', ForecastConfigController::class);
        Route::apiResource('sppgs', SppgController::class);
        Route::apiResource('schools', SchoolController::class);
        Route::apiResource('menus', MenuController::class);
        Route::get('attendances/view/{school}', [AttendanceController::class, 'adminGetBySchool']);
        Route::apiResource('attendances', AttendanceController::class);
        Route::apiResource('portion-requests', PortionRequestController::class);
        Route::apiResource('forecasting-results', ForecastingResultController::class);
    });

    // Admin Sekolah
    Route::middleware('role:admin_sekolah')->prefix('sekolah')->group(function () {
        Route::get('dashboard', [DashboardController::class, 'sekolahDashboard']);
        Route::apiResource('attendances', AttendanceController::class)->except(['index','destroy']);
        Route::get('attendances', [AttendanceController::class, 'getBySchool']);
        Route::apiResource('portion-requests', PortionRequestController::class)->except(['index','destroy']);
        Route::get('portion-requests', [PortionRequestController::class, 'getBySchool']);
        Route::get('forecasting-results', [ForecastingResultController::class, 'getBySchool']);
        Route::get('forecasting-results/{forecasting_result}', [ForecastingResultController::class, 'show']);
        Route::get('forecasting', [ForecastingController::class, 'getBySchool']);
        Route::get('school', function (Request $request) {
            return response()->json([
                'success' => true,
                'message' => 'Informasi school berhasil diambil',
                'data' => $request->user()->school
            ]);
        });
    });

    // Admin SPPG
    Route::middleware('role:admin_sppg')->prefix('sppg')->group(function () {
        Route::get('dashboard', [DashboardController::class, 'sppgDashboard']);
        Route::apiResource('menus', MenuController::class)->except(['index','destroy']);
        Route::get('menus', [MenuController::class, 'getBySppg']);
        Route::get('forecasting-results', [ForecastingResultController::class, 'getBySppg']);
        Route::get('portion-requests', [PortionRequestController::class, 'getBySppg']);
        Route::get('portion-requests/{portion_request}', [PortionRequestController::class, 'show']);

        Route::get('forecasting', [ForecastingController::class, 'getBySppg']);
    });
});
