<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
public function up(): void
{
    Schema::create('disasters', function (Blueprint $table) {
        $table->id();
        $table->string('nama_bencana');
        $table->enum('jenis_bencana', ['Banjir', 'Gempa Bumi', 'Kebakaran Hutan', 'Tanah Longsor']);
        $table->text('deskripsi');
        $table->string('lokasi'); // Alamat teks
        $table->decimal('latitude', 10, 8)->nullable(); // Koordinat peta
        $table->decimal('longitude', 11, 8)->nullable();
        $table->string('foto')->nullable();
        $table->enum('status', ['Waspada', 'Darurat', 'Selesai'])->default('Waspada');
        $table->string('foto')->nullable()->after('lokasi');
        $table->timestamps();
    });
}

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('disasters');
    }
};
