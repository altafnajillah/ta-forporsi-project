<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\PortionRequest;
use Carbon\Carbon;

class PortionRequestSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        for ($i = 1; $i <= 4; $i++) {
            PortionRequest::create([
                'school_id' => $i,
                'tanggal' => Carbon::now()->addDays(rand(2, 14)),
                'jumlah_porsi' => rand(90, 140),
                'catatan' => 'Permintaan harian',
            ]);
        }
    }
}
