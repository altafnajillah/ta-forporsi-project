<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PortionRequest extends Model
{
    protected $fillable = ['school_id', 'tanggal', 'jumlah_porsi', 'catatan'];

    public function school()
    {
        return $this->belongsTo(School::class);
    }
}
