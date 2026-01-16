<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\DisasterController; // Pastikan baris ini ada

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
*/

Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});

// 1. Route Otomatis untuk CRUD (index, store, destroy)
// URL: http://10.0.2.2:8000/api/disasters
Route::apiResource('disasters', DisasterController::class);

// 2. Route KHUSUS untuk Gempa BMKG
// URL: http://10.0.2.2:8000/api/gempa
Route::get('/gempa', [DisasterController::class, 'gempaTerkini']);