<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ForecastingResult extends Model
{
    protected $fillable = ['school_id', 'tanggal_prediksi', 'nilai_prediksi'];

    public function school()
    {
        return $this->belongsTo(School::class);
    }
}
