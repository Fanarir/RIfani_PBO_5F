import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'gempa_page.dart'; // Pastikan file ini ada

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Bencana Alam',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Laporan Bencana Alam'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final ImagePicker _picker = ImagePicker();
  
  // Controller untuk Search Bar
  final TextEditingController _searchController = TextEditingController();
  String _keyword = ""; // Variabel untuk menampung kata kunci

  // ==========================================
  // 1. FUNGSI GET: MENGAMBIL DATA (DENGAN FILTER PENCARIAN)
  // ==========================================
  Future<List<dynamic>> fetchDisasters() async {
    // Base URL
    String url = "http://10.0.2.2:8000/api/disasters";
    
    // Jika ada kata kunci pencarian, tambahkan parameter ?cari=...
    if (_keyword.isNotEmpty) {
      url += "?cari=$_keyword";
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        return data['data']; 
      } else {
        throw Exception('Gagal memuat data');
      }
    } catch (e) {
      throw Exception('Error Koneksi: $e');
    }
  }

  // ==========================================
  // 2. FUNGSI POST: MENGIRIM DATA
  // ==========================================
  Future<void> sendReport(String nama, String jenis, String deskripsi, String lokasi, File? imageFile) async {
    final String url = "http://10.0.2.2:8000/api/disasters";
    try {
      var request = http.MultipartRequest('POST', Uri.parse(url));
      request.fields['nama_bencana'] = nama;
      request.fields['jenis_bencana'] = jenis;
      request.fields['deskripsi'] = deskripsi;
      request.fields['lokasi'] = lokasi;

      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('foto', imageFile.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Laporan Berhasil Terkirim!")),
          );
          setState(() {}); 
        }
      }
    } catch (e) {
      print("Error System: $e");
    }
  }

  // ==========================================
  // 3. UI: DIALOG FORM LAPORAN
  // ==========================================
  void _showReportDialog() {
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    final descController = TextEditingController();
    String selectedJenis = 'Banjir';
    File? selectedImage;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Laporkan Bencana"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: nameController, decoration: const InputDecoration(labelText: "Nama Kejadian")),
                    TextField(controller: locationController, decoration: const InputDecoration(labelText: "Lokasi")),
                    TextField(controller: descController, decoration: const InputDecoration(labelText: "Deskripsi")),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: selectedJenis,
                      decoration: const InputDecoration(labelText: "Jenis Bencana"),
                      items: ['Banjir', 'Gempa Bumi', 'Kebakaran Hutan', 'Tanah Longsor']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) => setDialogState(() => selectedJenis = v!),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
                            if (pickedFile != null) {
                              setDialogState(() => selectedImage = File(pickedFile.path));
                            }
                          },
                          icon: const Icon(Icons.camera_alt),
                          label: const Text("Foto"),
                        ),
                        const SizedBox(width: 10),
                        if (selectedImage != null) const Text("Ada Foto!", style: TextStyle(color: Colors.green))
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      sendReport(nameController.text, selectedJenis, descController.text, locationController.text, selectedImage);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Kirim"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.public, color: Colors.white),
            tooltip: "Info Gempa",
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const GempaPage())),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => setState(() {}),
          )
        ],
      ),
      body: Column(
        children: [
          // --- BAGIAN SEARCH BAR ---
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Cari bencana (nama/lokasi)...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _keyword = ""); // Reset pencarian
                  },
                ),
              ),
              onChanged: (value) {
                // Update keyword saat user mengetik
                setState(() {
                  _keyword = value;
                });
              },
            ),
          ),
          
          // --- LIST DATA ---
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: fetchDisasters(), // Fungsi ini sekarang membaca variabel _keyword
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasData) {
                  final data = snapshot.data!;
                  if (data.isEmpty) return const Center(child: Text("Data tidak ditemukan."));

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      var item = data[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.red[100],
                            child: Icon(_getIcon(item['jenis_bencana']), color: Colors.red),
                          ),
                          title: Text(item['nama_bencana'] ?? "-", style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("${item['jenis_bencana']} • ${item['lokasi']}"),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => DetailPage(item: item))),
                        ),
                      );
                    },
                  );
                } else {
                  return const Center(child: Text("Error memuat data."));
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showReportDialog,
        label: const Text("Lapor"),
        icon: const Icon(Icons.add_a_photo),
      ),
    );
  }

  IconData _getIcon(String? jenis) {
    if (jenis == 'Banjir') return Icons.water;
    if (jenis == 'Gempa Bumi') return Icons.broken_image;
    if (jenis == 'Kebakaran Hutan') return Icons.local_fire_department;
    return Icons.warning;
  }
}

// ==========================================
// 4. CLASS DETAIL PAGE (DENGAN FITUR DELETE)
// ==========================================
class DetailPage extends StatelessWidget {
  final dynamic item;
  const DetailPage({super.key, required this.item});

  Future<void> deleteReport(BuildContext context) async {
    final String url = "http://10.0.2.2:8000/api/disasters/${item['id']}";
    try {
      final response = await http.delete(Uri.parse(url));
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Laporan dihapus!")));
        Navigator.of(context).pop(); // Tutup dialog
        Navigator.of(context).pop(); // Tutup halaman detail
      }
    } catch (e) { print(e); }
  }

  void showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Laporan?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => deleteReport(context),
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? fotoName = item['foto'];
    String imageUrl = "http://10.0.2.2:8000/storage/bencana/$fotoName";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Laporan"),
        actions: [
          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => showDeleteDialog(context)),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 250,
              color: Colors.grey[300],
              child: fotoName != null
                  ? Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 50))
                  : const Icon(Icons.image_not_supported, size: 50),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['nama_bencana'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text("Lokasi: ${item['lokasi']}", style: const TextStyle(fontSize: 16)),
                  const Divider(),
                  Text(item['deskripsi'] ?? "Tidak ada deskripsi"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}