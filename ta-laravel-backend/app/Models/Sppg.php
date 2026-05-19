<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Sppg extends Model
{
    protected $fillable = ['nama_sppg', 'alamat', 'no_telp'];

    public function schools()
    {
        return $this->hasMany(School::class);
    }

    public function menus()
    {
        return $this->hasMany(Menu::class);
    }

    public function users()
    {
        return $this->hasMany(User::class);
    }
}
