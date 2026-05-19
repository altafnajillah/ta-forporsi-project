<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Menu;

class MenuSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        Menu::insert([
            [
                'sppg_id' => 1,
                'nama_menu' => 'Nasi Ayam',
                'deskripsi' => 'Nasi + ayam goreng',
                'tanggal_saji' => now(),
                'gizi' => "kalori: 350; karbohidrat: 50g; protein: 20g; lemak: 10g;",
                'harga' => 10000,
            ],
            [
                'sppg_id' => 1,
                'nama_menu' => 'Burger',
                'deskripsi' => 'Burger',
                'tanggal_saji' => now()->subDay(1),
                'gizi' => "kalori: 350; karbohidrat: 50g; protein: 20g; lemak: 10g;",
                'harga' => 10000,
            ],
            [
                'sppg_id' => 1,
                'nama_menu' => 'Hotdog',
                'deskripsi' => 'Hotdog',
                'tanggal_saji' => now()->subDay(2),
                'gizi' => "kalori: 350; karbohidrat: 50g; protein: 20g; lemak: 10g;",
                'harga' => 10000,
            ],
            [
                'sppg_id' => 2,
                'nama_menu' => 'Nasi Ikan',
                'deskripsi' => 'Nasi + ikan goreng',
                'tanggal_saji' => now(),
                'gizi' => "kalori: 300; karbohidrat: 50g; protein: 20g; lemak: 5g;",
                'harga' => 10000,
            ],
            [
                'sppg_id' => 2,
                'nama_menu' => 'Nasi Kuning',
                'deskripsi' => 'Nasi kuning + ayam suwir',
                'tanggal_saji' => now()->subDay(1),
                'gizi' => "kalori: 300; karbohidrat: 50g; protein: 20g; lemak: 5g;",
                'harga' => 10000,
            ],
            [
                'sppg_id' => 2,
                'nama_menu' => 'Nasi Goreng',
                'deskripsi' => 'Nasi goreng',
                'tanggal_saji' => now()->subDay(2),
                'gizi' => "kalori: 300; karbohidrat: 50g; protein: 20g; lemak: 5g;",
                'harga' => 10000,
            ]
        ]);
    }
}
