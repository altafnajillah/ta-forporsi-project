<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Attendance extends Model
{
    protected $fillable = ['school_id', 'tanggal', 'jumlah_hadir', 'keterangan'];

    public function school()
    {
        return $this->belongsTo(School::class);
    }
}
