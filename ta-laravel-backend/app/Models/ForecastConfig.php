<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ForecastConfig extends Model
{
    protected $fillable = ['buffer_percentage', 'value'];
}
