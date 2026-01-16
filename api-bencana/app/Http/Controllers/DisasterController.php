<?php

namespace App\Http\Controllers;

use App\Models\Disaster;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage; // Wajib untuk hapus foto
use Illuminate\Support\Facades\Http;    // Wajib untuk data BMKG

class DisasterController extends Controller
{
    // ==========================================
    // 1. FUNGSI UNTUK APLIKASI UTAMA (CRUD)
    // ==========================================

    // Menampilkan semua data
public function index(Request $request)
    {
        // 1. Cek apakah Flutter mengirim kata kunci pencarian?
        $keyword = $request->query('cari'); 

        // 2. Siapkan query data terbaru
        $query = Disaster::latest();

        // 3. Jika ada kata kunci, filter datanya
        if ($keyword) {
            $query->where('nama_bencana', 'like', "%{$keyword}%")
                  ->orWhere('lokasi', 'like', "%{$keyword}%")
                  ->orWhere('jenis_bencana', 'like', "%{$keyword}%");
        }

        // 4. Ambil hasil datanya
        $data = $query->get();

        return response()->json([
            'status' => 'success',
            'data' => $data
        ], 200);
    }

    // Menyimpan laporan baru (Upload Foto)
    public function store(Request $request)
    {
        $request->validate([
            'nama_bencana' => 'required',
            'jenis_bencana' => 'required',
            'lokasi' => 'required',
            'foto' => 'nullable|image|mimes:jpeg,png,jpg|max:2048',
        ]);

        $data = $request->all();

        // Logika simpan foto ke folder public
        if ($request->hasFile('foto')) {
            $file = $request->file('foto');
            $nama_file = time() . '_' . $file->getClientOriginalName();
            $file->storeAs('public/bencana', $nama_file); 
            $data['foto'] = $nama_file; 
        }

        $disaster = Disaster::create($data);

        return response()->json([
            'message' => 'Laporan berhasil dikirim!',
            'data' => $disaster
        ], 201);
    }

    // Menghapus laporan (Delete Data + Delete Foto)
    public function destroy($id)
    {
        $disaster = Disaster::find($id);

        if (!$disaster) {
            return response()->json(['message' => 'Data tidak ditemukan'], 404);
        }

        // Hapus file fisik foto jika ada
        if ($disaster->foto) {
            Storage::delete('public/bencana/' . $disaster->foto);
        }

        $disaster->delete();

        return response()->json(['message' => 'Laporan berhasil dihapus'], 200);
    }

    // ==========================================
    // 2. FUNGSI UNTUK FITUR GEMPA (BMKG)
    // ==========================================
    
    public function gempaTerkini()
    {
        try {
            // Mengambil data dari API BMKG
            $response = Http::get('https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json');

            if ($response->successful()) {
                $data = $response->json();
                
                return response()->json([
                    'status' => 'success',
                    'source' => 'BMKG',
                    // Mengambil data spesifik gempa agar Flutter tinggal pakai
                    'data' => $data['Infogempa']['gempa']
                ], 200);
            }

            return response()->json(['message' => 'Gagal mengambil data dari BMKG'], 500);

        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    }
}