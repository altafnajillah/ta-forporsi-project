<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Sppg;

class SppgSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        Sppg::insert([
            [
                'id' => 1,
                'nama_sppg' => 'SPPG Tinambung 1',
                'alamat' => 'Jl. Pendidikan No.1',
                'no_telp' => '081234567890',
            ],
            [
                'id' => 2,
                'nama_sppg' => 'SPPG Tinambung 2',
                'alamat' => 'Jl. Pendidikan No.2',
                'no_telp' => '081234567891',
            ],
            [
                'id' => 3,
                'nama_sppg' => 'SPPG Tinambung 3',
                'alamat' => 'Jl. Pendidikan No.3',
                'no_telp' => '081234567892',
            ]
        ]);
    }
}
