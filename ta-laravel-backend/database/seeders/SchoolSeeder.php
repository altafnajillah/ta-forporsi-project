<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\School;

class SchoolSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
         School::insert([
            [
                'id' => 1,
                'sppg_id' => 1,
                'nama_sekolah' => 'SD Negeri 1 Tinambung',
                'alamat' => 'Tinambung',
                'jumlah_siswa_total' => 120,
            ],
            [
                'id' => 2,
                'sppg_id' => 1,
                'nama_sekolah' => 'SD Negeri 2 Tinambung',
                'alamat' => 'Tinambung',
                'jumlah_siswa_total' => 150,
            ],
            [
                'id' => 3,
                'sppg_id' => 1,
                'nama_sekolah' => 'SD Negeri 3 Tinambung',
                'alamat' => 'Tinambung',
                'jumlah_siswa_total' => 135,
            ],
            [
                'id' => 4,
                'sppg_id' => 2,
                'nama_sekolah' => 'SMP Negeri 1 Tinambung',
                'alamat' => 'Tinambung',
                'jumlah_siswa_total' => 190,
            ],
            [
                'id' => 5,
                'sppg_id' => 1,
                'nama_sekolah' => 'SMP Negeri 2 Tinambung',
                'alamat' => 'Tinambung',
                'jumlah_siswa_total' => 270,
            ],
            [
                'id' => 6,
                'sppg_id' => 2,
                'nama_sekolah' => 'SMA Negeri 1 Tinambung',
                'alamat' => 'Tinambung',
                'jumlah_siswa_total' => 500,
            ],
            [
                'id' => 7,
                'sppg_id' => 3,
                'nama_sekolah' => 'MTs Negeri 1 PolMan',
                'alamat' => 'Tinambung',
                'jumlah_siswa_total' => 688,
            ],
        ]);
    }
}
