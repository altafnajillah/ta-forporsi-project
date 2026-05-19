<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        User::insert([
            // Admin Pemerintah
            [
                'name' => 'Admin',
                'email' => 'sudo@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_pemerintah',
                'school_id' => null,
                'sppg_id' => null,
            ],

            // Admin SPPG
            [
                'name' => 'SPPG Tinambung 1',
                'email' => 'sppg1@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sppg',
                'school_id' => null,
                'sppg_id' => 1,
            ],
            [
                'name' => 'SPPG Tinambung 2',
                'email' => 'sppg2@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sppg',
                'school_id' => null,
                'sppg_id' => 2,
            ],
            [
                'name' => 'SPPG Tinambung 3',
                'email' => 'sppg3@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sppg',
                'school_id' => null,
                'sppg_id' => 3,
            ],

            // Admin Sekolah
            [
                'name' => 'SD 1 Tinambung',
                'email' => 'sd1@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sekolah',
                'school_id' => 1,
                'sppg_id' => null,
            ],
            [
                'name' => 'SD 2 Tinambung',
                'email' => 'sd2@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sekolah',
                'school_id' => 2,
                'sppg_id' => null,
            ],
            [
                'name' => 'SD 3 Tinambung',
                'email' => 'sd3@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sekolah',
                'school_id' => 3,
                'sppg_id' => null,
            ],
            [
                'name' => 'SMP 1 Tinambung',
                'email' => 'smp1@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sekolah',
                'school_id' => 4,
                'sppg_id' => null,
            ],
            [
                'name' => 'SMP 2 Tinambung',
                'email' => 'smp2@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sekolah',
                'school_id' => 5,
                'sppg_id' => null,
            ],
            [
                'name' => 'SMA 1 Tinambung',
                'email' => 'sma1@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sekolah',
                'school_id' => 6,
                'sppg_id' => null,
            ],

            // Test Data
            [
                'name' => 'Admin MTs 1',
                'email' => 'mts1@mail.com',
                'password' => Hash::make('password'),
                'role' => 'admin_sekolah',
                'school_id' => 7,
                'sppg_id' => null,
            ]
        ]);
    }
}
