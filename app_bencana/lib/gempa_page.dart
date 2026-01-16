import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class GempaPage extends StatefulWidget {
  const GempaPage({super.key});

  @override
  State<GempaPage> createState() => _GempaPageState();
}

class _GempaPageState extends State<GempaPage> {
  
  // Fungsi ambil data Gempa via Laravel
  Future<Map<String, dynamic>> fetchGempa() async {
    // URL API Laravel yang sudah kita buat sebelumnya
    final String url = "http://10.0.2.2:8000/api/disasters/gempa";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var json = jsonDecode(response.body);
        // Mengambil objek 'data' dari respon JSON Laravel
        return json['data']; 
      } else {
        throw Exception('Gagal memuat data gempa');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Info Gempa BMKG"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchGempa(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Gagal koneksi ke BMKG: \n${snapshot.error}", textAlign: TextAlign.center));
          } else if (snapshot.hasData) {
            var gempa = snapshot.data!;
            
            // Tampilan Data Gempa Besar
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.vibration, size: 80, color: Colors.orange),
                    const SizedBox(height: 20),
                    Text(gempa['Tanggal'] + " - " + gempa['Jam'], 
                      style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    const SizedBox(height: 10),
                    Text("Magnitudo ${gempa['Magnitude']}", 
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.red)),
                    const SizedBox(height: 20),
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          children: [
                            _rowDetail("Wilayah", gempa['Wilayah']),
                            const Divider(),
                            _rowDetail("Kedalaman", gempa['Kedalaman']),
                            const Divider(),
                            _rowDetail("Koordinat", gempa['Lintang'] + " , " + gempa['Bujur']),
                            const Divider(),
                            _rowDetail("Potensi", gempa['Potensi']),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Menampilkan Peta Gempa (Gambar Static dari BMKG)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        "https://data.bmkg.go.id/DataMKG/TEWS/" + gempa['Shakemap'],
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => const Text("Gambar peta tidak tersedia"),
                      ),
                    )
                  ],
                ),
              ),
            );
          } else {
            return const Center(child: Text("Data tidak tersedia"));
          }
        },
      ),
    );
  }

  // Widget kecil untuk merapikan teks
  Widget _rowDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}