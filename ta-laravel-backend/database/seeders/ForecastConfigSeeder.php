<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\ForecastConfig;

class ForecastConfigSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        ForecastConfig::create([
            'buffer_percentage' => 10,
            'value' => '3', // MA 3 periode
        ]);
    }
}
