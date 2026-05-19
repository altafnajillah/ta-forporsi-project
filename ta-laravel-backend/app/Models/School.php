<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class School extends Model
{
    protected $fillable = ['sppg_id', 'nama_sekolah', 'alamat', 'jumlah_siswa_total'];

    public function sppg()
    {
        return $this->belongsTo(Sppg::class);
    }

    public function attendances()
    {
        return $this->hasMany(Attendance::class);
    }

    public function portionRequests()
    {
        return $this->hasMany(PortionRequest::class);
    }

    public function forecastingResults()
    {
        return $this->hasMany(ForecastingResult::class);
    }

    public function users()
    {
        return $this->hasMany(User::class);
    }
}
