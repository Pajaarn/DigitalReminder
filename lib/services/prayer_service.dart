import 'dart:convert';
import 'package:http/http.dart' as http;

class PrayerService {
  static const String baseUrl = 'https://equran.id/api/v2/shalat';

  Future<List<dynamic>> getProvinsi() async {
    final response = await http.get(Uri.parse('$baseUrl/provinsi'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      throw Exception('Gagal mengambil data provinsi');
    }
  }

  Future<List<dynamic>> getKabKota(String provinsi) async {
    final response = await http.post(
      Uri.parse('$baseUrl/kabkota'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'provinsi': provinsi,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      throw Exception('Gagal mengambil data kabupaten/kota');
    }
  }

  Future<Map<String, dynamic>> getJadwalSholat({
    required String provinsi,
    required String kabkota,
    required int bulan,
    required int tahun,
  }) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'provinsi': provinsi,
        'kabkota': kabkota,
        'bulan': bulan,
        'tahun': tahun,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      throw Exception('Gagal mengambil jadwal sholat');
    }
  }
}