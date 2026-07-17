import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================================
// CatFactService — REST API Consumer
// Mengambil Fakta Kucing Harian dari catfact.ninja (GET /fact)
// ============================================================

class CatFact {
  final String fact;
  final int length;

  CatFact({required this.fact, required this.length});

  factory CatFact.fromJson(Map<String, dynamic> json) => CatFact(
        fact: json['fact'] as String,
        length: json['length'] as int,
      );
}

class CatFactService {
  static const _baseUrl = 'https://catfact.ninja';

  /// GET /fact — Mengambil satu fakta kucing secara acak
  Future<CatFact> fetchFact() async {
    final uri = Uri.parse('$_baseUrl/fact');
    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return CatFact.fromJson(data);
    } else {
      throw Exception('Gagal mengambil fakta kucing: ${response.statusCode}');
    }
  }

  /// GET /facts?limit=N — Mengambil banyak fakta sekaligus
  Future<List<CatFact>> fetchFacts({int limit = 5}) async {
    final uri = Uri.parse('$_baseUrl/facts?limit=$limit');
    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      final list = data['data'] as List<dynamic>;
      return list
          .map((e) => CatFact.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Gagal mengambil daftar fakta: ${response.statusCode}');
    }
  }
}

// ============================================================
// Provider
// ============================================================

final catFactServiceProvider = Provider<CatFactService>((ref) {
  return CatFactService();
});

/// Provider async untuk fakta kucing harian
final catFactProvider = FutureProvider.autoDispose<CatFact>((ref) async {
  return ref.watch(catFactServiceProvider).fetchFact();
});
