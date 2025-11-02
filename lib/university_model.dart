import 'dart:convert';

// Fungsi untuk mem-parsing List<University> dari JSON string
List<University> universityFromJson(String str) => List<University>.from(
    json.decode(str).map((x) => University.fromJson(x)));

class University {
  final String name;
  final String country;
  final List<String> domains;
  final List<String> webPages;
  final String? stateProvince; // Bisa jadi null, jadi kita buat nullable

  University({
    required this.name,
    required this.country,
    required this.domains,
    required this.webPages,
    this.stateProvince,
  });

  // Factory constructor untuk membuat instance University dari JSON
  factory University.fromJson(Map<String, dynamic> json) => University(
    name: json["name"],
    country: json["country"],
    domains: List<String>.from(json["domains"].map((x) => x)),
    webPages: List<String>.from(json["web_pages"].map((x) => x)),
    stateProvince: json["state-province"],
  );
}
