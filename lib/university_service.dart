import 'package:http/http.dart' as http;
import 'dart:convert';
import 'university_model.dart'; // Impor model yang sudah kita buat

class UniversityService {
  // URL dasar dari API
  final String _baseUrl = "http://universities.hipolabs.com/search";

  // Metode untuk mengambil data universitas berdasarkan negara
  Future<List<University>> fetchUniversities(String country) async {
    // Membuat URL lengkap dengan query parameter negara
    final response = await http.get(Uri.parse('$_baseUrl?country=$country'));

    // Cek jika request sukses (status code 200)
    if (response.statusCode == 200) {
      // Jika server mengembalikan respons OK,
      // kita parse JSON-nya menggunakan fungsi dari model.
      return universityFromJson(response.body);
    } else {
      // Jika status code bukan 200, lempar exception.
      // Ini akan ditangkap oleh FutureBuilder di UI sebagai error.
      throw Exception('Gagal memuat data universitas');
    }
  }
}