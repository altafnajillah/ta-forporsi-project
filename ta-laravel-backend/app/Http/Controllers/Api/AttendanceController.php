<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreAttendanceRequest;
use App\Http\Requests\UpdateAttendanceRequest;
use App\Http\Resources\AttendanceResource;
use App\Models\Attendance;
use App\Models\School;
use App\Services\AttendanceService;
use Illuminate\Http\Request;

class AttendanceController extends Controller
{
    protected $local;

    protected $attendanceService;

    public function __construct(AttendanceService $attendanceService)
    {
        $this->attendanceService = $attendanceService;
    }

    public function index()
    {
        $groupedAttendances = Attendance::with('school')
            ->orderBy('tanggal', 'desc')
            ->get()
            ->groupBy('school_id')
            ->map(function ($attendances) {
                $latest3 = $attendances->take(3)->values();
                $school = $latest3->first()->school;

                return [
                    'school_id' => $school->id,
                    'school' => clone $school,
                    'latest_attendances' => AttendanceResource::collection($latest3)->resolve(),
                ];
            })
            ->values();

        return response()->json([
            'success' => true,
            'message' => 'Data Kehadiran berhasil diambil',
            'data' => $groupedAttendances,
        ]);
    }

    public function store(StoreAttendanceRequest $request)
    {
        $data = $request->validated();
        $data['school_id'] = $request->user()->school_id;
        $attendance = $this->attendanceService->create($data);

        if ($attendance->tanggal == \Carbon\Carbon::today('Asia/Makassar')->format('Y-m-d')) {
            $school = School::find($data['school_id']);
            app(\App\Services\ForecastingService::class)->generateAndSaveForecast($school, $attendance->tanggal);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data Kehadiran berhasil dibuat',
            'data' => new AttendanceResource($attendance),
        ], 201);
    }

    public function adminGetBySchool($school)
    {
        $attendances = Attendance::where('school_id', $school)->orderBy('tanggal', 'desc')->get();

        return response()->json([
            'success' => true,
            'message' => 'Data Kehadiran berhasil diambil',
            'data' => AttendanceResource::collection($attendances),
        ]);
    }

    public function show(Request $request, Attendance $attendance)
    {
        $attendance->load('school');
        if ($request->user()->role === 'admin_sekolah') {
            if ($request->user()->school_id !== $attendance->school_id) {
                return response()->json([
                    'success' => false,
                    'message' => 'Anda tidak memiliki akses untuk melihat data ini',
                    'data' => null,
                ], 403);
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail Kehadiran',
            'data' => new AttendanceResource($attendance),
        ]);
    }

    public function update(UpdateAttendanceRequest $request, Attendance $attendance)
    {
        $attendance = $this->attendanceService->update($attendance, $request->validated());

        if ($attendance->tanggal == \Carbon\Carbon::today('Asia/Makassar')->format('Y-m-d')) {
            $school = School::find($attendance->school_id);
            app(\App\Services\ForecastingService::class)->generateAndSaveForecast($school, $attendance->tanggal);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data Kehadiran berhasil diperbarui',
            'data' => new AttendanceResource($attendance),
        ]);
    }

    public function destroy(Attendance $attendance)
    {
        $this->attendanceService->delete($attendance);

        return response()->json([
            'success' => true,
            'message' => 'Data Kehadiran berhasil dihapus',
            'data' => null,
        ]);
    }

    public function getBySchool(Request $request)
    {
        $school = $request->user()->school_id;
        $attendances = $this->attendanceService->getBySchool($school)->sortByDesc('tanggal');
        $max_siswa = School::where('id', $school)->value('jumlah_siswa_total');

        return response()->json([
            'success' => true,
            'message' => 'Data Kehadiran berhasil diambil',
            'max_siswa' => $max_siswa,
            'data' => AttendanceResource::collection($attendances)->response()->getData(true),
        ]);
    }
}
