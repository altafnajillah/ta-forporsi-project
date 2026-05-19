<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Menu extends Model
{
    protected $fillable = ['sppg_id', 'nama_menu', 'deskripsi', 'tanggal_saji', 'gizi', 'harga'];

    public function sppg()
    {
        return $this->belongsTo(Sppg::class);
    }
}
