<?php

namespace Database\Seeders;

// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        \App\Models\Disaster::create([
            'nama_bencana' => 'Banjir Luapan Sungai',
            'jenis_bencana' => 'Banjir',
            'deskripsi' => 'Air meluap hingga pemukiman warga setinggi 50cm.',
            'lokasi' => 'Jl. Ahmad Yani, Banjarmasin',
            'status' => 'Waspada'
        ]);
    }
}
