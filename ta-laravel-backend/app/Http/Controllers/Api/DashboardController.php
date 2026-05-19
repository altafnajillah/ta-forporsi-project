<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\School;
use App\Models\Sppg;
use App\Models\User;
use App\Models\Attendance;
use App\Models\PortionRequest;
use App\Models\ForecastingResult;
use App\Models\Menu;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use App\Services\ForecastingService;

class DashboardController extends Controller
{
    public function adminDashboard(Request $request)
    {
        $total_sekolah = School::count();
        $total_sppg = Sppg::count();
        $total_pengguna = User::count();

        // Dummy recent activities or recent users
        $recent_users = User::orderBy('created_at', 'desc')->take(5)->get();

        return response()->json([
            'success' => true,
            'message' => 'Admin dashboard data retrieved successfully',
            'data' => [
                'total_sekolah' => $total_sekolah,
                'total_sppg' => $total_sppg,
                'total_pengguna' => $total_pengguna,
                'recent_activities' => $recent_users // Can be replaced with actual logs later
            ]
        ]);
    }

    public function sekolahDashboard(Request $request)
    {
        $school_id = $request->user()->school_id;

        if (!$school_id) {
            return response()->json(['success' => false, 'message' => 'School not found for this user'], 404);
        }

        $today = Carbon::today('Asia/Makassar')->format('Y-m-d');

        // Status Is Attendance Reported Today
        $is_attendance_reported_today = Attendance::where('school_id', $school_id)
            ->where('tanggal', $today)
            ->exists();

        $last_attendance = Attendance::where('school_id', $school_id)
            ->orderBy('tanggal', 'desc')
            ->first();

        $yesterday = Carbon::yesterday('Asia/Makassar')->format('Y-m-d');
        $begin = 1;

        if ($is_attendance_reported_today) {
            $today = Carbon::yesterday('Asia/Makassar')->format('Y-m-d');
            $yesterday = Carbon::yesterday('Asia/Makassar')->subDay()->format('Y-m-d');
            $begin = 0;
        }

        // Jatah Hari Ini (Portion Request or Forecasting Result)
        $portion = PortionRequest::where('school_id', $school_id)
            ->where('tanggal', $today)
            ->first();
        
        $jatah_hari_ini = $portion ? $portion->jumlah_porsi : 0;
        if ($jatah_hari_ini == 0) {
            $forecast = ForecastingResult::where('school_id', $school_id)
                ->where('tanggal_prediksi', $today)
                ->first();
            $jatah_hari_ini = $forecast ? (int) $forecast->nilai_prediksi : 0;
        }

        $kehadiran_kemarin = $last_attendance ? $last_attendance->jumlah_hadir : 0;

        // Rata-rata Kehadiran
        $rata_rata = Attendance::where('school_id', $school_id)->limit(7)->get()->avg('jumlah_hadir');
        $rata_rata_kehadiran = $rata_rata ? round($rata_rata) : 0;

        // History Table Data (Last 30 days)
        $history = [];

        for ($i = $begin; $i <= 365; $i++) {
            $date = Carbon::today('Asia/Makassar')->subDays($i)->format('Y-m-d');
            $att = Attendance::where('school_id', $school_id)->where('tanggal', $date)->first();
            $req = PortionRequest::where('school_id', $school_id)->where('tanggal', $date)->first();
            $forecast = ForecastingResult::where('school_id', $school_id)->where('tanggal_prediksi', $date)->first();
            
            
            if ($att || $req || $forecast) {
                $att_count = $att ? $att->jumlah_hadir : 0;
                $req_count = $req ? $req->jumlah_porsi : 0;
                $forecast_count = $forecast ? $forecast->nilai_prediksi : 0;

                if($req_count == 0){
                    $req_count = $forecast_count;
                }

                $status = 'Tidak ada jatah';
                if ($req_count > 0) {
                    if ($att_count == $req_count) {
                        $status = 'Sesuai';
                    } elseif ($att_count < $req_count) {
                        $status = 'Sisa ' . ($req_count - $att_count);
                    } else {
                        $status = 'Kurang ' . ($att_count - $req_count);
                    }
                }

                $history[] = [
                    'tanggal' => $date,
                    'kehadiran' => $att_count,
                    'jatah_porsi' => $req_count,
                    'status' => $status,
                ];
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Sekolah dashboard data retrieved successfully',
            'today' => $today,
            'data' => [
                'jatah_hari_ini' => $jatah_hari_ini,
                'kehadiran_kemarin' => $kehadiran_kemarin,
                'rata_rata_kehadiran' => $rata_rata_kehadiran,
                'is_attendance_reported_today' => $is_attendance_reported_today,
                'riwayat' => $history
            ]
        ]);
    }

    public function sppgDashboard(Request $request)
    {
        $sppg_id = $request->user()->sppg_id;
        $today = Carbon::today('Asia/Makassar')->format('Y-m-d');

        if (!$sppg_id) {
            return response()->json(['success' => false, 'message' => 'SPPG not found for this user'], 404);
        }

        $school_ids = School::where('sppg_id', $sppg_id)->pluck('id');

        $total_permintaan = 0;

        // Jumlah Sekolah
        $jumlah_sekolah = count($school_ids);

        // Status Is Menu Reported Today
        $is_menu_reported_today = Menu::where('sppg_id', $sppg_id)
            ->where('tanggal_saji', $today)
            ->exists();

        // Permintaan Terbaru
        $permintaan_terbaru = [];
        $schools = School::whereIn('id', $school_ids)->orderBy('nama_sekolah', 'asc')->get();

        foreach ($schools as $school) {
            $portion = PortionRequest::where('school_id', $school->id)
                ->where('tanggal', $today)
                ->first();

            $jumlah_porsi = $portion ? $portion->jumlah_porsi : 0;

            if ($jumlah_porsi == 0) {
                $jumlah_porsi = app(ForecastingService::class)->getH1Forecast($school, $today);
            }

            $total_permintaan += $jumlah_porsi;

            $permintaan_terbaru[] = [
                'school_name' => $school->nama_sekolah ?? 'Unknown',
                'jumlah_porsi' => $jumlah_porsi
            ];
        }

        return response()->json([
            'success' => true,
            'message' => 'SPPG dashboard data retrieved successfully',
            'data' => [
                'total_permintaan' => $total_permintaan,
                'jumlah_sekolah' => $jumlah_sekolah,
                'is_menu_reported_today' => $is_menu_reported_today,
                'permintaan_terbaru' => $permintaan_terbaru
            ]
        ]);
    }
}
