import 'package:flutter/material.dart';
import 'university_model.dart';
import 'university_service.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Data Universitas',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const UniversityListPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class UniversityListPage extends StatefulWidget {
  const UniversityListPage({super.key});

  @override
  State<UniversityListPage> createState() => _UniversityListPageState();
}

class _UniversityListPageState extends State<UniversityListPage> {
  // Instance dari service kita
  final UniversityService _universityService = UniversityService();
  // Controller untuk text field pencarian
  final TextEditingController _searchController =
  TextEditingController(text: "Indonesia");

  // State untuk menyimpan hasil future dari API
  late Future<List<University>> _universitiesFuture;
  // State untuk menyimpan nama negara yang sedang dicari
  String _currentCountry = "Indonesia";

  @override
  void initState() {
    super.initState();
    // Memuat data pertama kali saat widget di-inisialisasi
    _fetchData();
  }

  // Fungsi untuk memanggil service dan memperbarui state future
  void _fetchData() {
    setState(() {
      _currentCountry = _searchController.text.trim();
      if (_currentCountry.isNotEmpty) {
        _universitiesFuture = _universityService.fetchUniversities(_currentCountry);
      }
    });
  }

  // Fungsi untuk membuka URL di browser
  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      // Menampilkan pesan error jika gagal membuka URL
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak bisa membuka $urlString')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Universitas Dunia'),
      ),
      body: Column(
        children: [
          // Bagian UI untuk Pencarian
          _buildSearchField(),
          // Bagian UI untuk menampilkan list data
          Expanded(
            child: FutureBuilder<List<University>>(
              future: _universitiesFuture,
              builder: (context, snapshot) {
                // 1. Menampilkan Indikator Loading
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                // 2. Menampilkan Pesan Error
                else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}\nCoba negara lain (misal: "Malaysia", "Singapore")',
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                // 3. Menampilkan Data (ListView)
                else if (snapshot.hasData) {
                  final universities = snapshot.data!;
                  if (universities.isEmpty) {
                    return Center(
                      child: Text(
                          'Tidak ada data universitas untuk negara "$_currentCountry"'),
                    );
                  }

                  return ListView.builder(
                    itemCount: universities.length,
                    itemBuilder: (context, index) {
                      final university = universities[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 8),
                        child: ListTile(
                          title: Text(university.name),
                          subtitle: Text(
                              '${university.stateProvince ?? university.country} | ${university.domains.join(", ")}'),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () {
                            // Buka web page pertama jika ada
                            if (university.webPages.isNotEmpty) {
                              _launchURL(university.webPages.first);
                            }
                          },
                        ),
                      );
                    },
                  );
                }
                // State default (sebelum pencarian pertama)
                return const Center(
                    child: Text('Masukkan nama negara untuk mencari universitas.'));
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget terpisah untuk field pencarian
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Masukkan Nama Negara (e.g., Indonesia, Malaysia)',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (value) => _fetchData(),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: _fetchData,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Icon(Icons.search),
          ),
        ],
      ),
    );
  }
}
